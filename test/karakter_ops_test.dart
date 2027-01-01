// Jalankan: flutter test
//
// Tambah / update rencana / hapus karakter.

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/logic/karakter_ops.dart';
import 'package:re1999_sdk/logic/today_planner.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';

Map<String, dynamic> jsonAleph({int runsInsight = 20, int butuhPage = 40, int dust = 0}) => {
      'character': 'Aleph',
      'total_activity': 3000,
      'total_days': 12.5,
      'total_material_needed': {'Page of Mineral Wealth': butuhPage, 'Dust': 5000},
      'wilderness': {'daily_dust': dust, 'daily_sharpodonty': 0},
      'resource_stages': [],
      'insight_stages': [
        {'stage': 'Mountain Echoes II', 'runs': runsInsight, 'activity': runsInsight * 18, 'materials': [
          {'Material': 'Page of Mineral Wealth', 'Quantity': runsInsight * 2}
        ]},
      ],
      'farming_stages': [
        {'stage': '4-4', 'runs': 150, 'activity': 2400, 'materials': [
          {'Material': 'Golden Herb Incense', 'Quantity': 42}
        ]},
      ],
    };

Map<String, dynamic> jsonBeryl() => {
      'character': 'Beryl',
      'total_activity': 500,
      'total_days': 2,
      'total_material_needed': {'Page of Mineral Wealth': 10},
      'wilderness': {'daily_dust': 0, 'daily_sharpodonty': 0},
      'resource_stages': [],
      'insight_stages': [
        {'stage': 'Mountain Echoes II', 'runs': 5, 'activity': 90, 'materials': [
          {'Material': 'Page of Mineral Wealth', 'Quantity': 10}
        ]},
      ],
      'farming_stages': [],
    };

void main() {
  test('json valid / tidak valid', () {
    expect(jsonKarakterValid(jsonAleph()), isTrue);
    expect(jsonKarakterValid({'resources': []}), isFalse); // config export, bukan karakter
    expect(jsonKarakterValid({'character': 'X'}), isFalse);
  });

  test('tambah karakter baru', () {
    final s = PlannerState.kosong('2026-12-20');
    final h = tambahAtauGantiKarakter(s, jsonAleph());
    expect(h.nama, 'Aleph');
    expect(h.diperbarui, isFalse);
    expect(s.chars.characters.length, 1);
    expect(s.chars.stageTasks.length, 2);
    expect(s.chars.getMaterialTarget('Page of Mineral Wealth')!.target, 40);
  });

  test('tanpa batas 4 karakter', () {
    final s = PlannerState.kosong('2026-12-20');
    for (final n in ['A', 'B', 'C', 'D', 'E', 'F']) {
      tambahAtauGantiKarakter(s, {...jsonBeryl(), 'character': n});
    }
    expect(s.chars.characters.length, 6);
  });

  test('update rencana: stok material tetap, target & stage diganti', () {
    final s = PlannerState.kosong('2026-12-20');
    tambahAtauGantiKarakter(s, jsonAleph());
    s.chars.getMaterialTarget('Page of Mineral Wealth')!.stok = 25;
    s.chars.stageTasks.first.runsSelesai = 7;

    final h = tambahAtauGantiKarakter(s, jsonAleph(runsInsight: 10, butuhPage: 30));
    expect(h.diperbarui, isTrue);
    expect(s.chars.characters.length, 1, reason: 'tidak boleh dobel');
    final page = s.chars.getMaterialTarget('Page of Mineral Wealth')!;
    expect(page.stok, 25, reason: 'stok yang sudah terkumpul tidak boleh hilang');
    expect(page.target, 30, reason: 'target ikut rencana baru');
    expect(s.chars.stageTasks.where((st) => st.namaStage == 'Mountain Echoes II').single.totalRuns, 10);
  });

  test('update nama beda huruf besar/kecil tetap dianggap karakter yang sama', () {
    final s = PlannerState.kosong('2026-12-20');
    tambahAtauGantiKarakter(s, jsonAleph());
    final h = tambahAtauGantiKarakter(s, {...jsonAleph(), 'character': ' aleph '});
    expect(h.diperbarui, isTrue);
    expect(s.chars.characters.length, 1);
  });

  test('update rencana: centang hari ini tetap terhitung (energi & riwayat)', () {
    final s = PlannerState.kosong('2026-12-20');
    s.settings.energiPerHari = 240;
    tambahAtauGantiKarakter(s, jsonAleph());
    final hari = DateTime(2026, 12, 20);
    final p1 = hitungRencanaHariIni(s, hari);
    final t = p1.belum.firstWhere((t) => t.section == TaskSection.karakter);
    s.hariIni.done[t.key] = t.runs;

    final terpakaiSebelum = hitungRencanaHariIni(s, hari).energiTotal - hitungRencanaHariIni(s, hari).energiSisa;
    tambahAtauGantiKarakter(s, jsonAleph());
    expect(s.hariIni.energiTerpakaiLain, t.runs * t.energiPerRun);
    expect(s.hariIni.selesaiLain, isNotEmpty);
    expect(s.hariIni.done.containsKey(t.key), isFalse, reason: 'stage lama sudah tidak ada');

    final p2 = hitungRencanaHariIni(s, hari);
    expect(p2.energiSisa, lessThanOrEqualTo(240 - t.runs * t.energiPerRun),
        reason: 'energi yang sudah dipakai tetap dikurangi');
    expect(terpakaiSebelum, greaterThan(0));
  });

  test('hapus karakter: material bersama tetap ada untuk karakter lain', () {
    final s = PlannerState.kosong('2026-12-20');
    tambahAtauGantiKarakter(s, jsonAleph());
    tambahAtauGantiKarakter(s, jsonBeryl());
    expect(s.chars.getMaterialTarget('Page of Mineral Wealth')!.target, 50);

    hapusKarakterDariState(s, idKarakterBernama(s, 'Aleph')!);
    expect(s.chars.characters.single.characterNama, 'Beryl');
    expect(s.chars.getMaterialTarget('Page of Mineral Wealth')!.target, 10);
    expect(s.chars.stageTasks.every((st) => st.characterNama == 'Beryl'), isTrue);
  });

  test('wilderness dihitung ulang saat karakter dihapus', () {
    final s = PlannerState.kosong('2026-12-20');
    tambahAtauGantiKarakter(s, jsonAleph(dust: 19440));
    expect(s.chars.dailyDust, 19440);
    hapusKarakterDariState(s, idKarakterBernama(s, 'Aleph')!);
    expect(s.chars.dailyDust, 0);
  });

  test('DayProgress baru tersimpan & terbaca ulang', () {
    final d = DayProgress(gameDate: '2026-12-20', energiTerpakaiLain: 36, selesaiLain: ['Aleph · ME II ×2']);
    final ulang = DayProgress.fromJson(d.toJson());
    expect(ulang.energiTerpakaiLain, 36);
    expect(ulang.selesaiLain, ['Aleph · ME II ×2']);
    expect(ulang.adaProgress, isTrue);
  });
}
