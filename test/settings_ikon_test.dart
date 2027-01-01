// Jalankan: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/logic/karakter_ops.dart';
import 'package:re1999_sdk/logic/today_planner.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';

void main() {
  test('pengaturan baru tersimpan & terbaca ulang', () {
    final s = PlannerSettings(resetOtomatis: true, infoDilihat: 3, resetHour: 18);
    final u = PlannerSettings.fromJson(s.toJson());
    expect(u.resetOtomatis, isTrue);
    expect(u.infoDilihat, 3);
    expect(u.resetHour, 18);
  });

  test('data dari versi lama: resetOtomatis belum diputuskan (null), info belum dilihat', () {
    final u = PlannerSettings.fromJson({'energi_per_hari': 230, 'reset_hour': 17});
    expect(u.resetOtomatis, isNull);
    expect(u.infoDilihat, 0);
  });

  test('tugas stage karakter membawa nama karakter (untuk icon)', () {
    final s = PlannerState.kosong('2026-12-20');
    tambahAtauGantiKarakter(s, {
      'character': 'Aleph',
      'total_material_needed': {'Page of Mineral Wealth': 40},
      'wilderness': {'daily_dust': 0, 'daily_sharpodonty': 0},
      'resource_stages': [],
      'insight_stages': [
        {'stage': 'Mountain Echoes II', 'runs': 20, 'activity': 360, 'materials': [
          {'Material': 'Page of Mineral Wealth', 'Quantity': 40}
        ]},
      ],
      'farming_stages': [],
    });
    final hari = DateTime(2026, 12, 20);
    final t = hitungRencanaHariIni(s, hari).tasks.firstWhere((t) => t.section == TaskSection.karakter);
    expect(t.karakter, 'Aleph');
    // setelah dicentang pun tetap ada
    s.hariIni.done[t.key] = t.runs;
    final t2 = hitungRencanaHariIni(s, hari).tasks.firstWhere((x) => x.key == t.key);
    expect(t2.done, isTrue);
    expect(t2.karakter, 'Aleph');
  });
}
