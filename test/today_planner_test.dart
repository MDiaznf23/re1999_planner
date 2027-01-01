// Jalankan: flutter test
//
// Skenario sama dengan simulasi prototipe: event harus tercapai tepat waktu,
// pemasukan gratis dihitung, bolos/sebagian run tetap aman, dst.

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/logic/character_plan_parser.dart';
import 'package:re1999_sdk/logic/today_planner.dart';
import 'package:re1999_sdk/models/activity_model.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';
import 'package:re1999_sdk/models/resource_model.dart';

final mulai = DateTime(2026, 12, 17);

PlannerState buat({int energi = 230, bool denganKarakter = false, bool karakterDulu = true}) {
  final s = PlannerState.kosong('2026-12-17');
  s.settings.energiPerHari = energi;
  s.settings.karakterDulu = karakterDulu;
  s.resources.addAll([
    Resource(id: 'coin', nama: 'Coin Event Shop', target: 30000, stok: 0, deadline: '2027-01-05'),
    Resource(id: 'ent', nama: 'Thoughts of Entirety', target: 300, stok: 0),
    Resource(id: 'ele', nama: 'Thoughts of Elements', target: 0, stok: 0),
  ]);
  s.activities.addAll([
    Activity(id: 'ev', nama: 'Event Shop', energiPerRound: 20, prioritas: 1,
        hasil: [ActivityResult(resourceId: 'coin', jumlahPerRound: 300)]),
    Activity(id: 'p7', nama: 'Pneuma VII', energiPerRound: 25, prioritas: 2,
        hasil: [ActivityResult(resourceId: 'ent', jumlahPerRound: 2)]),
    Activity(id: 'pf', nama: 'Pneuma In-Depth', energiPerRound: 0, prioritas: 3, maxRoundPerHari: 2,
        hasil: [
          ActivityResult(resourceId: 'ent', jumlahPerRound: 5),
          ActivityResult(resourceId: 'ele', jumlahPerRound: 9),
        ]),
  ]);
  if (denganKarakter) {
    final data = parseCharacterJson({
      'character': 'Aleph',
      'total_activity': 3000,
      'total_days': 12.5,
      'total_material_needed': {'Page of Mineral Wealth': 40},
      'wilderness': {'daily_dust': 0, 'daily_sharpodonty': 0},
      'resource_stages': [],
      'insight_stages': [
        {'stage': 'Mountain Echoes II', 'runs': 20, 'activity': 360, 'materials': [
          {'Material': 'Page of Mineral Wealth', 'Quantity': 40}
        ]},
      ],
      'farming_stages': [
        {'stage': '4-4', 'runs': 150, 'activity': 2400, 'materials': [
          {'Material': 'Golden Herb Incense', 'Quantity': 42}
        ]},
      ],
    }, 1);
    mergeCharacterToState(s.chars, data);
  }
  return s;
}

/// Simulasi pemain mengerjakan semua task (efek ke stok disederhanakan).
void kerjakan(PlannerState s, TodayPlan p, {Map<String, int> runsOverride = const {}}) {
  for (final t in p.belum) {
    final runs = runsOverride[t.key] ?? t.runs;
    s.hariIni.done[t.key] = runs;
    if (t.key.startsWith('act:')) {
      final a = s.activityById(t.key.substring(4))!;
      for (final h in a.hasil) {
        s.resourceById(h.resourceId)!.stok += h.jumlahPerRound * runs;
      }
    } else if (t.key.startsWith('stage:')) {
      final st = s.chars.stageTasks.firstWhere((x) => 'stage:${x.id}' == t.key);
      st.runsSelesai += runs;
      if (st.hasProgressBar) {
        for (final m in st.materialsInfo) {
          s.chars.getMaterialTarget(m.nama)!.stok += (m.jumlahPerRun * runs).round();
        }
      }
    }
  }
}

void hariBaru(PlannerState s, DateTime d) {
  s.hariIni = DayProgress(gameDate: '${d.year}-${d.month}-${d.day}');
}

void main() {
  test('event tercapai tepat di hari terakhir & energi tidak lebih dari batas', () {
    final s = buat();
    for (var i = 0; i < 20; i++) {
      final hari = mulai.add(Duration(days: i));
      hariBaru(s, hari);
      final p = hitungRencanaHariIni(s, hari);
      expect(p.energiSisa, greaterThanOrEqualTo(0));
      kerjakan(s, p);
    }
    expect(s.resourceById('coin')!.stok, greaterThanOrEqualTo(30000));
  });

  test('pemasukan gratis dihitung: Pneuma VII tidak boros', () {
    final s = buat();
    final p = hitungRencanaHariIni(s, mulai);
    final gratis = p.tasks.firstWhere((t) => t.key == 'act:pf');
    expect(gratis.runs, 2);
    expect(gratis.section, TaskSection.gratis);
    // tanpa karakter, target pribadi dapat sisa energi setelah event
    final event = p.tasks.firstWhere((t) => t.key == 'act:ev');
    expect(event.runs, 5); // 100 run dibagi 20 hari
  });

  test('bolos 4 hari: event tetap tercapai', () {
    final s = buat();
    for (var i = 0; i < 20; i++) {
      final hari = mulai.add(Duration(days: i));
      hariBaru(s, hari);
      if (i >= 3 && i <= 6) continue;
      kerjakan(s, hitungRencanaHariIni(s, hari));
    }
    expect(s.resourceById('coin')!.stok, greaterThanOrEqualTo(30000));
  });

  test('sebagian run: sisa energi mengalir ke task lain, task itu tidak muncul lagi', () {
    final s = buat(denganKarakter: true);
    final p1 = hitungRencanaHariIni(s, mulai);
    final ev = p1.tasks.firstWhere((t) => t.key == 'act:ev');
    // cuma sempat 2 run event
    s.hariIni.done[ev.key] = 2;
    s.resourceById('coin')!.stok += 600;
    final p2 = hitungRencanaHariIni(s, mulai);
    expect(p2.tasks.where((t) => t.key == 'act:ev' && !t.done), isEmpty);
    final energiKarakter1 = p1.belum.where((t) => t.section == TaskSection.karakter).fold<int>(0, (a, t) => a + t.energi);
    final energiKarakter2 = p2.belum.where((t) => t.section == TaskSection.karakter).fold<int>(0, (a, t) => a + t.energi);
    expect(energiKarakter2, greaterThan(energiKarakter1));
  });

  test('energi ekstra langsung dipakai', () {
    final s = buat(denganKarakter: true);
    final sebelum = hitungRencanaHariIni(s, mulai).energiTerpakai;
    s.hariIni.energiEkstra = 60;
    final sesudah = hitungRencanaHariIni(s, mulai);
    expect(sesudah.energiTotal, 290);
    expect(sesudah.energiTerpakai, greaterThan(sebelum));
  });

  test('karakter didahulukan dari target pribadi (default)', () {
    final s = buat(denganKarakter: true);
    final p = hitungRencanaHariIni(s, mulai);
    final karakter = p.tasks.where((t) => t.section == TaskSection.karakter).fold<int>(0, (a, t) => a + t.energi);
    expect(karakter, greaterThan(0));
  });

  test('target dulu kalau karakterDulu = false', () {
    final s = buat(denganKarakter: true, karakterDulu: false);
    final p = hitungRencanaHariIni(s, mulai);
    expect(p.tasks.any((t) => t.key == 'act:p7'), isTrue);
  });

  test('peringatan muncul kalau energi tidak cukup untuk event', () {
    final s = buat(energi: 80);
    final p = hitungRencanaHariIni(s, mulai);
    expect(p.peringatan, isNotEmpty);
  });

  test('event yang sudah lewat tidak muncul', () {
    final s = buat();
    final p = hitungRencanaHariIni(s, DateTime(2027, 1, 6));
    expect(p.tasks.any((t) => t.key == 'act:ev'), isFalse);
  });

  test('semuaSelesai true setelah semua dicentang', () {
    final s = buat(denganKarakter: true);
    final p = hitungRencanaHariIni(s, mulai);
    kerjakan(s, p);
    final p2 = hitungRencanaHariIni(s, mulai);
    expect(p2.belum, isEmpty);
    expect(p2.semuaSelesai, isTrue);
  });

  test('formatAngka', () {
    expect(formatAngka(1234567), '1.234.567');
    expect(formatAngka(12), '12');
    expect(formatAngka(-1500), '-1.500');
  });

  test('⭐ target pribadi berbintang dikejar sebelum karakter', () {
    int runsPneuma(TodayPlan p) =>
        p.tasks.where((t) => t.key == keyActivity('p7')).fold(0, (a, t) => a + t.runs);

    final biasa = buat(denganKarakter: true, karakterDulu: true);
    final p1 = hitungRencanaHariIni(biasa, mulai);
    // energi habis untuk event + karakter, Pneuma VII tidak kebagian
    expect(runsPneuma(p1), 0);

    final bintang = buat(denganKarakter: true, karakterDulu: true);
    bintang.settings.bintang.add(kunciBintangResource('ent'));
    final p2 = hitungRencanaHariIni(bintang, mulai);
    expect(runsPneuma(p2), greaterThan(0));
    // event tetap paling dulu: energinya sama dengan tanpa bintang
    expect(energiEventPerHari(p2), energiEventPerHari(p1));
  });

  test('⭐ karakter berbintang tetap ikut walau target pribadi didahulukan', () {
    final s = buat(denganKarakter: true, karakterDulu: false);
    s.settings.bintang.add(kunciBintangKarakter('Aleph'));
    final p = hitungRencanaHariIni(s, mulai);
    expect(p.tasks.any((t) => t.section == TaskSection.karakter && t.runs > 0), isTrue);
  });

  test('tanggal tampil hari-bulan-tahun', () {
    expect(tanggalTampil('2026-12-21'), '21-12-2026');
    expect(tanggalTampil('2027-01-05'), '05-01-2027');
    expect(tanggalTampil('-'), '-');
  });
}
