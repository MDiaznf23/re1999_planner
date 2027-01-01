import 'dart:io';

import 'package:flutter/services.dart';

/// Akses kecil ke sistem Android (lihat MainActivity.kt).
/// Di platform lain semua fungsi aman dipanggil dan tidak melakukan apa-apa.
class Sistem {
  static const _c = MethodChannel('re1999/sistem');

  /// Paket game yang dicoba dibuka, berurutan. Play Store Global dulu.
  static const paketGame = ['com.bluepoch.m.en.reverse1999'];

  static bool get didukung => Platform.isAndroid;

  static Future<bool> _bool(String metode, [Map<String, Object?>? arg]) async {
    if (!didukung) return false;
    try {
      return await _c.invokeMethod<bool>(metode, arg) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Buka Reverse: 1999. false kalau game tidak ditemukan.
  static Future<bool> bukaGame() async {
    for (final p in paketGame) {
      if (await _bool('bukaApp', {'paket': p})) return true;
    }
    return false;
  }

  static Future<bool> adaGame() async {
    for (final p in paketGame) {
      if (await _bool('adaApp', {'paket': p})) return true;
    }
    return false;
  }

  /// Merek HP, huruf kecil (misal "xiaomi", "samsung"). Kosong kalau tidak diketahui.
  static Future<String> merek() async {
    if (!didukung) return '';
    try {
      return await _c.invokeMethod<String>('merek') ?? '';
    } catch (_) {
      return '';
    }
  }

  /// true kalau app sudah bebas dari pembatasan baterai Android.
  static Future<bool> bebasBaterai() => _bool('bebasBaterai');

  /// Minta izin "tanpa batasan baterai" (dialog sistem / layar pengaturan).
  static Future<bool> mintaBebasBaterai() => _bool('mintaBebasBaterai');

  /// Buka halaman info app (izin, baterai, notifikasi).
  static Future<bool> bukaInfoApp() => _bool('bukaInfoApp');

  /// Layar HP tidak mati sendiri selama [nyala] (untuk layar Main di PC).
  static Future<bool> layarTetapNyala(bool nyala) => _bool('layarNyala', {'nyala': nyala});

  /// Buka layar autostart khusus merek. false kalau merek ini tidak punya / gagal.
  static Future<bool> bukaAutostart() => _bool('bukaAutostart');
}

/// Kelompok merek untuk panduan baterai.
enum KelompokMerek { xiaomi, samsung, oppo, vivo, huawei, transsion, lain }

KelompokMerek kelompokMerek(String merek) {
  final m = merek.toLowerCase();
  if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) return KelompokMerek.xiaomi;
  if (m.contains('samsung')) return KelompokMerek.samsung;
  if (m.contains('oppo') || m.contains('realme') || m.contains('oneplus')) return KelompokMerek.oppo;
  if (m.contains('vivo') || m.contains('iqoo')) return KelompokMerek.vivo;
  if (m.contains('huawei') || m.contains('honor')) return KelompokMerek.huawei;
  if (m.contains('infinix') || m.contains('tecno') || m.contains('itel')) return KelompokMerek.transsion;
  return KelompokMerek.lain;
}
