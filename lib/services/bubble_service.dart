import 'dart:async';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ukuran jendela bubble (dp). Lingkarannya sedikit lebih kecil supaya bayangan tidak terpotong.
const ukuranBubble = 64;
const lebarKartuBubble = 280;
const tinggiKartuBubble = 176;

/// Pesan dari app ke bubble: baca ulang data.
const pesanSegarkan = 'segarkan';

/// Pesan dari app ke bubble: baru saja ditampilkan (atur ukuran & posisi).
const pesanTampil = 'tampil';

String _kunciPosisi(bool landscape) => landscape ? 'r1999_posisi_bubble_l' : 'r1999_posisi_bubble_p';

/// Posisi bubble terakhir (dp, dari kiri atas), terpisah untuk layar tegak & miring.
/// null = belum pernah digeser.
Future<OverlayPosition?> muatPosisiBubble({required bool landscape}) async {
  try {
    final p = await SharedPreferences.getInstance();
    await p.reload();
    final v = p.getString(_kunciPosisi(landscape))?.split(',');
    if (v == null || v.length != 2) return null;
    final x = double.tryParse(v[0]);
    final y = double.tryParse(v[1]);
    return x == null || y == null ? null : OverlayPosition(x, y);
  } catch (_) {
    return null;
  }
}

Future<void> simpanPosisiBubble(OverlayPosition pos, {required bool landscape}) async {
  try {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kunciPosisi(landscape), '${pos.x.round()},${pos.y.round()}');
  } catch (_) {
    // abaikan
  }
}

/// Bubble melayang di atas game (flutter_overlay_window). Hanya Android.
/// Tampilan bubble sendiri ada di `lib/overlay/bubble_app.dart`.
class BubbleService {
  static bool get didukung => Platform.isAndroid;

  /// App sedang dibuka di layar → bubble disembunyikan (tugas sudah terlihat di app).
  static bool _appDiDepan = true;

  static Future<bool> izinAda() async {
    if (!didukung) return false;
    try {
      return await FlutterOverlayWindow.isPermissionGranted();
    } catch (_) {
      return false;
    }
  }

  /// Buka pengaturan "Tampil di atas aplikasi lain". true kalau diizinkan.
  static Future<bool> mintaIzin() async {
    if (!didukung) return false;
    try {
      await FlutterOverlayWindow.requestPermission().timeout(const Duration(minutes: 3));
    } catch (_) {
      // ditolak / waktu habis / tidak ada activity: cek ulang di bawah
    }
    return izinAda();
  }

  static Future<bool> aktif() async {
    if (!didukung) return false;
    try {
      return await FlutterOverlayWindow.isActive();
    } catch (_) {
      return false;
    }
  }

  /// Tampilkan bubble (atau segarkan isinya kalau sudah tampil).
  static Future<void> tampilkan({required String judulNotif, required String isiNotif}) async {
    if (!didukung) return;
    if (await aktif()) {
      segarkan();
      return;
    }
    // Ukuran awal dalam piksel; setelah tampil, bubble mengatur ukurannya sendiri (dp).
    final views = PlatformDispatcher.instance.views;
    final rasio = views.isEmpty ? 2.5 : views.first.devicePixelRatio;
    final px = (ukuranBubble * rasio).round();
    try {
      await FlutterOverlayWindow.showOverlay(
        width: px,
        height: px,
        // Kiri atas + tanpa gravitasi: bubble bebas ditaruh di mana saja.
        alignment: OverlayAlignment.topLeft,
        flag: OverlayFlag.defaultFlag,
        enableDrag: true,
        positionGravity: PositionGravity.none,
        overlayTitle: judulNotif,
        overlayContent: isiNotif,
        visibility: NotificationVisibility.visibilityPublic,
      );
    } catch (_) {
      return;
    }
    if (_appDiDepan) await _terlihat(false);
    _kirim(pesanTampil);
  }

  static Future<void> tutup() async {
    if (!didukung) return;
    try {
      if (await aktif()) await FlutterOverlayWindow.closeOverlay();
      // posisi sudah disimpan bubble sendiri setiap kali dibuka/dikecilkan
    } catch (_) {
      // abaikan
    }
  }

  /// Minta bubble membaca ulang data (tidak ditunggu).
  static void segarkan() => _kirim(pesanSegarkan);

  static void _kirim(String pesan) {
    if (!didukung) return;
    unawaited(
      FlutterOverlayWindow.shareData(pesan)
          .timeout(const Duration(seconds: 2))
          .then((_) {}, onError: (_) {}),
    );
  }

  /// Dipanggil saat app dibuka / ditinggal.
  static Future<void> appDiDepan(bool depan) async {
    _appDiDepan = depan;
    if (!didukung) return;
    if (await aktif()) await _terlihat(!depan);
  }

  static Future<void> _terlihat(bool v) async {
    try {
      await FlutterOverlayWindow.setOverlayVisible(visible: v);
    } catch (_) {
      // abaikan
    }
  }
}
