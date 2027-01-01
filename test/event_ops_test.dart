// Jalankan: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/logic/event_ops.dart';
import 'package:re1999_sdk/logic/today_planner.dart';
import 'package:re1999_sdk/models/activity_model.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';
import 'package:re1999_sdk/models/resource_model.dart';

final hari = DateTime(2026, 12, 20);

EventForm formContoh() => EventForm(
      nama: 'Event Shop 4.0',
      deadline: '2027-01-25',
      koin: [KoinForm(nama: 'Koin Camelot', target: 30000), KoinForm(nama: 'Token Kuda', target: 120)],
      stage: [
        StageForm(nama: 'Stage 12', energi: 20, hasil: {0: 300}),
        StageForm(nama: 'Stage 13', energi: 25, hasil: {0: 200, 1: 3}),
        StageForm(nama: 'Bonus harian', energi: 0, maxRun: 1, hasil: {1: 5}),
      ],
    );

void main() {
  test('form kosong tidak valid, form contoh valid', () {
    expect(EventForm.kosong('2027-01-25').periksa(), isNotNull);
    expect(formContoh().periksa(), isNull);
  });

  test('simpan event baru: koin jadi resource ber-deadline, stage jadi aktivitas', () {
    final s = PlannerState.kosong('2026-12-20');
    simpanEvent(s, formContoh());
    expect(s.resources.length, 2);
    expect(s.resources.every((r) => r.deadline == '2027-01-25' && r.grup != null), isTrue);
    expect(s.activities.length, 3);
    final ev = daftarEvent(s, hari).single;
    expect(ev.nama, 'Event Shop 4.0');
    expect(ev.aktif, isTrue);
    expect(ev.stage.length, 3);
    // langsung muncul di rencana hari ini
    final p = hitungRencanaHariIni(s, hari);
    expect(p.tasks.where((t) => t.section == TaskSection.event), isNotEmpty);
  });

  test('ubah event: stok tetap, stage dihapus ikut hilang', () {
    final s = PlannerState.kosong('2026-12-20');
    simpanEvent(s, formContoh());
    s.resources.first.stok = 4500;
    final f = formDariEvent(daftarEvent(s, hari).single);
    f.koin.first.target = 25000;
    f.stage.removeAt(1);
    simpanEvent(s, f);
    expect(s.resources.length, 2);
    expect(s.resources.first.stok, 4500);
    expect(s.resources.first.target, 25000);
    expect(s.activities.length, 2);
    expect(daftarEvent(s, hari).length, 1, reason: 'tetap satu event');
  });

  test('salin event lama untuk patch baru: angka sama, stok 0, tanggal baru', () {
    final s = PlannerState.kosong('2026-12-20');
    simpanEvent(s, formContoh());
    s.resources.first.stok = 30000;
    final lama = daftarEvent(s, hari).single;
    final f = salinEvent(lama, '2027-03-08');
    simpanEvent(s, f);
    final events = daftarEvent(s, hari);
    expect(events.length, 2);
    final baru = events.firstWhere((e) => e.deadline == '2027-03-08');
    expect(baru.stok, 0);
    expect(baru.target, 30120);
    expect(baru.stage.length, 3);
  });

  test('hapus event: koin, stage & centang hari ini ikut hilang', () {
    final s = PlannerState.kosong('2026-12-20');
    simpanEvent(s, formContoh());
    final a = s.activities.first;
    s.hariIni.done[keyActivity(a.id)] = 3;
    hapusEvent(s, daftarEvent(s, hari).single.kunci);
    expect(s.resources, isEmpty);
    expect(s.activities, isEmpty);
    expect(s.hariIni.done, isEmpty);
  });

  test('event lama (tanpa grup) dikenali & bisa diedit tanpa merusak target pribadi', () {
    final s = PlannerState.kosong('2026-12-20');
    s.resources.addAll([
      Resource(id: 'coin', nama: 'Coin Event Shop', target: 30000, stok: 100, deadline: '2026-08-11'),
      Resource(id: 'ent', nama: 'Thoughts of Entirety', target: 300, stok: 0),
    ]);
    s.activities.add(Activity(id: 'ev', nama: 'Event Shop', energiPerRound: 20, prioritas: 1, hasil: [
      ActivityResult(resourceId: 'coin', jumlahPerRound: 300),
      ActivityResult(resourceId: 'ent', jumlahPerRound: 1),
    ]));
    final ev = daftarEvent(s, hari).single;
    expect(ev.kunci, 'res:coin');
    expect(ev.aktif, isFalse);

    final f = formDariEvent(ev)..deadline = '2027-01-25';
    simpanEvent(s, f);
    expect(s.resourceById('coin')!.deadline, '2027-01-25');
    expect(s.resourceById('coin')!.stok, 100);
    final hasil = s.activityById('ev')!.hasil.map((h) => h.resourceId).toSet();
    expect(hasil, {'coin', 'ent'}, reason: 'hasil ke target pribadi tetap ada');
  });

  test('urutan: event aktif dulu, lalu yang berakhir (terbaru dulu)', () {
    final s = PlannerState.kosong('2026-12-20');
    simpanEvent(s, formContoh()..nama = 'A'..deadline = '2026-10-01');
    simpanEvent(s, formContoh()..nama = 'B'..deadline = '2027-01-25');
    simpanEvent(s, formContoh()..nama = 'C'..deadline = '2026-11-01');
    expect(daftarEvent(s, hari).map((e) => e.nama).toList(), ['B', 'C', 'A']);
  });
}
