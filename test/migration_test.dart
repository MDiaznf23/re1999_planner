// Jalankan: flutter test
//
// Memakai config export asli dari app versi lama.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/logic/migration.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';

const configLama = '''
{"resources":[{"id":"coin_event_shop","nama":"Coin Event Shop","target":30000,"stok":12000},{"id":"thoughts_of_entirety","nama":"Thoughts of Entirety","target":300,"stok":150},{"id":"thoughts_of_elements","nama":"Thoughts of Elements","target":0,"stok":40}],
"activities":[{"id":"act_event_shop","nama":"Event Shop","energi_per_round":20,"hasil":[{"resource_id":"coin_event_shop","jumlah_per_round":300}],"prioritas":1,"max_round_per_hari":null},{"id":"act_pneuma_gratis","nama":"Pneuma Analysis (In-Depth)","energi_per_round":0,"hasil":[{"resource_id":"thoughts_of_entirety","jumlah_per_round":5},{"resource_id":"thoughts_of_elements","jumlah_per_round":9}],"prioritas":3,"max_round_per_hari":2},{"id":"act_pneuma_energi","nama":"Pneuma Analysis VII","energi_per_round":25,"hasil":[{"resource_id":"thoughts_of_entirety","jumlah_per_round":2}],"prioritas":2,"max_round_per_hari":null}],
"planner_config":{"patch":{"tanggal_mulai":"2026-07-23","tanggal_akhir":"2026-08-11"},"energi_per_hari":215,"game_day_reset_hour":17,"mode":"rata"},
"activity_selesai_hari_ini":["act_pneuma_gratis"],"hari_ini_game_date":"2026-12-20","round_hari_ini_per_activity":{"act_pneuma_gratis":2},
"history":[{"tanggal":"2026-12-19","activity_selesai":["Event Shop"],"stok_akhir":{}}]}
''';

const karakterLama = '''
{"characters":[{"id":"c1","character_nama":"Aleph","total_activity":100,"total_days":1.0,"material_target_contrib":{"Page of Mineral Wealth":4}}],
"stage_tasks":[{"id":"s1","character_nama":"Aleph","kategori":"insight","nama_stage":"Mountain Echoes II","total_runs":2,"runs_selesai":1,"energi_per_run":18,"prioritas":1,"materials_info":[{"nama":"Page of Mineral Wealth","jumlah_per_run":2.0}]}],
"material_targets":[{"nama":"Page of Mineral Wealth","target":4,"stok":2}],
"energi_per_hari":205,"game_day_reset_hour":17,"daily_dust":0,"daily_sharpodonty":0,"wilderness_selesai_hari_ini":false,
"hari_ini_game_date":"2026-12-20","history":[{"tanggal":"2026-12-19","stage_selesai":["s1"]}],
"stage_selesai_hari_ini":["s1"],"runs_hari_ini_per_stage":{"s1":1},"auto_complete_snapshot":{}}
''';

void main() {
  test('migrasi config asli: stok, event, energi, progress hari ini, history', () {
    final hasil = migrasiDariVersiLama(
      modul1: jsonDecode(configLama) as Map<String, dynamic>,
      modul2: jsonDecode(karakterLama) as Map<String, dynamic>,
      gameToday: '2026-12-20',
    );
    final s = hasil.state;

    expect(s.resources.length, 3);
    expect(s.resourceById('coin_event_shop')!.stok, 12000);
    expect(s.resourceById('coin_event_shop')!.deadline, '2026-08-11'); // dianggap event
    expect(s.resourceById('thoughts_of_entirety')!.deadline, isNull); // target pribadi
    expect(s.activities.length, 3);
    expect(s.settings.energiPerHari, 215);
    expect(s.settings.resetHour, 17);
    expect(s.settings.onboardingSelesai, isFalse);

    expect(s.chars.characters.single.characterNama, 'Aleph');
    expect(s.chars.stageTasks.single.runsSelesai, 1);
    expect(s.chars.getMaterialTarget('Page of Mineral Wealth')!.stok, 2);

    expect(s.hariIni.done['act:act_pneuma_gratis'], 2);
    expect(s.hariIni.done['stage:s1'], 1);

    expect(s.history.single.tanggal, '2026-12-19');
    expect(s.history.single.items, containsAll(['Event Shop', 'Aleph · Mountain Echoes II']));
    expect(hasil.catatan, isNotEmpty);
  });

  test('state v3 bisa disimpan & dibaca ulang tanpa kehilangan data', () {
    final s = migrasiDariVersiLama(
      modul1: jsonDecode(configLama) as Map<String, dynamic>,
      modul2: jsonDecode(karakterLama) as Map<String, dynamic>,
      gameToday: '2026-12-20',
    ).state;
    final ulang = PlannerState.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>);
    expect(jsonEncode(ulang.toJson()), jsonEncode(s.toJson()));
  });

  test('progress hari kemarin tidak ikut jadi centang hari ini', () {
    final hasil = migrasiDariVersiLama(
      modul1: jsonDecode(configLama) as Map<String, dynamic>,
      gameToday: '2026-12-21',
    );
    expect(hasil.state.hariIni.done, isEmpty);
  });

  test('tanpa data lama sama sekali', () {
    final hasil = migrasiDariVersiLama(gameToday: '2026-12-20');
    expect(hasil.state.resources, isEmpty);
    expect(hasil.state.settings.energiPerHari, 240);
  });
}
