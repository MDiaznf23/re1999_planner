// Jalankan: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/logic/karakter_ops.dart';
import 'package:re1999_sdk/logic/katalog.dart';
import 'package:re1999_sdk/logic/target_material_ops.dart';
import 'package:re1999_sdk/logic/today_planner.dart';
import 'package:re1999_sdk/models/activity_model.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';
import 'package:re1999_sdk/models/resource_model.dart';

// Potongan asli dari stages.json (format Kornblume)
const stagesJson = '''
{
  "Starfall Locale II": {"id": 120, "name": "Starfall Locale II", "category": "Insight", "cost": 18, "count": 1, "drops": {"Page of Starlit Ascent": 2}},
  "Starfall Locale VI": {"id": 122, "name": "Starfall Locale VI", "category": "Insight", "cost": 30, "count": 1, "drops": {"Tome of Starlit Ascent": 2}},
  "Mountain Echoes IV": {"id": 101, "name": "Mountain Echoes IV", "category": "Insight", "cost": 24, "count": 1, "drops": {"Scroll of Mineral Wealth": 2}},
  "Mountain Echoes VI": {"id": 102, "name": "Mountain Echoes VI", "category": "Insight", "cost": 30, "count": 1, "drops": {"Tome of Mineral Wealth": 2}},
  "Brutes Wilds VI": {"id": 110, "name": "Brutes Wilds VI", "category": "Insight", "cost": 30, "count": 1, "drops": {"Tome of Beastly Thirst": 2}},
  "The Poussiere VI": {"id": 1, "name": "The Poussiere VI", "category": "Resource", "cost": 25, "count": 1, "drops": {"Dust": 12500, "Sharpodonty": 250}},
  "1-14": {"id": 2, "name": "1-14", "category": "Story", "cost": 12, "count": 1911, "drops": {"Sharp Needle": 1439}},
  "2-6H": {"id": 3, "name": "2-6H", "category": "Hard", "cost": 16, "count": 16832, "drops": {"Sharp Needle": 382}}
}
''';

final hari = DateTime(2026, 12, 20);
final katalog = Katalog.dariJson(stagesJson);

Map<String, dynamic> alephButuhTome(int jumlah) => {
      'character': 'Aleph',
      'total_material_needed': {'Tome of Starlit Ascent': jumlah},
      'wilderness': {'daily_dust': 0, 'daily_sharpodonty': 0},
      'resource_stages': [],
      'insight_stages': [
        {'stage': 'Starfall Locale VI', 'runs': jumlah ~/ 2, 'activity': (jumlah ~/ 2) * 30, 'materials': [
          {'Material': 'Tome of Starlit Ascent', 'Quantity': jumlah}
        ]},
      ],
      'farming_stages': [],
    };

void main() {
  test('katalog: drop per run & stage paling efisien', () {
    expect(katalog.stage.length, 8);
    expect(katalog.kandidat('Tome of Starlit Ascent').first.nama, 'Starfall Locale VI');
    final needle = katalog.kandidat('Sharp Needle');
    expect(needle.first.nama, '1-14', reason: '1439/1911 per 12 energi lebih efisien dari 2-6H');
    expect(needle.first.dropPerRun['Sharp Needle'], closeTo(0.753, 0.001));
    expect(katalog.semuaMaterial, contains('Dust'));
  });

  test('katalog: cocokkan nama aktivitas buatan sendiri', () {
    expect(katalog.cocokkan('Starfall Locale - 6')?.nama, 'Starfall Locale VI');
    expect(katalog.cocokkan('Mineral Echoes - 6')?.nama, 'Mountain Echoes VI');
    expect(katalog.cocokkan('Mineral Echoes - 4')?.nama, 'Mountain Echoes IV');
    expect(katalog.cocokkan('Brutes Wilds - 6')?.nama, 'Brutes Wilds VI');
    expect(katalog.cocokkan('Poussiere 6')?.nama, 'The Poussiere VI');
    expect(katalog.cocokkan('Pneuma Analysis'), isNull);
    expect(katalog.cocokkan('Event Shop'), isNull);
  });

  test('satu stok: karakter butuh 10 + tabungan 20, stok 6 -> kejar 24', () {
    final s = PlannerState.kosong('2026-12-20')..settings.energiPerHari = 900;
    tambahAtauGantiKarakter(s, alephButuhTome(10));
    tambahTargetMaterial(s,
        material: 'Tome of Starlit Ascent', jumlah: 20, stage: katalog.stageBernama('Starfall Locale VI')!, stokSekarang: 6);
    expect(totalTargetMaterial(s, 'Tome of Starlit Ascent'), 30);

    final p = hitungRencanaHariIni(s, hari);
    final karakter = p.tasks.firstWhere((t) => t.section == TaskSection.karakter);
    final tabungan = p.tasks.firstWhere((t) => t.key.startsWith('tm:'));
    expect(karakter.runs, 2, reason: 'karakter: kurang 10-6=4 -> 2 run');
    expect(tabungan.runs, 10, reason: 'tabungan: 30-6-4(produksi karakter)=20 -> 10 run');
    expect(karakter.runs * 2 + tabungan.runs * 2, 24);
    expect(tabungan.section, TaskSection.target);
  });

  test('tabungan dibatasi energi & centang mengurangi energi', () {
    final s = PlannerState.kosong('2026-12-20')..settings.energiPerHari = 240;
    tambahTargetMaterial(s, material: 'Tome of Starlit Ascent', jumlah: 100, stage: katalog.stageBernama('Starfall Locale VI')!);
    final t = hitungRencanaHariIni(s, hari).tasks.firstWhere((t) => t.key.startsWith('tm:'));
    expect(t.runs, 8, reason: '240 / 30');
    s.hariIni.done[t.key] = 3;
    final p2 = hitungRencanaHariIni(s, hari);
    expect(p2.energiSisa, 240 - 90);
    expect(p2.tasks.where((x) => x.key == t.key).single.done, isTrue);
  });

  test('hapus karakter tidak menghapus stok material yang ditabung', () {
    final s = PlannerState.kosong('2026-12-20');
    tambahAtauGantiKarakter(s, alephButuhTome(10));
    tambahTargetMaterial(s,
        material: 'Tome of Starlit Ascent', jumlah: 20, stage: katalog.stageBernama('Starfall Locale VI')!, stokSekarang: 6);
    hapusKarakterDariState(s, idKarakterBernama(s, 'Aleph')!);
    final m = s.chars.getMaterialTarget('Tome of Starlit Ascent');
    expect(m, isNotNull);
    expect(m!.stok, 6);
    expect(totalTargetMaterial(s, 'Tome of Starlit Ascent'), 20);
  });

  test('konversi aktivitas lama -> tabungan, stok lama ikut', () {
    final s = PlannerState.kosong('2026-12-20');
    s.resources.add(Resource(id: 'r', nama: 'Book of Starlit 3', target: 20, stok: 5));
    s.activities.add(Activity(id: 'a', nama: 'Starfall Locale - 6', energiPerRound: 30, prioritas: 1,
        hasil: [ActivityResult(resourceId: 'r', jumlahPerRound: 2)]));
    final u = usulanKonversi(s, katalog).single;
    expect(u.stage!.nama, 'Starfall Locale VI');
    expect(u.material, 'Tome of Starlit Ascent');
    expect(u.dipakaiKarakter, isFalse);

    konversiKeTargetMaterial(s, u, jumlah: 20);
    expect(s.activities, isEmpty);
    expect(s.resources, isEmpty);
    expect(s.targetMaterial.single.jumlah, 20);
    expect(s.chars.getMaterialTarget('Tome of Starlit Ascent')!.stok, 5);
    expect(usulanKonversi(s, katalog), isEmpty);
  });

  test('konversi memberi tanda kalau material juga dikejar karakter', () {
    final s = PlannerState.kosong('2026-12-20');
    tambahAtauGantiKarakter(s, alephButuhTome(10));
    s.activities.add(Activity(id: 'a', nama: 'Starfall Locale - 6', energiPerRound: 30, prioritas: 1, hasil: []));
    expect(usulanKonversi(s, katalog).single.dipakaiKarakter, isTrue);
  });

  test('Pneuma: ganti nama resmi & template', () {
    final s = PlannerState.kosong('2026-12-20');
    s.resources.addAll([
      Resource(id: 'e', nama: 'Thoughts of Entirety', target: 300, stok: 40),
      Resource(id: 'l', nama: 'Thoughts of Elements', target: 0, stok: 9),
    ]);
    s.activities.add(Activity(id: 'p', nama: 'Pneuma Analysis', energiPerRound: 25, prioritas: 1,
        hasil: [ActivityResult(resourceId: 'e', jumlahPerRound: 2)]));
    expect(usulanKonversi(s, katalog).single.pneuma, isTrue);
    konversiPneuma(s);
    expect(s.resourceById('e')!.nama, namaThoughtsEntirety);
    expect(s.resourceById('l')!.nama, namaThoughtElement);
    expect(s.resourceById('e')!.stok, 40);
    expect(usulanKonversi(s, katalog), isEmpty);

    pasangTemplatePneuma(s, targetEntirety: 500);
    expect(s.resources.length, 2, reason: 'resource lama dipakai ulang');
    expect(s.resourceById('e')!.target, 500);
    expect(s.activities.map((a) => a.nama), containsAll(['Pneuma Analysis In-Depth', 'Pneuma Analysis VII']));
    final gratis = s.activities.firstWhere((a) => a.nama == 'Pneuma Analysis In-Depth');
    expect(gratis.energiPerRound, 0);
    expect(gratis.maxRoundPerHari, 2);
  });

  test('Pneuma: target Thought Element bisa diatur, dan tidak hilang saat dipasang ulang', () {
    final s = PlannerState.kosong('2026-12-21');
    pasangTemplatePneuma(s, targetEntirety: 300, targetElement: 180);
    Resource cari(String nama) => s.resources.firstWhere((r) => r.nama == nama);
    expect(cari(namaThoughtsEntirety).target, 300);
    expect(cari(namaThoughtElement).target, 180);
    expect(cari(namaThoughtElement).hanyaDilacak, isFalse, reason: 'muncul di daftar Pribadi');

    // pasang ulang tanpa menyebut Element: target Element tetap
    pasangTemplatePneuma(s, targetEntirety: 400);
    expect(cari(namaThoughtsEntirety).target, 400);
    expect(cari(namaThoughtElement).target, 180);
    expect(s.activities.where((a) => a.nama == 'Pneuma Analysis In-Depth').length, 1, reason: 'tidak dobel');

    // In-Depth (gratis) dijadwalkan untuk Element; VII tidak menghasilkan Element
    final vii = s.activities.firstWhere((a) => a.nama == 'Pneuma Analysis VII');
    expect(vii.hasil.any((h) => h.resourceId == cari(namaThoughtElement).id), isFalse);
  });

  test('state dengan tabungan tersimpan & terbaca ulang', () {
    final s = PlannerState.kosong('2026-12-20');
    tambahTargetMaterial(s, material: 'Sharp Needle', jumlah: 50, stage: katalog.kandidat('Sharp Needle').first);
    final u = PlannerState.fromJson(s.toJson());
    expect(u.targetMaterial.single.material, 'Sharp Needle');
    expect(u.targetMaterial.single.perRun, closeTo(0.753, 0.001));
  });
}
