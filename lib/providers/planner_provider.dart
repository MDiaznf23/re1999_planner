import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../config.dart';
import '../logic/event_ops.dart';
import '../l10n/teks.dart';
import '../logic/game_day.dart';
import '../logic/karakter_ops.dart';
import '../logic/katalog.dart';
import '../logic/migration.dart';
import '../logic/cadangan.dart';
import '../logic/hitung_ulang.dart';
import '../logic/patch_schedule.dart';
import '../logic/pengingat.dart';
import '../logic/target_material_ops.dart';
import '../logic/today_planner.dart';
import '../models/activity_model.dart';
import '../models/character_plan_model.dart';
import '../models/planner_state_model.dart';
import '../models/resource_model.dart';
import '../models/target_material_model.dart';
import '../services/storage_service.dart';

/// Satu provider untuk seluruh app (menggantikan AppProviderV2 & CharacterUpgradeProvider).
///
/// Setiap aksi yang mengubah data menyimpan salinan state sebelumnya, jadi bisa
/// dibatalkan lewat [undo] (dipakai tombol BATALKAN di snackbar).
class PlannerProvider extends ChangeNotifier {
  PlannerState? _state;
  TodayPlan? _plan;
  bool loading = true;

  /// Catatan hasil migrasi dari versi lama (ditampilkan sekali di onboarding).
  List<String> catatanMigrasi = [];
  bool dariVersiLama = false;

  String? _undoJson;
  Timer? _timer;

  /// Jadwal patch: bawaan -> salinan terakhir -> versi terbaru dari web.
  JadwalPatch jadwal = JadwalPatch.bawaan();
  PatchInfo? get patchSaatIni => jadwal.pada(gameToday);

  /// Kapan jadwal terakhir berhasil diunduh dari web (null = belum pernah).
  DateTime? jadwalDiperbarui;

  /// Versi kartu "Yang baru" di tab Hari Ini. Naikkan kalau ada info baru.
  static const infoVersi = 3;
  bool get adaInfoBaru => settings.infoDilihat < infoVersi;

  /// Stage resmi dari web (stages.json), untuk target material & konversi.
  Katalog katalog = Katalog.kosong;

  // Nama -> id untuk icon dari web (ikon.json)
  Map<String, int> _idArcanist = {};
  Map<String, int> _idItem = {};

  String? urlIkonArcanist(String nama) {
    final id = _idArcanist[nama];
    return id == null ? null : '${plannerBaseUrl}images/arcanists/$id.webp';
  }

  String? urlIkonItem(String nama) {
    final id = _idItem[nama];
    return id == null ? null : '${plannerBaseUrl}images/items/$id.webp';
  }

  /// Bahasa HP ('id', 'en', ...), dipakai kalau pengaturan bahasa = otomatis.
  String get _bahasaHp => PlatformDispatcher.instance.locale.languageCode;

  /// Kode bahasa yang dipakai sekarang: 'id' atau 'en'.
  String get kodeBahasa {
    final pilih = _state?.settings.bahasa ?? 'auto';
    final kode = pilih == 'auto' ? _bahasaHp : pilih;
    return kode == 'id' ? 'id' : 'en';
  }

  /// Semua teks dalam bahasa yang dipilih.
  Teks get tx {
    final t = teksUntuk(kodeBahasa);
    pemisahRibuan = t.pemisahRibuan;
    return t;
  }

  /// Dipanggil saat bahasa HP berubah (berpengaruh kalau bahasa = otomatis).
  void bahasaHpBerubah() {
    if (_state == null) return;
    _hitung();
    notifyListeners();
  }

  Future<void> aturBahasa(String bahasa) async {
    settings.bahasa = bahasa;
    await _commit();
  }

  /// Dipanggil setiap data berubah / dihitung ulang (dipakai layanan notifikasi).
  void Function()? setelahBerubah;

  /// true sekali setelah pemandu selesai karena semua tugas beres.
  bool _baruBeres = false;
  bool ambilBaruBeres() {
    final b = _baruBeres;
    _baruBeres = false;
    return b;
  }

  PlannerState get state => _state!;
  TodayPlan get plan => _plan!;
  PlannerSettings get settings => state.settings;
  DateTime get gameToday => getGameDay(state.settings.resetHour);
  bool get bisaUndo => _undoJson != null;

  // ── init ──────────────────────────────────────────────────────────────────

  Future<void> init() async {
    try {
      _state = await StorageService.load();
    } catch (_) {
      _state = null;
    }

    if (_state == null) {
      final lama = await StorageService.loadVersiLama();
      final resetLama = _resetHourLama(lama.modul1, lama.modul2);
      final today = formatGameDate(getGameDay(resetLama));
      if (lama.modul1 != null || lama.modul2 != null) {
        try {
          final hasil = migrasiDariVersiLama(modul1: lama.modul1, modul2: lama.modul2, gameToday: today);
          _state = hasil.state;
          catatanMigrasi = hasil.catatan;
          dariVersiLama = true;
        } catch (_) {
          _state = PlannerState.kosong(today);
          catatanMigrasi = [tx.dataLamaRusak];
        }
      } else {
        final jam = jamResetDefault();
        _state = PlannerState.kosong(formatGameDate(getGameDay(jam)));
        // Pengguna baru: reset otomatis, dan tidak perlu kartu info pembaruan.
        _state!.settings
          ..resetHour = jam
          ..resetOtomatis = true
          ..infoDilihat = infoVersi;
      }
      await StorageService.save(_state!);
    }

    await _muatJadwalTersimpan();
    await _muatIkonTersimpan();
    _putuskanResetOtomatis();
    _cekRollover();
    _hitung();
    loading = false;
    notifyListeners();
    setelahBerubah?.call();

    _timer = Timer.periodic(const Duration(minutes: 1), (_) => cekHariBaru());
    unawaited(perbaruiJadwal());
  }

  // ── jam reset otomatis ────────────────────────────────────────────────────

  /// Data dari versi lama belum punya pilihan otomatis/manual. Kalau jamnya
  /// sudah sama dengan jam server untuk zona waktu ini, anggap otomatis;
  /// kalau beda, biarkan manual supaya tidak mengagetkan.
  /// Kalau otomatis dan zona waktu HP berubah, jam reset ikut menyesuaikan.
  void _putuskanResetOtomatis() {
    final s = settings;
    final jamServer = jamResetDefault();
    s.resetOtomatis ??= s.resetHour == jamServer;
    if (s.resetOtomatis == true && s.resetHour != jamServer) s.resetHour = jamServer;
  }

  // ── jadwal patch ──────────────────────────────────────────────────────────

  Future<void> _muatIkonTersimpan() async {
    try {
      final raw = await StorageService.loadIkon();
      if (raw != null) _terapkanIkon(raw);
    } catch (_) {}
    try {
      final raw = await StorageService.loadStage();
      if (raw != null) katalog = Katalog.dariJson(raw);
    } catch (_) {}
  }

  void _terapkanIkon(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    Map<String, int> peta(dynamic m) =>
        {for (final e in (m as Map? ?? {}).entries) e.key as String: (e.value as num).round()};
    _idArcanist = peta(j['arcanists']);
    _idItem = peta(j['items']);
  }

  Future<String?> _unduh(String path) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.getUrl(Uri.parse('$plannerBaseUrl$path'));
      final res = await req.close().timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      return await res.transform(utf8.decoder).join();
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  Future<void> _muatJadwalTersimpan() async {
    jadwalDiperbarui = await StorageService.loadJadwalWaktu();
    try {
      final raw = await StorageService.loadJadwal();
      if (raw != null) {
        final j = JadwalPatch.dariJson(raw);
        if (j.daftar.isNotEmpty) jadwal = j;
      }
    } catch (_) {
      // salinan rusak -> tetap pakai bawaan
    }
  }

  /// Ambil patches.json & ikon.json terbaru dari web. Diam saja kalau offline.
  /// Mengembalikan true kalau jadwal berhasil diperbarui.
  Future<bool> perbaruiJadwal() async {
    var berhasil = false;
    final raw = await _unduh('data/patches.json');
    if (raw != null) {
      try {
        final baru = JadwalPatch.dariJson(raw);
        if (baru.daftar.isNotEmpty) {
          jadwal = baru;
          await StorageService.saveJadwal(raw);
          jadwalDiperbarui = DateTime.now();
          berhasil = true;
        }
      } catch (_) {
        // format salah -> pakai jadwal yang ada
      }
    }
    final ikon = await _unduh('data/ikon.json');
    if (ikon != null) {
      try {
        _terapkanIkon(ikon);
        await StorageService.saveIkon(ikon);
      } catch (_) {}
    }
    final stage = await _unduh('data/stages.json');
    if (stage != null) {
      try {
        final k = Katalog.dariJson(stage);
        if (k.tersedia) {
          katalog = k;
          await StorageService.saveStage(stage);
        }
      } catch (_) {}
    }
    if (_state != null) {
      _hitung();
      notifyListeners();
    }
    return berhasil;
  }

  int _resetHourLama(Map<String, dynamic>? m1, Map<String, dynamic>? m2) {
    final cfg = m1?['planner_config'];
    if (cfg is Map && cfg['game_day_reset_hour'] is num) return (cfg['game_day_reset_hour'] as num).round();
    if (m2 != null && m2['game_day_reset_hour'] is num) return (m2['game_day_reset_hour'] as num).round();
    return 17;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ── internal ──────────────────────────────────────────────────────────────

  void _hitung() {
    _plan = hitungRencanaHariIni(state, gameToday, tx: tx);
  }

  Future<void> _commit() async {
    _autoCompleteStage();
    _hitung();
    if (state.hariIni.pemanduAktif && plan.semuaSelesai) {
      state.hariIni.pemanduAktif = false;
      _baruBeres = true;
    }
    notifyListeners();
    await StorageService.save(state);
    setelahBerubah?.call();
  }

  void _simpanUndo() {
    _undoJson = jsonEncode(state.toJson());
  }

  Future<void> undo() async {
    final raw = _undoJson;
    if (raw == null) return;
    _state = PlannerState.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    _undoJson = null;
    await _commit();
  }

  /// true kalau hari game berganti.
  bool _cekRollover() {
    final today = formatGameDate(gameToday);
    if (state.hariIni.gameDate == today) return false;
    if (state.hariIni.adaProgress && state.hariIni.gameDate.isNotEmpty) {
      final items = <String>[
        for (final e in state.hariIni.done.entries) _labelTask(e.key, e.value),
        ...state.hariIni.selesaiLain,
        if (state.hariIni.wildernessDone) 'Wilderness',
      ];
      state.history.insert(
          0,
          HistoryDay(
            tanggal: state.hariIni.gameDate,
            items: items,
            energi: _energiTerpakaiDone() + state.hariIni.energiTerpakaiLain,
          ));
      if (state.history.length > 180) state.history.removeRange(180, state.history.length);
    }
    state.hariIni = DayProgress(gameDate: today);
    _undoJson = null; // undo tidak boleh melewati pergantian hari
    return true;
  }

  Future<void> cekHariBaru() async {
    if (_state == null) return;
    if (_cekRollover()) {
      await _commit();
      unawaited(perbaruiJadwal());
    } else {
      // tetap hitung ulang: sisa hari event bisa berubah walau hari game sama
      _hitung();
      notifyListeners();
    }
  }

  // ── muat ulang (data bisa diubah dari notifikasi saat app di belakang) ────

  /// Baca ulang data dari penyimpanan. Dipanggil saat app kembali dibuka.
  Future<void> muatUlang() async {
    if (_state == null) return;
    try {
      await StorageService.reload();
      final baru = await StorageService.load();
      if (baru != null) _state = baru;
    } catch (_) {
      // data di memori tetap dipakai
    }
    if (_cekRollover()) {
      await _commit();
    } else {
      _hitung();
      notifyListeners();
      setelahBerubah?.call();
    }
  }

  /// Versi ringan [init] untuk tombol notifikasi saat app tertutup:
  /// tanpa jaringan, tanpa timer. false kalau belum ada data.
  Future<bool> muatLatar() async {
    await StorageService.reload();
    final s = await StorageService.load();
    if (s == null) return false;
    _state = s;
    _cekRollover();
    _hitung();
    loading = false;
    return true;
  }

  // ── pemandu (▶ Main) ──────────────────────────────────────────────────────

  bool get pemanduAktif => state.hariIni.pemanduAktif;

  // ── ⭐ prioritas ─────────────────────────────────────────────────────────

  bool berbintang(String kunci) => settings.bintang.contains(kunci);

  Future<void> aturBintang(String kunci, bool nyala) async {
    _simpanUndo();
    settings.bintang.remove(kunci);
    if (nyala) settings.bintang.add(kunci);
    await _commit();
  }

  /// Tugas yang sedang ditampilkan notifikasi pemandu.
  TodayTask? get tugasPemanduSekarang => tugasPemandu(plan, state.hariIni.pemanduLewati);

  Future<void> mulaiPemandu() async {
    state.hariIni
      ..pemanduAktif = true
      ..pemanduLewati.clear();
    await _commit();
  }

  Future<void> berhentiPemandu() async {
    state.hariIni
      ..pemanduAktif = false
      ..pemanduLewati.clear();
    await _commit();
  }

  /// Aksi dari tombol notifikasi: selesai / lewati / ulang / berhenti.
  Future<void> aksiPemandu(String aksi) async {
    if (_state == null) return;
    // Tombol dari notifikasi lama (misal hari sudah berganti): cukup rapikan notifikasinya.
    if (!pemanduAktif && aksi != aksiPemanduBerhenti) {
      await _commit();
      return;
    }
    // Dari daftar di bubble: centang tugas tertentu.
    if (aksi.startsWith(awalanSelesaiTugas)) {
      final kunci = aksi.substring(awalanSelesaiTugas.length);
      for (final t in plan.tasks) {
        if (t.key == kunci && !t.done) {
          await centang(t);
          return;
        }
      }
      await _commit();
      return;
    }
    switch (aksi) {
      case aksiPemanduSelesai:
        final t = tugasPemanduSekarang;
        if (t != null) await centang(t);
      case aksiPemanduLewati:
        final t = tugasPemanduSekarang;
        if (t != null) {
          state.hariIni.pemanduLewati.add(t.key);
          await _commit();
        }
      case aksiPemanduUlang:
        state.hariIni.pemanduLewati.clear();
        await _commit();
      case aksiPemanduBerhenti:
        await berhentiPemandu();
    }
  }

  int _energiTerpakaiDone() {
    var total = 0;
    state.hariIni.done.forEach((key, runs) => total += runs * _energiPerRun(key));
    return total;
  }

  TargetMaterial? _tabungan(String id) {
    for (final t in state.targetMaterial) {
      if (t.id == id) return t;
    }
    return null;
  }

  int _energiPerRun(String key) {
    if (key.startsWith('act:')) return state.activityById(key.substring(4))?.energiPerRound ?? 0;
    if (key.startsWith('tm:')) return _tabungan(key.substring(3))?.energi ?? 0;
    if (key.startsWith('stage:')) {
      for (final st in state.chars.stageTasks) {
        if (st.id == key.substring(6)) return st.energiPerRun;
      }
    }
    return 0;
  }

  String _labelTask(String key, int runs) {
    if (key.startsWith('tm:')) {
      final t = _tabungan(key.substring(3));
      return '${t?.stage ?? 'Tabungan material'} ×$runs';
    }
    if (key.startsWith('act:')) {
      final a = state.activityById(key.substring(4));
      return '${a?.nama ?? 'Aktivitas'} ×$runs';
    }
    if (key.startsWith('stage:')) {
      for (final st in state.chars.stageTasks) {
        if (st.id == key.substring(6)) return '${st.characterNama} · ${st.namaStage} ×$runs';
      }
      return 'Stage karakter ×$runs';
    }
    return key;
  }

  /// Terapkan (sign = 1) atau batalkan (sign = -1) hasil sebuah task ke stok.
  void _efek(String key, int runs, int sign) {
    if (key == keyWilderness) {
      final cs = state.chars;
      final dust = cs.getMaterialTarget('Dust');
      final sharp = cs.getMaterialTarget('Sharpodonty');
      if (dust != null) dust.stok = max(0, dust.stok + sign * cs.dailyDust);
      if (sharp != null) sharp.stok = max(0, sharp.stok + sign * cs.dailySharpodonty);
      return;
    }
    if (key.startsWith('tm:')) {
      final t = _tabungan(key.substring(3));
      if (t == null) return;
      final m = stokMaterial(state, t.material);
      m.stok = max(0, m.stok + sign * (t.perRun * runs).round());
      return;
    }
    if (key.startsWith('act:')) {
      final a = state.activityById(key.substring(4));
      if (a == null) return;
      for (final h in a.hasil) {
        final r = state.resourceById(h.resourceId);
        if (r != null) r.stok = max(0, r.stok + sign * h.jumlahPerRound * runs);
      }
      return;
    }
    if (key.startsWith('stage:')) {
      final id = key.substring(6);
      for (final st in state.chars.stageTasks) {
        if (st.id != id) continue;
        st.runsSelesai = max(0, st.runsSelesai + sign * runs);
        if (st.hasProgressBar) {
          for (final m in st.materialsInfo) {
            final t = state.chars.getMaterialTarget(m.nama);
            if (t != null) t.stok = max(0, t.stok + sign * (m.jumlahPerRun * runs).round());
          }
        }
        return;
      }
    }
  }

  /// Dari versi lama: stage resource/insight otomatis selesai kalau semua
  /// materialnya sudah tercapai (dan kembali lagi kalau stok dikurangi).
  void _autoCompleteStage() {
    final cs = state.chars;
    for (final st in cs.stageTasks) {
      if (!st.hasProgressBar || st.materialsInfo.isEmpty) continue;
      final tercapai = st.materialsInfo.every((m) {
        final t = cs.getMaterialTarget(m.nama);
        return t != null && t.stok >= t.target;
      });
      if (tercapai) {
        if (!st.selesai) {
          cs.autoCompleteSnapshot[st.id] = st.runsSelesai;
          st.runsSelesai = st.totalRuns;
        }
      } else {
        final sebelum = cs.autoCompleteSnapshot[st.id];
        if (sebelum != null && st.runsSelesai >= st.totalRuns) {
          st.runsSelesai = sebelum;
          cs.autoCompleteSnapshot.remove(st.id);
        }
      }
    }
  }

  // ── aksi harian ───────────────────────────────────────────────────────────

  /// Tandai task selesai. [runs] = jumlah run yang benar-benar dikerjakan
  /// (default sesuai rencana). 0 = dilewati hari ini (energinya dipakai task lain).
  Future<void> centang(TodayTask t, {int? runs}) async {
    if (t.done) return;
    _simpanUndo();
    if (t.key == keyWilderness) {
      state.hariIni.wildernessDone = true;
      _efek(t.key, 1, 1);
    } else {
      final n = max(0, runs ?? t.runs);
      state.hariIni.done[t.key] = n;
      _efek(t.key, n, 1);
    }
    await _commit();
  }

  Future<void> batalCentang(TodayTask t) async {
    _simpanUndo();
    if (t.key == keyWilderness) {
      if (!state.hariIni.wildernessDone) return;
      state.hariIni.wildernessDone = false;
      _efek(t.key, 1, -1);
    } else {
      final runs = state.hariIni.done.remove(t.key);
      if (runs == null) return;
      _efek(t.key, runs, -1);
    }
    await _commit();
  }

  Future<void> toggle(TodayTask t) => t.done ? batalCentang(t) : centang(t);

  /// Ubah jumlah run yang dikerjakan untuk sebuah task (dari sheet − / +).
  Future<void> aturRuns(TodayTask t, int runs) async {
    if (t.key == keyWilderness) return;
    _simpanUndo();
    final lama = state.hariIni.done.remove(t.key);
    if (lama != null) _efek(t.key, lama, -1);
    final n = max(0, runs);
    state.hariIni.done[t.key] = n;
    _efek(t.key, n, 1);
    await _commit();
  }

  /// Centang semua task yang belum. Mengembalikan jumlah task yang dicentang.
  Future<int> selesaikanSemua() async {
    final belum = plan.belum;
    if (belum.isEmpty) return 0;
    _simpanUndo();
    for (final t in belum) {
      if (t.key == keyWilderness) {
        state.hariIni.wildernessDone = true;
        _efek(t.key, 1, 1);
      } else {
        state.hariIni.done[t.key] = t.runs;
        _efek(t.key, t.runs, 1);
      }
    }
    await _commit();
    return belum.length;
  }

  Future<void> tambahEnergiEkstra(int n) async {
    _simpanUndo();
    state.hariIni.energiEkstra = max(0, state.hariIni.energiEkstra + n);
    await _commit();
  }

  Future<void> resetHariIni() async {
    _simpanUndo();
    state.hariIni.done.forEach((key, runs) => _efek(key, runs, -1));
    if (state.hariIni.wildernessDone) _efek(keyWilderness, 1, -1);
    // Stage yang sudah dihapus tidak bisa dibatalkan efeknya, jadi catatannya tetap.
    state.hariIni = DayProgress(
      gameDate: state.hariIni.gameDate,
      energiTerpakaiLain: state.hariIni.energiTerpakaiLain,
      selesaiLain: state.hariIni.selesaiLain,
    );
    await _commit();
  }

  // ── stok ("+ Tambah" / atur total) ────────────────────────────────────────

  Future<void> ubahStokResource(String id, {int? tambah, int? total}) async {
    final r = state.resourceById(id);
    if (r == null) return;
    _simpanUndo();
    if (total != null) r.stok = max(0, total);
    if (tambah != null) r.stok = max(0, r.stok + tambah);
    await _commit();
  }

  /// Atur stok satu item dari layar Stok item (item baru dibuat kalau belum ada).
  Future<void> aturStokItem(String nama, int total) async {
    _simpanUndo();
    stokMaterial(state, nama).stok = max(0, total);
    await _commit();
  }

  /// Terapkan hasil "Hitung ulang" dari web planner. Mengembalikan jumlah karakter yang diperbarui.
  Future<int> terapkanHitungUlang(List<Map<String, dynamic>> hasil) async {
    _simpanUndo();
    final n = terapkanHasilHitung(state, hasil);
    await _commit();
    return n;
  }

  Future<void> ubahStokMaterial(String nama, {int? tambah, int? total}) async {
    final t = state.chars.getMaterialTarget(nama);
    if (t == null) return;
    _simpanUndo();
    if (total != null) t.stok = max(0, total);
    if (tambah != null) t.stok = max(0, t.stok + tambah);
    await _commit();
  }

  // ── pengaturan ────────────────────────────────────────────────────────────

  Future<void> tutupInfoBaru() async {
    settings.infoDilihat = infoVersi;
    await _commit();
  }

  /// Nama tugas yang sudah dicentang hari ini (untuk riwayat).
  List<String> get selesaiHariIni => [
        for (final e in state.hariIni.done.entries)
          if (e.value > 0) _labelTask(e.key, e.value),
        ...state.hariIni.selesaiLain,
        if (state.hariIni.wildernessDone) 'Wilderness',
      ];

  int get energiTerpakaiHariIni => _energiTerpakaiDone() + state.hariIni.energiTerpakaiLain;

  Future<void> simpanSettings({
    int? energiPerHari,
    int? resetHour,
    bool? resetOtomatis,
    bool? karakterDulu,
    bool? onboardingSelesai,
    bool? pengingatReset,
    bool? pengingatEvent,
    String? modePemandu,
    String? isiBubble,
  }) async {
    if (modePemandu != null) settings.modePemandu = modePemandu;
    if (isiBubble != null) settings.isiBubble = isiBubble;
    if (pengingatReset != null) settings.pengingatReset = pengingatReset;
    if (pengingatEvent != null) settings.pengingatEvent = pengingatEvent;
    if (resetOtomatis != null) {
      settings.resetOtomatis = resetOtomatis;
      if (resetOtomatis) resetHour = jamResetDefault();
    }
    if (energiPerHari != null) settings.energiPerHari = max(1, energiPerHari);
    if (karakterDulu != null) settings.karakterDulu = karakterDulu;
    if (onboardingSelesai != null) settings.onboardingSelesai = onboardingSelesai;
    if (resetHour != null && resetHour != settings.resetHour) {
      settings.resetHour = min(23, max(0, resetHour));
      _cekRollover();
    }
    await _commit();
  }

  /// Mengosongkan semua stok, progress karakter, dan history. Resource,
  /// aktivitas, dan karakter tetap ada. Masih bisa di-undo selama hari yang sama.
  Future<void> resetSemua() async {
    _simpanUndo();
    for (final r in state.resources) {
      r.stok = 0;
    }
    for (final m in state.chars.materialTargets) {
      m.stok = 0;
    }
    for (final st in state.chars.stageTasks) {
      st.runsSelesai = 0;
    }
    state.chars.autoCompleteSnapshot.clear();
    state.history.clear();
    state.hariIni = DayProgress(gameDate: formatGameDate(gameToday));
    await _commit();
  }

  // ── resource & aktivitas ──────────────────────────────────────────────────

  Future<void> simpanResource(Resource r) async {
    _simpanUndo();
    final i = state.resources.indexWhere((x) => x.id == r.id);
    if (i == -1) {
      state.resources.add(r);
    } else {
      state.resources[i] = r;
    }
    await _commit();
  }

  Future<void> hapusResource(String id) async {
    _simpanUndo();
    state.resources.removeWhere((r) => r.id == id);
    for (final a in state.activities) {
      a.hasil.removeWhere((h) => h.resourceId == id);
    }
    await _commit();
  }

  Future<void> simpanActivity(Activity a) async {
    _simpanUndo();
    final i = state.activities.indexWhere((x) => x.id == a.id);
    if (i == -1) {
      a.prioritas = state.activities.length + 1;
      state.activities.add(a);
    } else {
      state.activities[i] = a;
    }
    await _commit();
  }

  Future<void> hapusActivity(String id) async {
    _simpanUndo();
    state.activities.removeWhere((a) => a.id == id);
    state.hariIni.done.remove(keyActivity(id));
    _rapikanPrioritas();
    await _commit();
  }

  /// [newIndex] sudah disesuaikan oleh ReorderableListView.onReorderItem.
  Future<void> urutkanActivity(int oldIndex, int newIndex) async {
    final sorted = List<Activity>.from(state.activities)..sort((a, b) => a.prioritas.compareTo(b.prioritas));
    final item = sorted.removeAt(oldIndex);
    sorted.insert(newIndex, item);
    for (var i = 0; i < sorted.length; i++) {
      sorted[i].prioritas = i + 1;
    }
    await _commit();
  }

  void _rapikanPrioritas() {
    final sorted = List<Activity>.from(state.activities)..sort((a, b) => a.prioritas.compareTo(b.prioritas));
    for (var i = 0; i < sorted.length; i++) {
      sorted[i].prioritas = i + 1;
    }
  }

  // ── tabungan material ─────────────────────────────────────────────────────

  Future<void> tambahTabungan({
    required String material,
    required int jumlah,
    required StageKatalog stage,
    int? stokSekarang,
  }) async {
    _simpanUndo();
    tambahTargetMaterial(state, material: material, jumlah: jumlah, stage: stage, stokSekarang: stokSekarang);
    await _commit();
  }

  Future<void> ubahTabungan(String id, {int? jumlah, StageKatalog? stage}) async {
    _simpanUndo();
    ubahTargetMaterial(state, id, jumlah: jumlah, stage: stage);
    await _commit();
  }

  Future<void> hapusTabungan(String id) async {
    _simpanUndo();
    hapusTargetMaterial(state, id);
    await _commit();
  }

  List<UsulanKonversi> get usulanKonversiAktivitas => usulanKonversi(state, katalog);

  Future<void> konversiAktivitas(UsulanKonversi u, {required int jumlah, int? stok}) async {
    _simpanUndo();
    konversiKeTargetMaterial(state, u, jumlah: jumlah, stok: stok);
    await _commit();
  }

  Future<void> ubahPneumaKeNamaResmi() async {
    _simpanUndo();
    konversiPneuma(state);
    await _commit();
  }

  Future<void> pasangPneuma(int targetEntirety, {int? targetElement}) async {
    _simpanUndo();
    pasangTemplatePneuma(state, targetEntirety: targetEntirety, targetElement: targetElement);
    await _commit();
  }

  // ── event ─────────────────────────────────────────────────────────────────

  List<RingkasanEvent> get semuaEvent => daftarEvent(state, gameToday);

  /// Tanggal akhir default untuk event baru (akhir patch − beberapa hari).
  String deadlineDefault() {
    final d = jadwal.deadlineAkhirPatch(gameToday) ?? gameToday.add(const Duration(days: 14));
    return formatGameDate(d);
  }

  Future<void> simpanEventForm(EventForm f) async {
    _simpanUndo();
    simpanEvent(state, f);
    await _commit();
  }

  Future<void> hapusEventDenganKunci(String kunci) async {
    _simpanUndo();
    hapusEvent(state, kunci);
    await _commit();
  }

  // ── karakter ──────────────────────────────────────────────────────────────

  List<CharacterPlan> get karakter => state.chars.characters;

  bool karakterSudahAda(String nama) => idKarakterBernama(state, nama) != null;

  /// Pilih file JSON dari penyimpanan. null = dibatalkan.
  /// Melempar [FormatException] kalau isinya bukan hasil planner.
  Future<Map<String, dynamic>?> pilihFileKarakter() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (result == null || result.files.single.path == null) return null;
    final content = await File(result.files.single.path!).readAsString();
    final decoded = jsonDecode(content);
    if (decoded is! Map || !jsonKarakterValid(Map<String, dynamic>.from(decoded))) {
      throw const FormatException('File bukan hasil planner Kornblume');
    }
    return Map<String, dynamic>.from(decoded);
  }

  /// Tambah karakter baru, atau update rencananya kalau sudah ada.
  /// Mengembalikan pesan untuk ditampilkan.
  Future<String> simpanKarakterDariJson(Map<String, dynamic> json) async {
    if (!jsonKarakterValid(json)) return tx.karakterTidakDikenali;
    _simpanUndo();
    final hasil = tambahAtauGantiKarakter(state, json);
    await _commit();
    return hasil.diperbarui ? tx.rencanaDiperbarui(hasil.nama) : tx.karakterDitambahkan(hasil.nama);
  }

  Future<void> hapusKarakter(String characterId) async {
    _simpanUndo();
    hapusKarakterDariState(state, characterId);
    await _commit();
  }

  /// Perkiraan hari sampai semua karakter selesai, dengan energi yang tersisa
  /// setelah event. null kalau tidak ada karakter.
  int? get perkiraanHariKarakter {
    if (karakter.isEmpty) return null;
    final sisa = karakter.fold<int>(0, (s, c) => s + sisaEnergiKarakter(state, c.characterNama));
    if (sisa <= 0) return 0;
    final perHari = max(1, settings.energiPerHari - energiEventPerHari(plan));
    return (sisa / perHari).ceil();
  }

  // ── export / import config (resource & aktivitas) ─────────────────────────

  Future<String?> exportConfig() async {
    final data = {
      'resources': state.resources.map((r) => {...r.toJson(), 'stok': 0}).toList(),
      'activities': state.activities.map((a) => a.toJson()).toList(),
    };
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(data)));
    return FilePicker.platform.saveFile(
      dialogTitle: tx.simpanConfig,
      fileName: 'r1999_config_export.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: bytes,
    );
  }

  // ── cadangan lengkap ──────────────────────────────────────────────────────

  /// Simpan SEMUA data ke satu file (untuk pindah HP / jaga-jaga).
  Future<String?> eksporCadangan() async {
    final sekarang = DateTime.now();
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(buatCadangan(state, waktu: sekarang))));
    return FilePicker.platform.saveFile(
      dialogTitle: tx.cadanganSimpan,
      fileName: namaFileCadangan(sekarang),
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: bytes,
    );
  }

  /// Ganti SEMUA data dengan isi file cadangan (bisa dibatalkan lewat BATALKAN).
  /// null = batal memilih file.
  Future<String?> imporCadangan() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (result == null || result.files.single.path == null) return null;
    try {
      final json = Map<String, dynamic>.from(
          jsonDecode(await File(result.files.single.path!).readAsString()) as Map);
      // File "backup config" versi lama (hanya event & aktivitas) juga diterima.
      if (!apakahCadangan(json) && (json.containsKey('resources') || json.containsKey('activities'))) {
        return await _terapkanConfig(json);
      }
      final baru = bacaCadangan(json);
      if (baru == null) return tx.cadanganTidakDikenali;
      _simpanUndo();
      _state = baru;
      _cekRollover();
      await _commit();
      return tx.cadanganDipulihkan;
    } catch (_) {
      return tx.cadanganTidakDikenali;
    }
  }

  /// Ganti resource & aktivitas dengan isi file. Stok resource dengan id yang
  /// sama tetap dipertahankan.
  Future<String?> importConfig() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (result == null || result.files.single.path == null) return null;
    try {
      final json = Map<String, dynamic>.from(
          jsonDecode(await File(result.files.single.path!).readAsString()) as Map);
      if (apakahCadangan(json)) return tx.iniFileCadangan;
      return await _terapkanConfig(json);
    } catch (_) {
      return tx.gagalImport;
    }
  }

  /// Isi file config lama: ganti resource & aktivitas, stok dengan id sama dipertahankan.
  Future<String> _terapkanConfig(Map<String, dynamic> json) async {
    try {
      final stokLama = {for (final r in state.resources) r.id: r.stok};
      final hasil = migrasiDariVersiLama(modul1: json, gameToday: state.hariIni.gameDate);
      _simpanUndo();
      state.resources = hasil.state.resources;
      for (final r in state.resources) {
        r.stok = stokLama[r.id] ?? 0;
      }
      state.activities = hasil.state.activities;
      state.hariIni.done.removeWhere((k, _) => k.startsWith('act:'));
      await _commit();
      return tx.configDiimport(state.resources.length, state.activities.length);
    } catch (_) {
      return tx.gagalImport;
    }
  }
}
