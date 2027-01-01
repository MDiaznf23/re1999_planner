// Jalankan: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/logic/hitung_ulang.dart';
import 'package:re1999_sdk/logic/karakter_ops.dart';
import 'package:re1999_sdk/logic/today_planner.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';

/// Hasil web planner tiruan (format sama dengan runPlanner()).
Map<String, dynamic> hasilPlanner(String nama, int id, {int farmRuns = 150, bool denganGoal = true}) => {
      'character': nama,
      'total_activity': 3000,
      'total_days': 12.5,
      if (denganGoal)
        'goal': {
          'Id': id,
          'currentLevel': 0,
          'goalLevel': 60,
          'currentInsight': 0,
          'goalInsight': 3,
          'currentResonance': 0,
          'goalResonance': 0,
        },
      if (denganGoal) 'frequency_selected': [],
      'total_material_needed': {'Page of Mineral Wealth': 40, 'Bifurcated Skeleton': 12},
      'crafting': {'Bifurcated Skeleton': 12},
      'wilderness': {'daily_dust': 0, 'daily_sharpodonty': 0},
      'resource_stages': [],
      'insight_stages': [
        {'stage': 'Mountain Echoes II', 'runs': 20, 'activity': 360, 'materials': [
          {'Material': 'Page of Mineral Wealth', 'Quantity': 40}
        ]},
      ],
      'farming_stages': [
        {'stage': '4-4', 'runs': farmRuns, 'activity': farmRuns * 16, 'materials': [
          {'Material': 'Golden Herb Incense', 'Quantity': 42}
        ]},
      ],
    };

PlannerState dengan(List<Map<String, dynamic>> karakter) {
  final s = PlannerState.kosong('2026-12-21');
  for (final k in karakter) {
    tambahAtauGantiKarakter(s, k);
  }
  return s;
}

void main() {
  test('karakter menyimpan target, kebutuhan, dan daftar item (termasuk crafting)', () {
    final s = dengan([hasilPlanner('Aleph', 10100)]);
    final c = s.chars.characters.single;
    expect(c.bisaDihitungUlang, isTrue);
    expect((c.masukan!['goal'] as Map)['Id'], 10100);
    expect(c.kebutuhan['Bifurcated Skeleton'], 12);
    expect(c.daftarItem, containsAll(['Page of Mineral Wealth', 'Bifurcated Skeleton']));

    // tersimpan & terbaca ulang
    final u = PlannerState.fromJson(s.toJson());
    expect(u.chars.characters.single.bisaDihitungUlang, isTrue);
    expect(u.chars.characters.single.kebutuhan['Page of Mineral Wealth'], 40);
  });

  test('Stok item: berisi kebutuhan & bahan crafting, dikelompokkan', () {
    final s = dengan([hasilPlanner('Aleph', 10100)]);
    final items = kumpulkanItemStok(s);
    final nama = items.map((i) => i.nama).toList();
    expect(nama, containsAll(['Page of Mineral Wealth', 'Bifurcated Skeleton']));
    expect(items.firstWhere((i) => i.nama == 'Page of Mineral Wealth').kelompok, KelompokItem.stage);
    expect(items.firstWhere((i) => i.nama == 'Bifurcated Skeleton').kelompok, KelompokItem.farming);
    // dua karakter: kebutuhan dijumlahkan
    final s2 = dengan([hasilPlanner('Aleph', 10100), hasilPlanner('Lilya', 3003)]);
    expect(kumpulkanItemStok(s2).firstWhere((i) => i.nama == 'Bifurcated Skeleton').butuh, 24);
  });

  test('Permintaan hitung: ⭐ dulu, stok > 0 saja, karakter lama dilaporkan', () {
    final s = dengan([
      hasilPlanner('Aleph', 10100),
      hasilPlanner('Lilya', 3003),
      hasilPlanner('Lama', 1, denganGoal: false),
    ]);
    s.settings.bintang.add(kunciBintangKarakter('Lilya'));
    s.chars.getMaterialTarget('Page of Mineral Wealth')!.stok = 10;

    final m = buatPermintaanHitung(s);
    expect(m.karakter.map((k) => (k as Map)['nama']).toList(), ['Lilya', 'Aleph']);
    expect(m.tanpaMasukan, ['Lama']);
    expect(m.data['warehouse'], {'Page of Mineral Wealth': 10});
  });

  test('Terapkan hasil: rencana berganti, stok & urutan karakter tetap', () {
    final s = dengan([hasilPlanner('Aleph', 10100), hasilPlanner('Lilya', 3003)]);
    s.chars.getMaterialTarget('Page of Mineral Wealth')!.stok = 25;
    // stok item crafting yang diisi di layar Stok item
    final n0 = buatPermintaanHitung(s).karakter.length;
    expect(n0, 2);

    final n = terapkanHasilHitung(s, [hasilPlanner('Aleph', 10100, farmRuns: 30)]);
    expect(n, 1);
    expect(s.chars.characters.map((c) => c.characterNama).toList(), ['Aleph', 'Lilya'], reason: 'urutan tetap');
    expect(s.chars.getMaterialTarget('Page of Mineral Wealth')!.stok, 25, reason: 'stok tidak hilang');
    final farmAleph = s.chars.stageTasks.firstWhere((st) => st.characterNama == 'Aleph' && st.namaStage == '4-4');
    expect(farmAleph.totalRuns, 30, reason: 'rencana memakai hasil hitung baru');
    expect(s.chars.stageTasks.any((st) => st.characterNama == 'Lilya'), isTrue, reason: 'karakter lain tidak tersentuh');
  });

  test('Terapkan hasil: data rusak dilewati', () {
    final s = dengan([hasilPlanner('Aleph', 10100)]);
    expect(terapkanHasilHitung(s, [{'foo': 1}]), 0);
    expect(s.chars.characters.length, 1);
  });
}
