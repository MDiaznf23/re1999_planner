import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/planner_state_model.dart';

/// Penyimpanan data app v3 (satu key untuk semua).
///
/// Key versi lama dibiarkan apa adanya (tidak dihapus) sebagai cadangan.
class StorageService {
  static const _keyV3 = 'r1999_state_v3';
  static const _keyLamaModul1 = 'r1999_app_state_v2';
  static const _keyLamaModul2 = 'r1999_character_upgrade_state';
  static const _keyJadwal = 'r1999_patches_cache';
  static const _keyJadwalWaktu = 'r1999_patches_cache_waktu';
  static const _keyIkon = 'r1999_ikon_cache';
  static const _keyStage = 'r1999_stages_cache';

  static Future<String?> loadStage() async => (await SharedPreferences.getInstance()).getString(_keyStage);

  static Future<void> saveStage(String raw) async =>
      (await SharedPreferences.getInstance()).setString(_keyStage, raw);

  static Future<String?> loadIkon() async => (await SharedPreferences.getInstance()).getString(_keyIkon);

  static Future<void> saveIkon(String raw) async =>
      (await SharedPreferences.getInstance()).setString(_keyIkon, raw);

  /// Kapan jadwal patch terakhir berhasil diunduh (null = belum pernah).
  static Future<DateTime?> loadJadwalWaktu() async {
    final s = (await SharedPreferences.getInstance()).getString(_keyJadwalWaktu);
    return s == null ? null : DateTime.tryParse(s);
  }

  /// patches.json terakhir yang berhasil diunduh (null kalau belum pernah).
  static Future<String?> loadJadwal() async => (await SharedPreferences.getInstance()).getString(_keyJadwal);

  static Future<void> saveJadwal(String raw) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyJadwal, raw);
    await prefs.setString(_keyJadwalWaktu, DateTime.now().toIso8601String());
  }

  /// Baca ulang dari disk (data bisa diubah isolate lain, misal tombol notifikasi).
  static Future<void> reload() async => (await SharedPreferences.getInstance()).reload();

  static Future<PlannerState?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyV3);
    if (raw == null) return null;
    return PlannerState.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
  }

  static Future<void> save(PlannerState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyV3, jsonEncode(state.toJson()));
  }

  /// Data dari app versi lama, untuk migrasi. null kalau tidak ada / rusak.
  static Future<({Map<String, dynamic>? modul1, Map<String, dynamic>? modul2})> loadVersiLama() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic>? baca(String key) {
      final raw = prefs.getString(key);
      if (raw == null) return null;
      try {
        return Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {
        return null;
      }
    }

    return (modul1: baca(_keyLamaModul1), modul2: baca(_keyLamaModul2));
  }
}
