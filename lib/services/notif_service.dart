import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' show DartPluginRegistrant, IsolateNameServer;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../logic/pengingat.dart';
import '../providers/planner_provider.dart';
import 'bubble_service.dart';


const _kanalPemandu = 'pemandu';
const _kanalPengingat = 'pengingat';

/// Tombol notifikasi ditekan saat app tidak di depan (bisa juga saat app tertutup).
/// Kalau app masih hidup, aksi diteruskan ke sana; kalau tidak, dikerjakan di sini.
@pragma('vm:entry-point')
Future<void> notifLatar(NotificationResponse r) async {
  final aksi = r.actionId;
  if (aksi == null || aksi.isEmpty) return;
  final port = IsolateNameServer.lookupPortByName(namaPortPemandu);
  if (port != null) {
    port.send(aksi);
    return;
  }
  DartPluginRegistrant.ensureInitialized();
  final prov = PlannerProvider();
  if (!await prov.muatLatar()) return;
  await prov.aksiPemandu(aksi);
  final n = NotifService.instance;
  await n._siapkan(latar: true);
  await n.sinkron(prov, langsung: true);
}

/// Notifikasi pemandu (▶ Main) dan pengingat. Hanya aktif di Android.
class NotifService {
  NotifService._();
  static final instance = NotifService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _siap = false;
  Timer? _tunda;
  ReceivePort? _port;

  bool get didukung => Platform.isAndroid;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> _siapkan({bool latar = false, void Function(String aksi)? saatAksi}) async {
    if (_siap || !didukung) return;
    await _plugin.initialize(
      settings: InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: (r) {
        final a = r.actionId;
        if (a != null && a.isNotEmpty) saatAksi?.call(a);
      },
      onDidReceiveBackgroundNotificationResponse: notifLatar,
    );
    _siap = true;
  }

  /// Dipanggil sekali di app utama setelah provider siap.
  Future<void> pasang(PlannerProvider prov) async {
    if (!didukung) return;
    await _siapkan(saatAksi: prov.aksiPemandu);
    _port?.close();
    _port = ReceivePort()..listen((pesan) => prov.aksiPemandu('$pesan'));
    IsolateNameServer.removePortNameMapping(namaPortPemandu);
    IsolateNameServer.registerPortWithName(_port!.sendPort, namaPortPemandu);
    prov.setelahBerubah = () => sinkron(prov);
    await sinkron(prov, langsung: true);
  }

  // ── izin ──────────────────────────────────────────────────────────────────

  Future<bool> izinAktif() async {
    if (!didukung) return false;
    return await _android?.areNotificationsEnabled() ?? false;
  }

  /// Minta izin notifikasi (Android 13+). true kalau diizinkan.
  Future<bool> mintaIzin() async {
    if (!didukung) return false;
    if (await izinAktif()) return true;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  /// Notifikasi percobaan (dari panduan baterai).
  Future<void> kirimTes(String judul, String isi, String namaKanal) async {
    if (!didukung) return;
    await _siapkan();
    await _plugin.show(
      id: idPengingatAkhir + 1,
      title: judul,
      body: isi,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(_kanalPengingat, namaKanal,
            importance: Importance.high, priority: Priority.high),
      ),
    );
  }

  // ── sinkronkan dengan data ────────────────────────────────────────────────

  /// Perbarui notifikasi pemandu sekarang, dan jadwal pengingat (ditunda
  /// sebentar supaya tidak dijadwalkan ulang di setiap centang).
  Future<void> sinkron(PlannerProvider prov, {bool langsung = false}) async {
    if (!didukung || !_siap || prov.loading) return;
    try {
      await _perbaruiPemandu(prov);
    } catch (_) {
      // notifikasi gagal tidak boleh mengganggu app
    }
    _tunda?.cancel();
    if (langsung) {
      await _jadwalkanUlang(prov);
    } else {
      _tunda = Timer(const Duration(seconds: 2), () => _jadwalkanUlang(prov));
    }
  }

  Future<void> _perbaruiPemandu(PlannerProvider prov) async {
    final tx = prov.tx;
    if (!prov.pemanduAktif) {
      await BubbleService.tutup();
      if (prov.ambilBaruBeres()) {
        await _plugin.show(
          id: idPemandu,
          title: tx.pemanduBeresJudul,
          body: tx.pemanduBeresIsi,
          notificationDetails: NotificationDetails(android: _detailPemandu(tx.kanalPemandu, ongoing: false)),
        );
      } else {
        await _plugin.cancel(id: idPemandu);
      }
      return;
    }
    // Mode bubble (kalau izin "tampil di atas app lain" ada); kalau tidak, notifikasi.
    if (prov.settings.modePemandu == 'bubble' && await BubbleService.izinAda()) {
      await _plugin.cancel(id: idPemandu);
      await BubbleService.tampilkan(judulNotif: tx.pemanduAktifJudul, isiNotif: tx.bubbleNotifIsi);
      return;
    }
    await BubbleService.tutup();
    final plan = prov.plan;
    final t = prov.tugasPemanduSekarang;
    if (t == null) {
      // sisa tugas dilewati semua
      final n = plan.belum.length;
      await _plugin.show(
        id: idPemandu,
        title: tx.pemanduSisaDilewati(n),
        body: tx.pemanduSisaDilewatiIsi,
        notificationDetails: NotificationDetails(
          android: _detailPemandu(tx.kanalPemandu, aksi: [
            AndroidNotificationAction(aksiPemanduUlang, tx.pemanduTombolUlang, cancelNotification: false),
            AndroidNotificationAction(aksiPemanduBerhenti, tx.pemanduTombolBerhenti),
          ]),
        ),
      );
      return;
    }
    final urutan = plan.tasks.where((x) => x.done).length + 1;
    final energi = t.runs * t.energiPerRun;
    final rincian = [
      t.subtitle,
      '${t.runs}×${energi > 0 ? ' · $energi ⚡' : ''}',
      if (t.hasilText.isNotEmpty) t.hasilText,
    ].join('\n');
    await _plugin.show(
      id: idPemandu,
      title: '▶ ${t.title}',
      body: tx.pemanduUrutan(urutan, plan.tasks.length),
      notificationDetails: NotificationDetails(
        android: _detailPemandu(
          tx.kanalPemandu,
          teksPanjang: '${tx.pemanduUrutan(urutan, plan.tasks.length)}\n$rincian',
          aksi: [
            AndroidNotificationAction(aksiPemanduSelesai, tx.pemanduTombolSelesai, cancelNotification: false),
            AndroidNotificationAction(aksiPemanduLewati, tx.pemanduTombolLewati, cancelNotification: false),
            AndroidNotificationAction(aksiPemanduBerhenti, tx.pemanduTombolBerhenti),
          ],
        ),
      ),
    );
  }

  AndroidNotificationDetails _detailPemandu(
    String namaKanal, {
    bool ongoing = true,
    String? teksPanjang,
    List<AndroidNotificationAction>? aksi,
  }) =>
      AndroidNotificationDetails(
        _kanalPemandu,
        namaKanal,
        importance: Importance.low,
        priority: Priority.low,
        ongoing: ongoing,
        autoCancel: !ongoing,
        onlyAlertOnce: true,
        silent: true,
        showWhen: false,
        styleInformation: teksPanjang == null ? null : BigTextStyleInformation(teksPanjang),
        actions: aksi,
      );

  Future<void> _jadwalkanUlang(PlannerProvider prov) async {
    if (!didukung || !_siap || prov.loading) return;
    try {
      final tunda = await _plugin.pendingNotificationRequests();
      for (final p in tunda) {
        if (p.id >= idPengingatAwal && p.id <= idPengingatAkhir) await _plugin.cancel(id: p.id);
      }
      final tx = prov.tx;
      final daftar = hitungPengingat(
        s: prov.state,
        plan: prov.plan,
        gameToday: prov.gameToday,
        sekarang: DateTime.now(),
        tx: tx,
      );
      final detail = NotificationDetails(
        android: AndroidNotificationDetails(
          _kanalPengingat,
          tx.kanalPengingat,
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      for (final n in daftar) {
        await _plugin.zonedSchedule(
          id: n.id,
          title: n.judul,
          body: n.isi,
          scheduledDate: tz.TZDateTime.from(n.waktu, tz.UTC),
          notificationDetails: detail,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (_) {
      // gagal menjadwalkan: dicoba lagi saat data berubah berikutnya
    }
  }
}
