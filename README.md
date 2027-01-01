# RE:1999 Daily Farming Planner

**Bahasa Indonesia** · [English](README.en.md)

Aplikasi Android untuk merencanakan farming harian di game Reverse 1999: event limited, target pribadi, dan upgrade karakter dalam satu daftar tugas harian.

## Cara kerja (v3)

Semua jadi satu: event, target pribadi, rutin gratis, dan karakter berbagi **satu pool energi**.

### 4 tab
- **Planner**: web Kornblume Planner di dalam app. Pilih arcanist → Hitung →
  **Tambahkan ke Planner**, karakter langsung masuk ke daftar tugas tanpa file.
  Kalau karakternya sudah ada, rencananya di-update (stok & centang hari ini tetap aman).
- **Hari Ini**: daftar tugas gabungan + bar energi. Tap = selesai, tahan = atur jumlah run
  (− / +, atau "Lewati hari ini"). Tombol besar "Selesai semua". Setiap aksi bisa
  dibatalkan lewat tombol BATALKAN.
- **Progress**: progres karakter (perkiraan hari selesai), material, event, target.
  Tap angka mana pun untuk "+ Tambah" stok (misal dapat bonus) atau atur total.
- **Kelola**: daftar **Yang sedang dikejar** (dikelompokkan Karakter / Event / Pribadi, dengan
  progres), satu tombol **＋ Tambah target** ("Mau kejar apa?": Karakter, Koin event, Material,
  Lainnya), pengaturan, dan cadangan. Target yang tercapai pindah ke bagian **Selesai** dan
  kembali sendiri kalau stoknya berkurang lagi. Menu ⋮ di tiap target: **⭐ Jadikan prioritas**
  (dikejar lebih dulu setelah event), Hapus. Aktivitas dan daftar mentah stok ada di **Lanjutan**.

### Pembagian energi
1. Aktivitas gratis (energi 0) dihitung sebagai pemasukan, termasuk untuk hari-hari ke depan.
2. Event (resource dengan tanggal berakhir) dapat jatah *secukupnya*: kekurangan dibagi rata
   sampai tanggal berakhir. Bisa diubah jadi All-in.
3. Sisa energi untuk karakter, lalu target pribadi (urutan bisa ditukar di Pengaturan).
4. Bolos sehari tidak menimbulkan utang: besoknya rencana dihitung ulang.
5. Kalau cuma sempat sebagian run, sisa energinya otomatis dipakai tugas lain.

### Stok item & Hitung ulang
**Progress → Isi stok item**: satu layar berisi semua item yang dibutuhkan karakter & target,
termasuk bahan crafting (misal Bifurcated Skeleton). Ketuk angka, isi sesuai game. Setelah
keluar, app menawarkan **Hitung ulang**: target tiap karakter + stok dikirim ke web planner di
dalam app, GLPK menghitung ulang (sama seperti Kornblume), dan rencananya diperbarui. Stok
dipakai berurutan sesuai prioritas (⭐ dulu), jadi tidak pernah terhitung dua kali. Hitungan
berjalan di HP; internet hanya untuk memuat halaman planner. Karakter yang ditambahkan sebelum
v3.11 perlu ditambahkan ulang sekali dari tab Planner supaya targetnya tersimpan.

### Event limited & jadwal patch
**Kelola → Tambah target → Koin event**: nama, koin (bisa lebih dari satu jenis) +
target, stage (energi & koin per run). Tanggal berakhir terisi otomatis dari jadwal
patch (akhir patch − 3 hari, atau akhir phase 1). Event yang sudah berakhir bisa
**Pakai lagi** untuk patch berikutnya (angka sama, stok mulai 0).

Jadwal patch diambil dari `data/patches.json` di web (disimpan untuk offline). Pola:
42 hari per patch, phase 2 di hari ke-21. Tab Hari Ini menampilkan versi & phase saat ini.

### Tabungan material & Pneuma
**Kelola → Tambah target → Material**: pilih material (Thoughts in Entirety juga ada), isi jumlah;
stage paling efisien dipilih otomatis dari data stage web (`data/stages.json`, sama
dengan Kornblume). Stoknya **satu dengan stok karakter**: yang dikejar = kebutuhan
karakter + tabungan, jadi energi tidak terhitung dua kali. Hanya drop langsung; untuk
material yang perlu crafting pakai planner karakter.

Template **Pneuma Analysis**: In-Depth (gratis 2x/hari: 5 Thoughts in Entirety +
9 Thought Element) dan VII (25 energi: 2 Thoughts in Entirety).

Aktivitas lama buatan sendiri yang punya versi standar (misal "Starfall Locale - 6")
ditandai di layar Aktivitas dan bisa diubah dengan satu tap; stok lama ikut pindah.

### ▶ Main & notifikasi (Android)
- **▶ Main** di tab Hari Ini → **Main di HP** (membuka Reverse: 1999 versi Play Store) atau
  **Main di PC** (lihat di bawah). Dengan mode notifikasi, notifikasi **pemandu** menampilkan tugas satu per satu
  dengan tombol **✓ Selesai**, **Lewati**, dan **Berhenti**, jadi tidak perlu bolak-balik ke app.
  Tombolnya tetap jalan walaupun app sudah ditutup.
- **Bubble melayang** (bawaan): bubble kecil berisi jumlah tugas tersisa melayang di atas game.
  Ketuk → **daftar** semua tugas yang belum selesai (bisa di-scroll, tugas berikutnya disorot,
  ketuk untuk centang), atau **satu per satu** dengan tombol **✓ Selesai** (pilih di Pengaturan).
  Tombol **—** untuk mengecilkan. Bubble bebas ditaruh di mana saja dan posisinya diingat,
  disembunyikan otomatis saat app dibuka, dan hilang sendiri saat semua tugas beres. Butuh izin **"Tampil di atas aplikasi lain"** (diminta
  sekali). Bisa diganti ke notifikasi di **Pengaturan → Notifikasi → Pemandu saat ▶ Main**.
  Selama bubble tampil, Android tetap menampilkan satu notifikasi ringkas (wajib dari sistem).
- **Main di PC** membuka layar checklist besar: semua tugas hari ini, progres, dan layar HP tetap
  menyala selama layar itu terbuka (HP jadi layar kedua di samping keyboard).
- Saat kembali ke app, muncul pertanyaan **"Sudah dikerjakan semua?"** kalau masih ada tugas.
- **Kelola → Pengaturan → Notifikasi**: pengingat 2 jam sebelum reset (hanya kalau masih ada
  tugas) dan pengingat event tiap hari mulai H-4 sampai hari terakhir (berhenti kalau target
  tercapai). Izin notifikasi baru diminta saat fitur dinyalakan.
- **Panduan baterai**: langkah per merek HP (Xiaomi/Redmi/POCO, Samsung, OPPO/realme/OnePlus,
  vivo/iQOO, Huawei/Honor, Infinix/Tecno/itel) supaya notifikasi tidak dimatikan sistem, plus
  tombol **Kirim tes**.

### Bahasa
App tersedia dalam **Bahasa Indonesia** (utama) dan **English**. Bawaannya **Auto**:
mengikuti bahasa HP (HP berbahasa Indonesia → Indonesia, selain itu → English).
Bisa dipilih manual di **Kelola → Pengaturan → Bahasa** (Auto / Indo / Eng).
Tab Planner (web) ikut berganti bahasa, begitu juga format angka (1.234 vs 1,234).

### Jenis resource
| Jenis | Ciri |
|---|---|
| Event | punya tanggal berakhir |
| Target pribadi | target > 0, tanpa tanggal |
| Dilacak | target 0 (stok saja) |

### Import karakter
Cara utama lewat tab **Planner** (butuh internet). Cadangan tanpa internet: buka
[Kornblume Data Json Planner](https://mdiaznf23.github.io/kornblume_planner_json_data/)
di browser, **Simpan JSON…**, lalu **Kelola → Lanjutan → Import dari file JSON**.
Tidak ada batas jumlah karakter. Alamat web diatur di `lib/config.dart`.

### Cadangan & pindah HP
**Kelola → Simpan cadangan** menyimpan semua data ke satu file
(`r1999_cadangan_TANGGAL.json`): karakter, stok, event, aktivitas, tabungan, riwayat, dan
pengaturan. Di HP baru (atau setelah install ulang), pilih **Kelola → Pulihkan cadangan**.
Pemulihan masih bisa dibatalkan lewat tombol BATALKAN sesaat setelahnya. File "backup config"
dari versi lama juga bisa dipulihkan dari tombol yang sama (hanya mengganti event & aktivitas).

> Sejak v3.9 nama paket app adalah `com.mdiaznf.r1999planner` (sebelumnya `com.example.re1999_sdk`).
> Android menganggapnya app baru: pasang, atur izin lagi, lalu hapus app lama.

### Upgrade dari versi 2.x
Data lama (Modul 1 & Modul 2) dipindahkan otomatis saat app pertama kali dibuka:
stok, karakter, progress hari ini, dan riwayat. Resource yang namanya mengandung "event"
dijadikan Event dengan tanggal berakhir = tanggal akhir patch lama. Data lama tetap
tersimpan di HP sebagai cadangan.

## Pengembangan

```
flutter pub get
flutter analyze
flutter test        # tes mesin perencanaan, migrasi, jadwal, bahasa, cadangan
```

## Instalasi

### Mengunduh APK Langsung

Unduh file APK dari halaman Releases di repository ini, lalu install langsung ke perangkat Android. Aktifkan opsi "Install from unknown sources" di pengaturan Android kalau diminta.

### Build dari Source

Persyaratan: Flutter SDK sudah terinstall.

```
git clone <url-repo-ini>
cd re1999_sdk
flutter pub get
flutter build apk --release
```

File APK hasil build ada di:

```
build/app/outputs/flutter-apk/app-release.apk
```

### Kunci tanda tangan (untuk APK yang dibagikan)

Tanpa kunci sendiri, APK release ditandatangani kunci debug, dan kunci debug berbeda di tiap
laptop. Supaya orang lain selalu bisa memasang update, buat kunci sekali:

```
keytool -genkey -v -keystore ~/keys/r1999.jks -keyalg RSA -keysize 2048 -validity 10000 -alias r1999
```

Lalu buat `android/key.properties` (sudah diabaikan git, jangan di-commit):

```
storeFile=/home/NAMA/keys/r1999.jks
storePassword=PASSWORD_KAMU
keyAlias=r1999
keyPassword=PASSWORD_KAMU
```

Simpan file `.jks` dan password-nya di tempat aman (misal juga di cloud pribadi). Kalau hilang,
update berikutnya tidak bisa dipasang di atas versi lama dan semua pengguna harus install ulang.
Kalau `key.properties` belum ada, build release tetap jalan dengan kunci debug.

## Struktur Data

- `lib/models/planner_state_model.dart` — satu state untuk semua (settings, resource, aktivitas, karakter, progress harian, riwayat)
- `lib/logic/today_planner.dart` — mesin perencanaan harian (murni Dart, dites di `test/`)
- `lib/logic/migration.dart` — migrasi data dari versi 2.x
- `lib/logic/character_plan_parser.dart` — parsing JSON hasil planner web
- `lib/logic/patch_schedule.dart` — jadwal patch (sama dengan `src/lib/patchSchedule.js` di web)
- `lib/logic/event_ops.dart` — event limited: daftar, simpan, salin, hapus
- `lib/logic/katalog.dart` — data stage web: stage terbaik per material, pencocokan nama
- `lib/logic/target_material_ops.dart` — tabungan material, konversi aktivitas lama, template Pneuma
- `lib/logic/karakter_ops.dart` — tambah / update rencana / hapus karakter
- `lib/l10n/teks.dart` — semua teks app dalam dua bahasa (`TeksId` & `TeksEn`). Kalau satu
  teks belum diterjemahkan, app tidak bisa di-build, jadi tidak ada teks yang tertinggal.
- `lib/l10n/konteks.dart` — `context.tx` untuk mengambil teks di layar
- `lib/logic/hitung_ulang.dart` — daftar Stok item, permintaan & penerapan Hitung ulang
- `lib/logic/cadangan.dart` — cadangan lengkap (simpan / pulihkan semua data)
- `lib/logic/pengingat.dart` — jadwal pengingat & tugas untuk notifikasi pemandu
- `lib/overlay/bubble_app.dart` + `lib/services/bubble_service.dart` — bubble melayang (engine `overlayMain` di `main.dart`)
- `lib/services/notif_service.dart` — notifikasi (pemandu, pengingat, tombol saat app tertutup)
- `lib/services/sistem_service.dart` + `MainActivity.kt` — membuka game, merek HP, pengaturan baterai
- `lib/providers/planner_provider.dart` — satu provider: centang, undo, stok, import, dll
- `lib/screens/` — `today_screen`, `progress_screen`, `kelola_screen`, `onboarding_screen`, dll

## Lisensi

MIT LICENSE
