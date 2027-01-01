// Event limited: daftar, form, simpan, salin, hapus.
//
// Satu event = beberapa koin (resource dengan deadline) + beberapa stage
// (aktivitas yang menghasilkan koin itu). Dikelompokkan lewat `grup`.
// Resource event lama (tanpa grup) tetap dikenali sebagai event sendiri-sendiri.
//
// Murni Dart supaya bisa dites (test/event_ops_test.dart).

import 'dart:math';

import 'package:uuid/uuid.dart';

import '../l10n/teks.dart';
import '../models/activity_model.dart';
import '../models/planner_state_model.dart';
import '../models/resource_model.dart';
import 'today_planner.dart';

const _uuid = Uuid();

String kunciEvent(Resource r) => r.grup ?? 'res:${r.id}';

class RingkasanEvent {
  final String kunci;
  final String nama;
  final String deadline;
  final bool aktif;
  final List<Resource> koin;
  final List<Activity> stage;
  const RingkasanEvent({
    required this.kunci,
    required this.nama,
    required this.deadline,
    required this.aktif,
    required this.koin,
    required this.stage,
  });

  int get stok => koin.fold(0, (s, r) => s + r.stok);
  int get target => koin.fold(0, (s, r) => s + r.target);
}

/// Semua event, yang aktif dulu (deadline terdekat), lalu yang sudah berakhir (terbaru dulu).
List<RingkasanEvent> daftarEvent(PlannerState s, DateTime gameToday) {
  final grup = <String, List<Resource>>{};
  for (final r in s.resources) {
    if (r.deadline == null) continue;
    grup.putIfAbsent(kunciEvent(r), () => []).add(r);
  }
  final hasil = <RingkasanEvent>[];
  grup.forEach((kunci, koin) {
    final ids = koin.map((r) => r.id).toSet();
    final gid = koin.first.grup;
    final stage = s.activities
        .where((a) => (gid != null && a.grup == gid) || a.hasil.any((h) => ids.contains(h.resourceId)))
        .toList()
      ..sort((a, b) => a.prioritas.compareTo(b.prioritas));
    final deadline = koin.map((r) => r.deadline!).reduce((a, b) => a.compareTo(b) >= 0 ? a : b);
    hasil.add(RingkasanEvent(
      kunci: kunci,
      nama: koin.first.grupNama ?? koin.first.nama,
      deadline: deadline,
      aktif: sisaHariDeadline(deadline, gameToday) >= 1,
      koin: koin,
      stage: stage,
    ));
  });
  hasil.sort((a, b) {
    if (a.aktif != b.aktif) return a.aktif ? -1 : 1;
    return a.aktif ? a.deadline.compareTo(b.deadline) : b.deadline.compareTo(a.deadline);
  });
  return hasil;
}

// ── Form ────────────────────────────────────────────────────────────────────

class KoinForm {
  String? resourceId;
  String nama;
  int target;
  KoinForm({this.resourceId, required this.nama, required this.target});
}

class StageForm {
  String? activityId;
  String nama;
  int energi;
  int? maxRun;

  /// index koin di [EventForm.koin] -> jumlah per run
  Map<int, int> hasil;
  StageForm({this.activityId, required this.nama, required this.energi, this.maxRun, Map<int, int>? hasil})
      : hasil = hasil ?? {};
}

class EventForm {
  /// null = event baru. `res:<id>` = event lama tanpa grup.
  String? kunci;
  String nama;
  String deadline;
  bool allIn;
  List<KoinForm> koin;
  List<StageForm> stage;

  EventForm({
    this.kunci,
    required this.nama,
    required this.deadline,
    this.allIn = false,
    required this.koin,
    required this.stage,
  });

  factory EventForm.kosong(String deadline) => EventForm(
        nama: '',
        deadline: deadline,
        koin: [KoinForm(nama: '', target: 0)],
        stage: [StageForm(nama: '', energi: 20)],
      );

  /// Pesan kesalahan untuk ditampilkan, atau null kalau valid.
  String? periksa([Teks tx = const TeksId()]) {
    if (nama.trim().isEmpty) return tx.cekNamaEvent;
    if (koin.isEmpty || koin.any((k) => k.nama.trim().isEmpty)) return tx.cekNamaKoin;
    if (koin.every((k) => k.target <= 0)) return tx.cekTargetKoin;
    if (stage.isEmpty || stage.any((st) => st.nama.trim().isEmpty)) return tx.cekNamaStage;
    if (stage.every((st) => st.hasil.values.every((v) => v <= 0))) return tx.cekHasilStage;
    return null;
  }
}

/// Isi form dari event yang sudah ada (untuk diedit).
EventForm formDariEvent(RingkasanEvent e) {
  final idxKoin = {for (var i = 0; i < e.koin.length; i++) e.koin[i].id: i};
  return EventForm(
    kunci: e.kunci,
    nama: e.nama,
    deadline: e.deadline,
    allIn: e.koin.any((r) => r.allIn),
    koin: [for (final r in e.koin) KoinForm(resourceId: r.id, nama: r.nama, target: r.target)],
    stage: [
      for (final a in e.stage)
        StageForm(
          activityId: a.id,
          nama: a.nama,
          energi: a.energiPerRound,
          maxRun: a.maxRoundPerHari,
          hasil: {
            for (final h in a.hasil)
              if (idxKoin.containsKey(h.resourceId)) idxKoin[h.resourceId]!: h.jumlahPerRound,
          },
        ),
    ],
  );
}

/// Salinan event lama untuk patch baru: angka sama, stok mulai 0, deadline baru.
EventForm salinEvent(RingkasanEvent e, String deadlineBaru) {
  final f = formDariEvent(e);
  return EventForm(
    nama: f.nama,
    deadline: deadlineBaru,
    allIn: f.allIn,
    koin: [for (final k in f.koin) KoinForm(nama: k.nama, target: k.target)],
    stage: [for (final st in f.stage) StageForm(nama: st.nama, energi: st.energi, maxRun: st.maxRun, hasil: Map.of(st.hasil))],
  );
}

/// Simpan event baru / perubahan. Stok koin yang sudah ada tetap.
void simpanEvent(PlannerState s, EventForm f) {
  final lama = f.kunci == null ? null : _cariEvent(s, f.kunci!);
  final grupId = lama?.koin.first.grup ?? _uuid.v4();

  // Koin
  final idPerIndex = <int, String>{};
  final idDipakai = <String>{};
  for (var i = 0; i < f.koin.length; i++) {
    final k = f.koin[i];
    final ada = k.resourceId == null ? null : s.resourceById(k.resourceId!);
    if (ada != null) {
      ada
        ..nama = k.nama.trim()
        ..target = max(0, k.target)
        ..deadline = f.deadline
        ..allIn = f.allIn
        ..grup = grupId
        ..grupNama = f.nama.trim();
      idPerIndex[i] = ada.id;
    } else {
      final r = Resource(
        id: _uuid.v4(),
        nama: k.nama.trim(),
        target: max(0, k.target),
        stok: 0,
        deadline: f.deadline,
        allIn: f.allIn,
        grup: grupId,
        grupNama: f.nama.trim(),
      );
      s.resources.add(r);
      idPerIndex[i] = r.id;
    }
    idDipakai.add(idPerIndex[i]!);
  }

  // Koin yang dihapus dari form
  final koinDibuang = lama?.koin.map((r) => r.id).where((id) => !idDipakai.contains(id)).toSet() ?? <String>{};
  s.resources.removeWhere((r) => koinDibuang.contains(r.id));
  for (final a in s.activities) {
    a.hasil.removeWhere((h) => koinDibuang.contains(h.resourceId));
  }

  // Stage
  // Hasil aktivitas ke resource di luar event ini (misal target pribadi) dipertahankan.
  final idKoinEvent = {...idDipakai, ...koinDibuang, ...?lama?.koin.map((r) => r.id)};
  var prioritasBaru = s.activities.isEmpty ? 1 : s.activities.map((a) => a.prioritas).reduce(max) + 1;
  final stageDipakai = <String>{};
  for (final st in f.stage) {
    final hasil = [
      for (final e in st.hasil.entries)
        if (e.value > 0 && idPerIndex.containsKey(e.key))
          ActivityResult(resourceId: idPerIndex[e.key]!, jumlahPerRound: e.value),
    ];
    final ada = st.activityId == null ? null : s.activityById(st.activityId!);
    if (ada != null) {
      ada
        ..nama = st.nama.trim()
        ..energiPerRound = max(0, st.energi)
        ..maxRoundPerHari = st.maxRun
        ..hasil = [...ada.hasil.where((h) => !idKoinEvent.contains(h.resourceId)), ...hasil]
        ..grup = grupId;
      stageDipakai.add(ada.id);
    } else {
      final a = Activity(
        id: _uuid.v4(),
        nama: st.nama.trim(),
        energiPerRound: max(0, st.energi),
        hasil: hasil,
        prioritas: prioritasBaru++,
        maxRoundPerHari: st.maxRun,
        grup: grupId,
      );
      s.activities.add(a);
      stageDipakai.add(a.id);
    }
  }

  // Stage yang dihapus dari form
  final stageDibuang = lama?.stage.map((a) => a.id).where((id) => !stageDipakai.contains(id)).toSet() ?? <String>{};
  s.activities.removeWhere((a) => stageDibuang.contains(a.id));
  for (final id in stageDibuang) {
    s.hariIni.done.remove(keyActivity(id));
  }
}

void hapusEvent(PlannerState s, String kunci) {
  final e = _cariEvent(s, kunci);
  if (e == null) return;
  final koin = e.koin.map((r) => r.id).toSet();
  final stage = e.stage.map((a) => a.id).toSet();
  s.resources.removeWhere((r) => koin.contains(r.id));
  s.activities.removeWhere((a) => stage.contains(a.id));
  for (final a in s.activities) {
    a.hasil.removeWhere((h) => koin.contains(h.resourceId));
  }
  for (final id in stage) {
    s.hariIni.done.remove(keyActivity(id));
  }
}

RingkasanEvent? _cariEvent(PlannerState s, String kunci) {
  for (final e in daftarEvent(s, DateTime(2000))) {
    if (e.kunci == kunci) return e;
  }
  return null;
}
