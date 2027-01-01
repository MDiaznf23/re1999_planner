// Jalankan: flutter test
//
// Kasus yang sama dengan scripts/test-patch-news.mjs di web, supaya app dan web
// menghitung tanggal yang identik.

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/logic/game_day.dart';
import 'package:re1999_sdk/logic/patch_schedule.dart';

String f(DateTime? d) => d == null ? '-' : formatGameDate(d);

const cfg = '''
{"durasi_hari": 42, "phase2_hari_ke": 21, "event_tutup_hari_sebelum_akhir": 3,
 "terkonfirmasi": {"3.7": "2026-08-13", "3.8": "2026-09-24", "4.0": "2026-12-17"}}
''';

PatchInfo versi(JadwalPatch j, String v) => j.daftar.firstWhere((p) => p.versi == v);

void main() {
  test('jadwal bawaan: 3.9 perkiraan, 4.0 terkonfirmasi, 4.1 perkiraan', () {
    final j = JadwalPatch.dariJson(cfg);
    expect(f(versi(j, '3.9').mulai), '2026-11-05');
    expect(versi(j, '3.9').perkiraan, isTrue);
    expect(f(versi(j, '4.0').mulai), '2026-12-17');
    expect(f(versi(j, '4.0').phase2), '2027-01-07');
    expect(f(versi(j, '4.0').akhir), '2027-01-28');
    expect(versi(j, '4.0').perkiraan, isFalse);
    expect(f(versi(j, '4.1').mulai), '2027-01-28');
  });

  test('bawaan di app sama dengan contoh', () {
    expect(f(versi(JadwalPatch.bawaan(), '4.0').akhir), '2027-01-28');
  });

  test('koreksi 1 baris: 4.1 mundur -> 4.0 diperpanjang, sesudahnya ikut geser', () {
    final j = JadwalPatch.dariJson(cfg.replaceFirst('"4.0": "2026-12-17"', '"4.0": "2026-12-17", "4.1": "2027-02-04"'));
    expect(f(versi(j, '4.0').akhir), '2027-02-04');
    expect(f(versi(j, '4.2').mulai), '2027-03-18');
    expect(j.daftar.where((p) => p.versi == '4.1').length, 1);
  });

  test('3.9 tertunda jauh tetap satu patch', () {
    final j = JadwalPatch.dariJson(cfg.replaceFirst('"4.0"', '"3.9": "2026-12-01", "4.0"'));
    expect(j.daftar.where((p) => p.versi == '3.9').length, 1);
    expect(f(versi(j, '3.8').akhir), '2026-12-01');
  });

  test('versi x.9 -> (x+1).0', () {
    expect(versiBerikutnya('4.9'), '5.0');
    expect(versiBerikutnya('4.0'), '4.1');
  });

  test('patch saat ini, phase, sisa hari', () {
    final j = JadwalPatch.dariJson(cfg);
    final hari = DateTime(2026, 12, 20);
    final p = j.pada(hari)!;
    expect(p.versi, '4.0');
    expect(p.phase(hari), 1);
    expect(p.sisaHariKePhase2(hari), 18);
    expect(p.sisaHari(hari), 39);
    expect(j.pada(DateTime(2027, 1, 7))!.phase(DateTime(2027, 1, 7)), 2);
    expect(j.pada(DateTime(2026, 1, 1)), isNull, reason: 'sebelum jadwal');
  });

  test('deadline default event: akhir patch - 3 hari, akhir phase 1', () {
    final j = JadwalPatch.dariJson(cfg);
    final hari = DateTime(2026, 12, 20);
    expect(f(j.deadlineAkhirPatch(hari)), '2027-01-25');
    expect(f(j.deadlineAkhirPhase1(hari)), '2027-01-06');
    expect(j.deadlineAkhirPhase1(DateTime(2027, 1, 10)), isNull, reason: 'sudah phase 2');
    // 2 hari sebelum akhir patch: deadline tidak boleh di masa lalu
    expect(f(j.deadlineAkhirPatch(DateTime(2027, 1, 26))), '2027-01-27');
  });

  test('jam reset default dari zona waktu: 10:00 UTC', () {
    expect(jamResetDefault(DateTime.utc(2026, 12, 20)), 10);
  });
}
