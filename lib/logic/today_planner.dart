// Mesin perencanaan harian (satu pool energi untuk semua).
//
// Urutan alokasi energi:
//   1. Task yang sudah dicentang hari ini memakai energi sesuai run yang dikerjakan.
//   2. Aktivitas gratis (0 energi) -> dihitung sebagai pemasukan, juga untuk hari-hari ke depan.
//   3. Event (resource dengan deadline) -> "secukupnya": kekurangan (setelah dikurangi
//      pemasukan gratis sampai deadline) dibagi rata ke sisa hari. Atau all-in.
//   4. Karakter & target pribadi (urutan sesuai settings.karakterDulu), memakai sisa energi.
//   5. Wilderness (0 energi).
//
// Task yang sudah dicentang tidak direncanakan ulang di hari yang sama, jadi kalau
// kamu cuma sempat sebagian run, sisa energinya otomatis mengalir ke task berikutnya.
//
// File ini murni Dart (tanpa Flutter) supaya mudah dites. Prototipe & simulasinya
// sudah diuji: event tetap tercapai walau bolos beberapa hari, dst.

import 'dart:math';

import '../l10n/teks.dart';
import '../models/activity_model.dart';
import '../models/planner_state_model.dart';
import '../models/resource_model.dart';
import '../models/stage_task_model.dart';
import '../models/target_material_model.dart';
import 'target_material_ops.dart';

enum TaskSection { event, karakter, target, gratis, wilderness }

String labelSection(Teks tx, TaskSection s) => switch (s) {
      TaskSection.event => tx.seksiEvent,
      TaskSection.karakter => tx.seksiKarakter,
      TaskSection.target => tx.seksiTarget,
      TaskSection.gratis => tx.seksiGratis,
      TaskSection.wilderness => tx.seksiWilderness,
    };

const keyWilderness = 'wild';

String keyActivity(String id) => 'act:$id';

/// Kunci ⭐ prioritas (disimpan di settings.bintang).
String kunciBintangKarakter(String nama) => 'k:$nama';
String kunciBintangTabungan(String id) => 'tm:$id';
String kunciBintangResource(String id) => 'r:$id';
String keyStage(String id) => 'stage:$id';

class TodayTask {
  final String key;
  final TaskSection section;
  final String title;
  final String subtitle;

  /// Run yang direncanakan (atau yang dikerjakan, kalau [done]).
  final int runs;
  final int energiPerRun;
  final bool done;
  final String hasilText;

  /// Nama karakter untuk tugas stage karakter (untuk icon). null untuk lainnya.
  final String? karakter;

  /// Nama material untuk tugas tabungan material (untuk icon).
  final String? material;

  const TodayTask({
    required this.key,
    required this.section,
    required this.title,
    required this.subtitle,
    required this.runs,
    required this.energiPerRun,
    required this.done,
    required this.hasilText,
    this.karakter,
    this.material,
  });

  int get energi => runs * energiPerRun;
}

class TodayPlan {
  final List<TodayTask> tasks;
  final int energiTotal;
  final int energiSisa;
  final List<String> peringatan;

  const TodayPlan({
    required this.tasks,
    required this.energiTotal,
    required this.energiSisa,
    required this.peringatan,
  });

  int get energiTerpakai => energiTotal - energiSisa;
  List<TodayTask> get belum => tasks.where((t) => !t.done).toList();
  bool get adaTask => tasks.isNotEmpty;
  bool get semuaSelesai => tasks.isNotEmpty && tasks.every((t) => t.done);
}

// ── helpers ──────────────────────────────────────────────────────────────────

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Jumlah hari tersisa sampai deadline, termasuk hari ini. 0 = sudah lewat.
int sisaHariDeadline(String deadline, DateTime gameToday) {
  final d = DateTime.tryParse(deadline);
  if (d == null) return 0;
  final diff = _dateOnly(d).difference(_dateOnly(gameToday)).inDays + 1;
  return diff < 0 ? 0 : diff;
}

bool eventAktif(Resource r, DateTime gameToday) =>
    r.deadline != null && sisaHariDeadline(r.deadline!, gameToday) >= 1;

bool eventLewat(Resource r, DateTime gameToday) =>
    r.deadline != null && sisaHariDeadline(r.deadline!, gameToday) <= 0;

/// Pemisah ribuan yang dipakai [formatAngka]. Diatur provider sesuai bahasa
/// ('.' Indonesia, ',' English).
String pemisahRibuan = '.';

/// Tanggal untuk ditampilkan: '2026-12-21' → '21-12-2026'. Data tetap disimpan '2026-12-21'.
String tanggalTampil(String iso) {
  final p = iso.split('-');
  if (p.length != 3) return iso;
  return '${p[2].padLeft(2, '0')}-${p[1].padLeft(2, '0')}-${p[0]}';
}

String formatAngka(num n) {
  final v = n.round();
  final neg = v < 0;
  final s = v.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(pemisahRibuan);
    buf.write(s[i]);
  }
  return neg ? '-$buf' : buf.toString();
}

String _kategoriLabel(StageKategori k) {
  switch (k) {
    case StageKategori.resource:
      return 'Resource';
    case StageKategori.insight:
      return 'Insight';
    case StageKategori.farming:
      return 'Farming';
  }
}

String _hasilActivity(Activity a, int runs, PlannerState s) {
  if (runs <= 0) return '';
  final parts = <String>[];
  for (final h in a.hasil) {
    final r = s.resourceById(h.resourceId);
    parts.add('+${formatAngka(h.jumlahPerRound * runs)} ${r?.nama ?? '?'}');
  }
  return parts.join(' · ');
}

String _hasilTabungan(TargetMaterial t, int runs) {
  if (runs <= 0) return '';
  final bulat = t.perRun == t.perRun.roundToDouble();
  return '${bulat ? '+' : '~'}${formatAngka(t.perRun * runs)} ${t.material}';
}

String _hasilStage(StageTask st, int runs) {
  if (runs <= 0 || st.materialsInfo.isEmpty) return '';
  final prefix = st.hasProgressBar ? '+' : '~';
  return st.materialsInfo
      .take(3)
      .map((m) => '$prefix${formatAngka(m.jumlahPerRun * runs)} ${m.nama}')
      .join(' · ');
}

// ── mesin utama ──────────────────────────────────────────────────────────────

TodayPlan hitungRencanaHariIni(PlannerState s, DateTime gameToday, {Teks tx = const TeksId()}) {
  final total = s.settings.energiPerHari + s.hariIni.energiEkstra;
  var budget = total - s.hariIni.energiTerpakaiLain;
  final peringatan = <String>[];
  final done = s.hariIni.done;

  final bySection = <TaskSection, List<TodayTask>>{for (final sec in TaskSection.values) sec: []};
  final doneBySection = <TaskSection, List<TodayTask>>{for (final sec in TaskSection.values) sec: []};

  final acts = List<Activity>.from(s.activities)..sort((a, b) => a.prioritas.compareTo(b.prioritas));
  final stageById = {for (final st in s.chars.stageTasks) st.id: st};
  final tabunganById = {for (final t in s.targetMaterial) t.id: t};

  /// Material yang akan didapat dari tugas karakter hari ini (supaya tabungan
  /// tidak mengejar material yang sama dua kali).
  final produksiKarakter = <String, double>{};

  TaskSection sectionActivity(Activity a) {
    if (a.isGratis) return TaskSection.gratis;
    final rs = a.hasil.map((h) => s.resourceById(h.resourceId)).whereType<Resource>();
    if (rs.any((r) => r.isEvent)) return TaskSection.event;
    return TaskSection.target;
  }

  String subtitleActivity(Activity a, TaskSection sec) {
    switch (sec) {
      case TaskSection.event:
        final rs = a.hasil
            .map((h) => s.resourceById(h.resourceId))
            .whereType<Resource>()
            .where((r) => r.deadline != null)
            .toList();
        if (rs.isEmpty) return tx.seksiEvent;
        final sisa = rs.map((r) => sisaHariDeadline(r.deadline!, gameToday)).reduce(min);
        if (sisa <= 0) return tx.subEventBerakhir;
        if (sisa == 1) return tx.subEventHariTerakhir;
        return tx.subEventSisa(sisa);
      case TaskSection.gratis:
        return tx.subRutinGratis;
      default:
        return tx.seksiTarget;
    }
  }

  // 1. Yang sudah dicentang hari ini
  done.forEach((key, runs) {
    if (key.startsWith('act:')) {
      final a = s.activityById(key.substring(4));
      if (a == null) return;
      budget -= runs * a.energiPerRound;
      final sec = sectionActivity(a);
      doneBySection[sec]!.add(TodayTask(
        key: key,
        section: sec,
        title: a.nama,
        subtitle: subtitleActivity(a, sec),
        runs: runs,
        energiPerRun: a.energiPerRound,
        done: true,
        hasilText: _hasilActivity(a, runs, s),
      ));
    } else if (key.startsWith('tm:')) {
      final t = tabunganById[key.substring(3)];
      if (t == null) return;
      budget -= runs * t.energi;
      doneBySection[TaskSection.target]!.add(TodayTask(
        key: key,
        section: TaskSection.target,
        title: t.stage,
        subtitle: tx.subTabungan(t.material),
        runs: runs,
        energiPerRun: t.energi,
        done: true,
        hasilText: _hasilTabungan(t, runs),
        material: t.material,
      ));
    } else if (key.startsWith('stage:')) {
      final st = stageById[key.substring(6)];
      if (st == null) return;
      budget -= runs * st.energiPerRun;
      doneBySection[TaskSection.karakter]!.add(TodayTask(
        key: key,
        section: TaskSection.karakter,
        title: st.namaStage,
        subtitle: '${st.characterNama} · ${_kategoriLabel(st.kategori)}',
        runs: runs,
        energiPerRun: st.energiPerRun,
        done: true,
        hasilText: _hasilStage(st, runs),
        karakter: st.characterNama,
      ));
    }
  });

  // Pemasukan gratis: per hari (untuk proyeksi) & sisa hari ini (yang belum dicentang)
  final gratisPerHari = <String, int>{};
  final gratisHariIni = <String, int>{};
  for (final a in acts.where((a) => a.isGratis)) {
    final n = a.maxRoundPerHari ?? 1;
    final sudah = done.containsKey(keyActivity(a.id));
    for (final h in a.hasil) {
      gratisPerHari[h.resourceId] = (gratisPerHari[h.resourceId] ?? 0) + h.jumlahPerRound * n;
      if (!sudah) {
        gratisHariIni[h.resourceId] = (gratisHariIni[h.resourceId] ?? 0) + h.jumlahPerRound * n;
      }
    }
  }

  bool relevan(Activity a) {
    final rs = a.hasil.map((h) => s.resourceById(h.resourceId)).whereType<Resource>().toList();
    if (rs.isEmpty) return false;
    final masihHidup = rs.where((r) => !eventLewat(r, gameToday)).toList();
    if (masihHidup.isEmpty) return false; // semua hasilnya event yang sudah lewat
    final bertarget = masihHidup.where((r) => !r.hanyaDilacak).toList();
    if (bertarget.isEmpty) return true; // hanya dilacak -> tetap ditampilkan
    return bertarget.any((r) => r.stok < r.target);
  }

  void tambah(TaskSection sec, Activity a, int runs) {
    bySection[sec]!.add(TodayTask(
      key: keyActivity(a.id),
      section: sec,
      title: a.nama,
      subtitle: subtitleActivity(a, sec),
      runs: runs,
      energiPerRun: a.energiPerRound,
      done: false,
      hasilText: _hasilActivity(a, runs, s),
    ));
  }

  // 2. Aktivitas gratis
  for (final a in acts.where((a) => a.isGratis)) {
    if (done.containsKey(keyActivity(a.id)) || !relevan(a)) continue;
    tambah(TaskSection.gratis, a, a.maxRoundPerHari ?? 1);
  }

  // 3. Event, urut deadline terdekat lalu prioritas
  final eventActs = <(int, Activity, List<Resource>)>[];
  for (final a in acts) {
    if (a.isGratis || done.containsKey(keyActivity(a.id))) continue;
    final ev = a.hasil
        .map((h) => s.resourceById(h.resourceId))
        .whereType<Resource>()
        .where((r) => eventAktif(r, gameToday))
        .toList();
    if (ev.isEmpty) continue;
    final dl = ev.map((r) => sisaHariDeadline(r.deadline!, gameToday)).reduce(min);
    eventActs.add((dl, a, ev));
  }
  eventActs.sort((x, y) {
    final c = x.$1.compareTo(y.$1);
    return c != 0 ? c : x.$2.prioritas.compareTo(y.$2.prioritas);
  });

  for (final (dl, a, ev) in eventActs) {
    var butuhRuns = 0;
    var allIn = false;
    for (final r in ev) {
      final perRun = a.hasil.firstWhere((h) => h.resourceId == r.id).jumlahPerRound;
      if (perRun <= 0) continue;
      final gratisKeDepan = (gratisHariIni[r.id] ?? 0) + (gratisPerHari[r.id] ?? 0) * (dl - 1);
      final kurang = max(0, r.target - r.stok - gratisKeDepan);
      butuhRuns = max(butuhRuns, (kurang / perRun).ceil());
      allIn = allIn || r.allIn;
    }
    if (butuhRuns <= 0) continue;

    final kebutuhanEnergi = butuhRuns * a.energiPerRound;
    final kapasitas = dl * s.settings.energiPerHari;
    if (kebutuhanEnergi > kapasitas) {
      peringatan.add(tx.peringatanTakCukup(a.nama, formatAngka(kebutuhanEnergi), formatAngka(kapasitas)));
    }

    final mau = allIn ? butuhRuns : (butuhRuns / dl).ceil();
    var runs = min(mau, max(0, budget) ~/ a.energiPerRound);
    if (a.maxRoundPerHari != null) runs = min(runs, a.maxRoundPerHari!);
    if (runs <= 0) continue;
    budget -= runs * a.energiPerRound;
    tambah(TaskSection.event, a, runs);
  }

  // ⭐ Target berbintang dikejar lebih dulu (setelah event).
  bool berbintang(String kunci) => s.settings.bintang.contains(kunci);

  // 4a. Karakter
  void karakter({required bool bintang}) {
    final driven = _runsBerdasarkanMaterial(s);
    for (final kat in [StageKategori.resource, StageKategori.insight, StageKategori.farming]) {
      final stages = s.chars.stageTasks.where((st) => st.kategori == kat && !st.selesai).toList()
        ..sort((a, b) => a.prioritas.compareTo(b.prioritas));
      for (final st in stages) {
        if (done.containsKey(keyStage(st.id))) continue;
        if (berbintang(kunciBintangKarakter(st.characterNama)) != bintang) continue;
        final sisa = st.totalRuns - st.runsSelesai;
        var butuh = sisa;
        if (st.hasProgressBar && st.materialsInfo.isNotEmpty) {
          butuh = min(driven[st.id] ?? 0, sisa);
        }
        if (butuh <= 0) continue;

        var runs = butuh;
        if (st.energiPerRun > 0) {
          runs = min(butuh, max(0, budget) ~/ st.energiPerRun);
          if (runs <= 0) continue;
          budget -= runs * st.energiPerRun;
        }
        if (st.hasProgressBar) {
          for (final m in st.materialsInfo) {
            produksiKarakter[m.nama] = (produksiKarakter[m.nama] ?? 0) + m.jumlahPerRun * runs;
          }
        }
        bySection[TaskSection.karakter]!.add(TodayTask(
          key: keyStage(st.id),
          section: TaskSection.karakter,
          title: st.namaStage,
          subtitle: '${st.characterNama} · ${_kategoriLabel(st.kategori)}',
          runs: runs,
          energiPerRun: st.energiPerRun,
          done: false,
          hasilText: _hasilStage(st, runs),
          karakter: st.characterNama,
        ));
      }
    }
  }

  // 4b. Target pribadi (tanpa deadline), memakai sisa energi
  final direncanakan = <String, double>{};
  void target({required bool bintang}) {
    // Tabungan material (stok bersama karakter)
    for (final t in s.targetMaterial) {
      final key = keyTargetMaterial(t.id);
      if (done.containsKey(key) || t.energi <= 0 || t.perRun <= 0) continue;
      if (berbintang(kunciBintangTabungan(t.id)) != bintang) continue;
      final stok = s.chars.getMaterialTarget(t.material)?.stok ?? 0;
      final kurang = totalTargetMaterial(s, t.material) -
          stok -
          (produksiKarakter[t.material] ?? 0) -
          (direncanakan[t.material] ?? 0);
      if (kurang <= 0) continue;
      final butuh = (kurang / t.perRun).ceil();
      final runs = min(butuh, max(0, budget) ~/ t.energi);
      if (runs <= 0) continue;
      budget -= runs * t.energi;
      direncanakan[t.material] = (direncanakan[t.material] ?? 0) + t.perRun * runs;
      bySection[TaskSection.target]!.add(TodayTask(
        key: key,
        section: TaskSection.target,
        title: t.stage,
        subtitle: tx.subTabungan(t.material),
        runs: runs,
        energiPerRun: t.energi,
        done: false,
        hasilText: _hasilTabungan(t, runs),
        material: t.material,
      ));
    }

    for (final a in acts) {
      if (a.isGratis || done.containsKey(keyActivity(a.id))) continue;
      final rs = a.hasil.map((h) => s.resourceById(h.resourceId)).whereType<Resource>().toList();
      if (rs.any((r) => eventAktif(r, gameToday))) continue; // sudah ditangani bagian event
      if (rs.any((r) => berbintang(kunciBintangResource(r.id))) != bintang) continue;
      var butuh = 0;
      for (final r in rs) {
        if (r.isEvent || r.hanyaDilacak) continue;
        final perRun = a.hasil.firstWhere((h) => h.resourceId == r.id).jumlahPerRound;
        if (perRun <= 0) continue;
        final kurang = max(0, r.target - r.stok - (gratisHariIni[r.id] ?? 0));
        butuh = max(butuh, (kurang / perRun).ceil());
      }
      var runs = min(butuh, max(0, budget) ~/ a.energiPerRound);
      if (a.maxRoundPerHari != null) runs = min(runs, a.maxRoundPerHari!);
      if (runs <= 0) continue;
      budget -= runs * a.energiPerRound;
      tambah(TaskSection.target, a, runs);
    }
  }

  for (final bintang in [true, false]) {
    if (s.settings.karakterDulu) {
      karakter(bintang: bintang);
      target(bintang: bintang);
    } else {
      target(bintang: bintang);
      karakter(bintang: bintang);
    }
  }

  // 5. Wilderness
  final dust = s.chars.dailyDust;
  final sharp = s.chars.dailySharpodonty;
  if (dust > 0 || sharp > 0) {
    final parts = <String>[
      if (dust > 0) '+${formatAngka(dust)} Dust',
      if (sharp > 0) '+${formatAngka(sharp)} Sharpodonty',
    ];
    final t = TodayTask(
      key: keyWilderness,
      section: TaskSection.wilderness,
      title: tx.ambilWilderness,
      subtitle: tx.subWilderness,
      runs: 1,
      energiPerRun: 0,
      done: s.hariIni.wildernessDone,
      hasilText: parts.join(' · '),
    );
    (t.done ? doneBySection : bySection)[TaskSection.wilderness]!.add(t);
  }

  final tasks = <TodayTask>[
    for (final sec in TaskSection.values) ...[...bySection[sec]!, ...doneBySection[sec]!],
  ];

  return TodayPlan(tasks: tasks, energiTotal: total, energiSisa: budget, peringatan: peringatan);
}

/// Logika material-driven dari versi lama (character_daily_plan.dart):
/// tiap material hanya dibebankan ke stage paling efisien (output per energi).
Map<String, int> _runsBerdasarkanMaterial(PlannerState s) {
  final hasil = <String, int>{};
  final cs = s.chars;
  final namaMaterial = <String>{
    for (final st in cs.stageTasks)
      if (!st.selesai && st.hasProgressBar)
        for (final m in st.materialsInfo) m.nama,
  };

  for (final nama in namaMaterial) {
    final target = cs.getMaterialTarget(nama);
    if (target == null) continue;
    final defisit = (target.target - target.stok).toDouble();
    if (defisit <= 0) continue;

    final kandidat = <StageTask>[
      for (final st in cs.stageTasks)
        if (!st.selesai && st.hasProgressBar)
          for (final m in st.materialsInfo)
            if (m.nama == nama && m.jumlahPerRun > 0) st,
    ];
    if (kandidat.isEmpty) continue;

    double efisiensi(StageTask st) {
      if (st.energiPerRun <= 0) return double.infinity;
      return st.materialsInfo.firstWhere((m) => m.nama == nama).jumlahPerRun / st.energiPerRun;
    }

    kandidat.sort((a, b) => efisiensi(b).compareTo(efisiensi(a)));
    final st = kandidat.first;
    final sisa = st.totalRuns - st.runsSelesai;
    if (sisa <= 0) continue;
    final perRun = st.materialsInfo.firstWhere((m) => m.nama == nama).jumlahPerRun;
    final runs = min((defisit / perRun).ceil(), sisa);
    if (runs > (hasil[st.id] ?? 0)) hasil[st.id] = runs;
  }
  return hasil;
}

// ── ringkasan untuk tab Progress ─────────────────────────────────────────────

/// Sisa energi (perkiraan) yang dibutuhkan satu karakter sampai selesai.
int sisaEnergiKarakter(PlannerState s, String characterNama) {
  var total = 0;
  for (final st in s.chars.stageTasks) {
    if (st.characterNama != characterNama || st.selesai) continue;
    total += (st.totalRuns - st.runsSelesai) * st.energiPerRun;
  }
  return total;
}

/// Perkiraan energi per hari yang dipakai event (rata-rata, dari rencana hari ini).
int energiEventPerHari(TodayPlan p) => p.tasks
    .where((t) => t.section == TaskSection.event)
    .fold(0, (sum, t) => sum + t.energi);
