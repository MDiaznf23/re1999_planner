import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/l10n/teks.dart';
import 'package:re1999_sdk/logic/event_ops.dart';
import 'package:re1999_sdk/logic/today_planner.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';

void main() {
  tearDown(() => pemisahRibuan = '.');

  test('pilih bahasa: id untuk "id", English untuk lainnya', () {
    expect(teksUntuk('id').kode, 'id');
    expect(teksUntuk('en').kode, 'en');
    expect(teksUntuk('ja').kode, 'en');
  });

  test('teks berparameter terisi di kedua bahasa', () {
    expect(const TeksId().subEventSisa(3), 'Event · berakhir 3 hari lagi');
    expect(const TeksEn().subEventSisa(3), 'Event · ends in 3 days');
    expect(const TeksEn().xPerHari(2), ' · 2x/day');
  });

  test('pemisah ribuan mengikuti bahasa', () {
    pemisahRibuan = const TeksEn().pemisahRibuan;
    expect(formatAngka(12345), '12,345');
    pemisahRibuan = const TeksId().pemisahRibuan;
    expect(formatAngka(12345), '12.345');
  });

  test('pesan validasi event ikut bahasa', () {
    final f = EventForm.kosong('2026-12-31');
    expect(f.periksa(), 'Isi nama event.');
    expect(f.periksa(const TeksEn()), 'Enter an event name.');
  });

  test('pengaturan bahasa tersimpan & default otomatis', () {
    final s = PlannerSettings();
    expect(s.bahasa, 'auto');
    s.bahasa = 'en';
    expect(PlannerSettings.fromJson(s.toJson()).bahasa, 'en');
    expect(PlannerSettings.fromJson({}).bahasa, 'auto');
  });

  test('label seksi Hari Ini dua bahasa', () {
    expect(labelSection(const TeksId(), TaskSection.gratis), 'Rutin harian (gratis)');
    expect(labelSection(const TeksEn(), TaskSection.karakter), 'Characters');
  });
}
