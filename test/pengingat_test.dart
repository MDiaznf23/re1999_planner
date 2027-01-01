// Jalankan: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:re1999_sdk/l10n/teks.dart';
import 'package:re1999_sdk/logic/event_ops.dart';
import 'package:re1999_sdk/logic/pengingat.dart';
import 'package:re1999_sdk/logic/today_planner.dart';
import 'package:re1999_sdk/models/planner_state_model.dart';

// Hari game 20 Des 2026, reset 17:00 (WIB).
final hari = DateTime(2026, 12, 20);

PlannerState stateDenganEvent({required String deadline, int stok = 0}) {
  final s = PlannerState.kosong('2026-12-20');
  s.settings
    ..resetHour = 17
    ..pengingatReset = true
    ..pengingatEvent = true;
  simpanEvent(
    s,
    EventForm(
      nama: 'Event Shop',
      deadline: deadline,
      koin: [KoinForm(nama: 'Koin', target: 3000)],
      stage: [StageForm(nama: 'Stage 12', energi: 20, hasil: {0: 300})],
    ),
  );
  s.resources.first.stok = stok;
  return s;
}

List<JadwalNotif> hitung(PlannerState s, DateTime sekarang, [Teks tx = const TeksId()]) =>
    hitungPengingat(s: s, plan: hitungRencanaHariIni(s, hari), gameToday: hari, sekarang: sekarang, tx: tx);

void main() {
  test('waktu: reset hari game 20 Des = 21 Des 15:00, event = 20 Des 19:00', () {
    expect(waktuPengingatReset(hari, 17), DateTime(2026, 12, 21, 15));
    expect(waktuPengingatEvent(hari, 17), DateTime(2026, 12, 20, 19));
    // reset tengah malam tetap benar
    expect(waktuPengingatReset(hari, 0), DateTime(2026, 12, 20, 22));
  });

  test('reset: hari ini sebut jumlah tugas, hari berikutnya umum, total 7 hari', () {
    final s = stateDenganEvent(deadline: '2027-01-30');
    final j = hitung(s, DateTime(2026, 12, 20, 18)).where((n) => n.judul == const TeksId().pengingatResetJudul).toList();
    expect(j.length, 7);
    expect(j.first.waktu, DateTime(2026, 12, 21, 15));
    expect(j.first.isi, contains('1 tugas'));
    expect(j[1].isi, const TeksId().pengingatResetIsiUmum);
    expect(j.map((n) => n.id).toSet().length, 7, reason: 'id unik');
  });

  test('reset: hari ini dilewati kalau semua tugas sudah dicentang', () {
    final s = stateDenganEvent(deadline: '2027-01-30');
    final p = hitungRencanaHariIni(s, hari);
    for (final t in p.tasks) {
      s.hariIni.done[t.key] = t.runs;
    }
    final j = hitung(s, DateTime(2026, 12, 20, 18));
    expect(j.any((n) => n.waktu == DateTime(2026, 12, 21, 15)), isFalse);
    expect(j.any((n) => n.waktu == DateTime(2026, 12, 22, 15)), isTrue);
  });

  test('event: H-4 sampai hari terakhir saja', () {
    // deadline 24 Des → sisa 5 hari pada 20 Des (H-4)
    final s = stateDenganEvent(deadline: '2026-12-24');
    s.settings.pengingatReset = false;
    final j = hitung(s, DateTime(2026, 12, 20, 18));
    expect(j.map((n) => n.waktu).toList(), [
      for (var d = 20; d <= 24; d++) DateTime(2026, 12, d, 19),
    ]);
    expect(j.first.judul, contains('5 hari'));
    expect(j.last.judul, const TeksId().pengingatEventTerakhir('Event Shop'));
    expect(j.first.isi, contains('3.000'));
  });

  test('event: belum H-4 tidak ada pengingat; waktu yang sudah lewat dilewati', () {
    final jauh = stateDenganEvent(deadline: '2027-01-30')..settings.pengingatReset = false;
    expect(hitung(jauh, DateTime(2026, 12, 20, 18)), isEmpty);
    final dekat = stateDenganEvent(deadline: '2026-12-24')..settings.pengingatReset = false;
    // sudah jam 20:00, pengingat hari ini (19:00) terlewat
    expect(hitung(dekat, DateTime(2026, 12, 20, 20)).length, 4);
  });

  test('event: berhenti kalau target sudah tercapai', () {
    final s = stateDenganEvent(deadline: '2026-12-24', stok: 3000)..settings.pengingatReset = false;
    expect(hitung(s, DateTime(2026, 12, 20, 18)), isEmpty);
  });

  test('pengingat mati = tidak ada jadwal', () {
    final s = stateDenganEvent(deadline: '2026-12-24');
    s.settings
      ..pengingatReset = false
      ..pengingatEvent = false;
    expect(hitung(s, DateTime(2026, 12, 20, 18)), isEmpty);
  });

  test('teks pengingat dua bahasa', () {
    final s = stateDenganEvent(deadline: '2026-12-24')..settings.pengingatReset = false;
    final en = hitung(s, DateTime(2026, 12, 20, 18), const TeksEn());
    expect(en.first.judul, isNot(contains('hari')));
  });

  test('pemandu: tugas pertama yang belum selesai & tidak dilewati', () {
    final s = stateDenganEvent(deadline: '2027-01-30');
    final p = hitungRencanaHariIni(s, hari);
    expect(p.belum, isNotEmpty);
    final pertama = tugasPemandu(p, []);
    expect(pertama?.key, p.belum.first.key);
    expect(tugasPemandu(p, [for (final t in p.belum) t.key]), isNull);
    // yang sudah dicentang tidak dipilih
    s.hariIni.done[pertama!.key] = pertama.runs;
    final p2 = hitungRencanaHariIni(s, hari);
    expect(tugasPemandu(p2, [])?.key, isNot(pertama.key));
  });

  test('mode pemandu: bawaan bubble, tersimpan, data lama tetap bubble', () {
    final st = PlannerSettings();
    expect(st.modePemandu, 'bubble');
    st.modePemandu = 'notif';
    expect(PlannerSettings.fromJson(st.toJson()).modePemandu, 'notif');
    expect(PlannerSettings.fromJson({}).modePemandu, 'bubble');
  });

  test('isi bubble: bawaan daftar, tersimpan', () {
    final st = PlannerSettings();
    expect(st.isiBubble, 'daftar');
    st.isiBubble = 'satu';
    expect(PlannerSettings.fromJson(st.toJson()).isiBubble, 'satu');
    expect(PlannerSettings.fromJson({}).isiBubble, 'daftar');
  });

  test('aksi centang tugas tertentu memakai awalan + kunci', () {
    const aksi = '${awalanSelesaiTugas}act:abc:1';
    expect(aksi.startsWith(awalanSelesaiTugas), isTrue);
    expect(aksi.substring(awalanSelesaiTugas.length), 'act:abc:1');
  });
}
