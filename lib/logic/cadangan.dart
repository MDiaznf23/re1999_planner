import '../models/planner_state_model.dart';

/// Penanda file cadangan lengkap (beda dengan file "backup config" yang hanya event & aktivitas).
const jenisCadangan = 'r1999_cadangan';
const versiFormatCadangan = 1;

/// Semua data app dalam satu peta JSON: pengaturan, stok, karakter, event, aktivitas,
/// progress hari ini, tabungan, dan riwayat.
Map<String, dynamic> buatCadangan(PlannerState s, {DateTime? waktu}) => {
      'jenis': jenisCadangan,
      'versi_format': versiFormatCadangan,
      'dibuat': (waktu ?? DateTime.now()).toIso8601String(),
      'state': s.toJson(),
    };

/// true kalau [j] tampak seperti file cadangan lengkap.
bool apakahCadangan(Map<String, dynamic> j) => j['jenis'] == jenisCadangan;

/// Baca file cadangan. null kalau bukan cadangan atau isinya rusak.
PlannerState? bacaCadangan(Map<String, dynamic> j) {
  if (!apakahCadangan(j)) return null;
  final isi = j['state'];
  if (isi is! Map) return null;
  try {
    return PlannerState.fromJson(Map<String, dynamic>.from(isi));
  } catch (_) {
    return null;
  }
}

/// Nama file cadangan, misal r1999_cadangan_2026-12-21.json.
String namaFileCadangan(DateTime t) =>
    'r1999_cadangan_${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}.json';
