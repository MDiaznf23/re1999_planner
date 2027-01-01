// Jalankan: flutter test

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/logic/cadangan.dart';
import 'package:re1999_sdk/logic/event_ops.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';

PlannerState contoh() {
  final s = PlannerState.kosong('2026-12-21');
  s.settings
    ..energiPerHari = 230
    ..bahasa = 'en'
    ..modePemandu = 'notif';
  simpanEvent(
    s,
    EventForm(
      nama: 'Event Shop',
      deadline: '2027-01-24',
      koin: [KoinForm(nama: 'Koin', target: 3000)],
      stage: [StageForm(nama: 'Stage 12', energi: 20, hasil: {0: 300})],
    ),
  );
  s.resources.first.stok = 1200;
  return s;
}

void main() {
  test('cadangan → pulihkan menghasilkan data yang sama persis', () {
    final asli = contoh();
    // lewat teks JSON, seperti file sungguhan
    final file = jsonDecode(jsonEncode(buatCadangan(asli))) as Map<String, dynamic>;
    final pulih = bacaCadangan(file);
    expect(pulih, isNotNull);
    // dibandingkan dengan data yang sudah sekali disimpan-dibaca (seperti penyimpanan biasa)
    final normal = PlannerState.fromJson(jsonDecode(jsonEncode(asli.toJson())) as Map<String, dynamic>);
    expect(jsonEncode(pulih!.toJson()), jsonEncode(normal.toJson()));
    expect(pulih.settings.bahasa, 'en');
    expect(pulih.resources.first.stok, 1200);
  });

  test('file lain (backup config / JSON karakter) bukan cadangan', () {
    expect(bacaCadangan({'resources': [], 'activities': []}), isNull);
    expect(apakahCadangan({'character': 'An-an Lee'}), isFalse);
    expect(bacaCadangan({'jenis': jenisCadangan, 'state': 'rusak'}), isNull);
  });

  test('nama file memakai tanggal', () {
    expect(namaFileCadangan(DateTime(2026, 1, 5)), 'r1999_cadangan_2026-01-05.json');
  });
}
