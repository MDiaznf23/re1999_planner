import '../l10n/teks.dart';
import '../models/planner_state_model.dart';
import 'event_ops.dart';
import 'today_planner.dart';

/// Satu notifikasi terjadwal.
class JadwalNotif {
  final int id;
  final DateTime waktu;
  final String judul;
  final String isi;
  const JadwalNotif({required this.id, required this.waktu, required this.judul, required this.isi});

  @override
  String toString() => '$id @ $waktu: $judul — $isi';
}

/// ID notifikasi. Pemandu satu, pengingat dalam rentang tetap supaya
/// bisa dibatalkan semua sebelum dijadwalkan ulang.
const idPemandu = 1;
const idPengingatAwal = 100;
const idPengingatAkhir = 399;

/// Nama port di app utama yang menerima aksi pemandu (dari notifikasi / bubble),
/// supaya data hanya diubah dari satu tempat saat app hidup.
const namaPortPemandu = 'r1999_pemandu';

/// Id tombol di notifikasi pemandu.
const aksiPemanduSelesai = 'selesai';
const aksiPemanduLewati = 'lewati';
const aksiPemanduUlang = 'ulang';
const aksiPemanduBerhenti = 'berhenti';

/// Aksi `selesai:KUNCI_TUGAS` untuk mencentang tugas tertentu (daftar di bubble).
const awalanSelesaiTugas = 'selesai:';

/// Berapa jam sebelum reset pengingat tugas harian muncul.
const jamSebelumReset = 2;

/// Pengingat event muncul berapa jam setelah hari game dimulai.
const jamSetelahResetEvent = 2;

/// Pengingat event mulai H-4 (sisa 5 hari, termasuk hari ini) sampai hari terakhir.
const sisaHariMulaiPengingatEvent = 5;

/// Berapa hari ke depan pengingat dijadwalkan (dijadwalkan ulang tiap app dibuka/berubah).
const hariKeDepan = 7;

DateTime _tgl(DateTime d) => DateTime(d.year, d.month, d.day);

/// Waktu pengingat reset untuk hari game [d] (hari game d berakhir saat reset hari d+1).
DateTime waktuPengingatReset(DateTime d, int resetHour) =>
    DateTime(d.year, d.month, d.day + 1, resetHour).subtract(const Duration(hours: jamSebelumReset));

/// Waktu pengingat event pada hari game [d].
DateTime waktuPengingatEvent(DateTime d, int resetHour) =>
    DateTime(d.year, d.month, d.day, resetHour).add(const Duration(hours: jamSetelahResetEvent));

bool _eventTercapai(RingkasanEvent e) =>
    e.koin.every((r) => r.target <= 0 || r.stok >= r.target);

/// Semua pengingat yang perlu dijadwalkan dari [sekarang] ke depan.
///
/// - Reset: hari ini hanya kalau masih ada tugas; hari berikutnya selalu
///   (tugas hari itu belum dicentang), asalkan ada tugas sama sekali.
/// - Event: tiap hari dari H-4 sampai hari terakhir, selama target belum tercapai.
List<JadwalNotif> hitungPengingat({
  required PlannerState s,
  required TodayPlan plan,
  required DateTime gameToday,
  required DateTime sekarang,
  required Teks tx,
}) {
  final hasil = <JadwalNotif>[];
  final jam = s.settings.resetHour;
  final hariIni = _tgl(gameToday);

  if (s.settings.pengingatReset && plan.adaTask) {
    for (var i = 0; i < hariKeDepan; i++) {
      final d = DateTime(hariIni.year, hariIni.month, hariIni.day + i);
      final w = waktuPengingatReset(d, jam);
      if (!w.isAfter(sekarang)) continue;
      String isi;
      if (i == 0) {
        final n = plan.belum.length;
        if (n == 0) continue;
        isi = tx.pengingatResetIsiN(n);
      } else {
        isi = tx.pengingatResetIsiUmum;
      }
      hasil.add(JadwalNotif(id: idPengingatAwal + i, waktu: w, judul: tx.pengingatResetJudul, isi: isi));
    }
  }

  if (s.settings.pengingatEvent) {
    final events = daftarEvent(s, hariIni).where((e) => e.aktif && e.target > 0 && !_eventTercapai(e)).toList();
    for (var ei = 0; ei < events.length && ei < 20; ei++) {
      final e = events[ei];
      final kurang = e.koin.fold<int>(0, (t, r) => t + (r.target > r.stok ? r.target - r.stok : 0));
      for (var i = 0; i < hariKeDepan; i++) {
        final d = DateTime(hariIni.year, hariIni.month, hariIni.day + i);
        final sisa = sisaHariDeadline(e.deadline, d);
        if (sisa < 1 || sisa > sisaHariMulaiPengingatEvent) continue;
        final w = waktuPengingatEvent(d, jam);
        if (!w.isAfter(sekarang)) continue;
        hasil.add(JadwalNotif(
          id: idPengingatAwal + 10 + ei * hariKeDepan + i,
          waktu: w,
          judul: sisa == 1 ? tx.pengingatEventTerakhir(e.nama) : tx.pengingatEventSisa(e.nama, sisa),
          isi: tx.pengingatEventIsi(formatAngka(kurang)),
        ));
      }
    }
  }

  hasil.sort((a, b) => a.waktu.compareTo(b.waktu));
  return hasil;
}

/// Tugas yang ditampilkan pemandu: tugas belum selesai pertama yang tidak dilewati.
/// null = tidak ada lagi (semua selesai atau sisanya dilewati).
TodayTask? tugasPemandu(TodayPlan plan, List<String> dilewati) {
  for (final t in plan.tasks) {
    if (!t.done && !dilewati.contains(t.key)) return t;
  }
  return null;
}
