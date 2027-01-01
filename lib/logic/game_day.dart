import 'package:intl/intl.dart';

DateTime getGameDay(int resetHour) {
  final now = DateTime.now();
  if (now.hour < resetHour) {
    return DateTime(now.year, now.month, now.day - 1);
  }
  return DateTime(now.year, now.month, now.day);
}

int hitungSisaHari(String tanggalAkhirStr, int resetHour) {
  final akhir = DateTime.parse(tanggalAkhirStr);
  final hariIni = getGameDay(resetHour);
  final delta = akhir.difference(hariIni).inDays + 1;
  return delta < 0 ? 0 : delta;
}

String formatGameDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Jam reset harian Reverse: 1999 Global = 05:00 UTC-5 (10:00 UTC),
/// dikonversi ke zona waktu HP. Contoh: WIB 17, WITA 18, WIT 19.
int jamResetDefault([DateTime? sekarang]) {
  final offsetMenit = (sekarang ?? DateTime.now()).timeZoneOffset.inMinutes;
  final jam = ((10 * 60 + offsetMenit) / 60).round();
  return ((jam % 24) + 24) % 24;
}
