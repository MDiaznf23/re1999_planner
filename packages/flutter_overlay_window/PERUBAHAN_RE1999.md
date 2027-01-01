# Perubahan untuk RE:1999 Planner

Salinan `flutter_overlay_window` 1.0.2 (github.com/X-SLAYER/flutter_overlay_window,
commit d272e2c, MIT) dengan satu perbaikan di `OverlayService.java`:

- Aslinya ukuran layar (`szWindow`) hanya diukur sekali saat bubble muncul. Bubble dimunculkan
  saat app masih portrait, lalu game memutar layar ke landscape, sehingga bubble hanya bisa
  digeser di area selebar layar portrait (terlihat "tertahan" di kiri atau kanan).
- Ditambah `onConfigurationChanged` + `ukurLayar()`: saat HP diputar, layar diukur ulang dan
  posisi bubble dijaga tetap di dalam layar.

Bagian yang diubah ditandai `[re1999]`.
