// FILE INI DIBUAT OTOMATIS dari tabel terjemahan. Jangan diedit manual.
// Dua bahasa: Indonesia (utama) & English. Kalau ada teks yang belum
// diterjemahkan, build gagal (karena kelas abstrak).

/// Semua teks yang tampil di app.
abstract class Teks {
  const Teks();

  /// 'id' atau 'en'
  String get kode;

  /// Pemisah ribuan untuk angka (1.234 vs 1,234)
  String get pemisahRibuan;

  String akhirPatch(String versi);
  String get akhirPhase1;
  String get aktivitas;
  String get aktivitasCustom;
  String get aktivitasCustomSub;
  String get aktivitasPrioritasInfo;
  String aktivitasSub(int n);
  String get allInKejar;
  String get allInMati;
  String get allInMatiTanggal;
  String get ambilDataStage;
  String get ambilWilderness;
  String get atur;
  String get backupConfig;
  String get backupConfigSub;
  String get bahanCrafting;
  String get bahasa;
  String get bahasaOtomatis;
  String get bahasaOtomatisSub;
  String get batal;
  String get batalkan;
  String get bateraiAman;
  String get bateraiBelumAman;
  List<String> get bateraiLangkahHuawei;
  List<String> get bateraiLangkahLain;
  List<String> get bateraiLangkahOppo;
  List<String> get bateraiLangkahSamsung;
  List<String> get bateraiLangkahTranssion;
  List<String> get bateraiLangkahVivo;
  List<String> get bateraiLangkahXiaomi;
  String get bateraiPenjelasan;
  String get belum;
  String get belumAdaDilacak;
  String get belumAdaEventTarget;
  String get belumAdaRiwayat;
  String get belumAdaTarget;
  String get berakhir;
  String berakhirHariLagiTanggal(int n, String t);
  String berakhirTanggal(String t);
  String berakhirTanggalHari(String t, int n);
  String berakhirTitikDua(String t);
  String get beresHariIni;
  String get bubbleBukaApp;
  String get bubbleKecilkan;
  String get bubbleNotifIsi;
  String get bubbleSelesai;
  String bubbleSisaN(int n);
  String get bukaAutostart;
  String get bukaGame;
  String get bukaInfoApp;
  String get butuhInternetStage;
  String butuhTotal(String n);
  String get cadanganDipulihkan;
  String get cadanganPulihkan;
  String get cadanganPulihkanIsi;
  String get cadanganPulihkanSub;
  String get cadanganPulihkanTanya;
  String get cadanganSimpan;
  String get cadanganSimpanSub;
  String get cadanganTidakDikenali;
  String get cariItemStok;
  String get cariMaterial;
  String get catatanFarming;
  String get cekHasilStage;
  String get cekNamaEvent;
  String get cekNamaKoin;
  String get cekNamaStage;
  String get cekTargetKoin;
  String get cobaLagi;
  String get cobaNotif;
  String get cobaNotifPenjelasan;
  String configDiimport(int r, int a);
  String get contohNamaEvent;
  String get contohNamaStage;
  String get dataKarakterTidakDikenali;
  String get dataLamaRusak;
  String get dibatalkan;
  String dibuatSebelumAkhir(int n);
  String digantiTabungan(String m, String stage, int energi, String drop);
  String get dilacak;
  String get dilewati;
  String get elementDiPencarian;
  String get energi;
  String get energiDipakaiLabel;
  String energiDirencanakan(String dipakai, String total);
  String get energiPerHari;
  String get energiPerHariBantu;
  String get energiPerRun;
  String get energiPerRunPanjang;
  String energiSisa(String sisa);
  String get energiTambahanIsi;
  String get energiTambahanJudul;
  String energiTermasukEkstra(int ekstra, String sisa);
  String get event;
  String get eventBaru;
  String get eventLimited;
  String get eventPunyaTanggal;
  String eventSudahBerakhir(int n);
  String get eventTarget;
  String get farmDi;
  String get fileBukanPlanner;
  String get gagalImport;
  String get gameTidakDitemukan;
  String get gratis;
  String get gratisLabel;
  String get grupEvent;
  String get grupKarakter;
  String get grupPribadi;
  String get hapus;
  String hapusEnergiEkstra(int n);
  String get hapusEvent;
  String get hapusPrioritas;
  String get hariAktif30;
  String hariGame(String hari, String tanggal, String iso);
  String get hariIniKecil;
  String hariLagi(int n);
  String get hariTerakhir;
  String get hariTerakhirEvent;
  String hariTerakhirTanggal(String t);
  String hasilAngka(String n);
  String get hasilPerRun;
  String get hintTambah;
  String get hintTotal;
  String get hitungButuhHp;
  String get hitungButuhInternet;
  String hitungGagalPesan(String pesan);
  String get hitungKelamaan;
  String hitungSebagianGagal(int n);
  String hitungSelesai(int n);
  String get hitungTidakAdaKarakter;
  String get hitungUlangJudul;
  String get hitungUlangSub;
  String hpKamu(String m);
  String get ikutiServer;
  String ikutiServerSub(String jam);
  String get importFileCadangan;
  String get importFileJson;
  String get iniFileCadangan;
  String get isiBubbleLabel;
  String get isiDaftar;
  String get isiDaftarSub;
  String get isiSatu;
  String get isiSatuSub;
  String get isiStokItem;
  String get isiStokItemSub;
  String get izinBubbleGagal;
  String get izinBubbleIsi;
  String get izinBubbleJudul;
  String get izinBubbleNanti;
  String get izinNotifDitolak;
  String get izinkan;
  String get jadikanPrioritas;
  String get jadwalBawaan;
  String get jadwalDiperbarui;
  String get jadwalGagal;
  String get jadwalPatch;
  String get jadwalPenjelasan;
  String jadwalWaktu(String waktu);
  String get jamResetHarian;
  String get jamTugasBerganti;
  String get jenisKoinLain;
  String get jumlahLain;
  String jumlahTugas(int n);
  String get kanalPemandu;
  String get kanalPengingat;
  String get karakter;
  String get karakterDidahulukan;
  String karakterDitambahkan(String nama);
  String get karakterDuluSub;
  String karakterJumlah(int n);
  String karakterN(String n);
  String karakterPlusTabungan(String k, String t);
  String karakterSudahMengejar(String n, String m);
  String get karakterTidakDikenali;
  String get kelompokFarming;
  String get kelompokStage;
  String ketKarakterPlus(String n);
  String ketMaterialBersama(String angka, String karakter, String pribadi);
  String ketTabunganStage(String n, String stage, int energi);
  String get kirimTes;
  String get koinDikumpulkan;
  String koinKePerRun(int n);
  String get konversiPenjelasan;
  String get kosongBebas;
  String get kosongIsi;
  String get kosongJudul;
  String get kosongkanDilacak;
  String get kosongkanTanpaBatas;
  String kurungHariLagi(int n);
  String get kurungSudahLewat;
  String get lainnya;
  String lainnyaJumlah(int n);
  String get lainnyaTambahAktivitas;
  String langkahUntuk(String m);
  String get lanjutan;
  String get levelMax;
  String get lewatiHariIni;
  String get lihatUbah;
  String get mainDiHp;
  String get mainDiHpSub;
  String get mainDiPc;
  String get mainDiPcSub;
  String get mainJudul;
  String get mainPenjelasan;
  String get maksRunHari;
  String get maksRunPerHari;
  String maksXPerHari(int n);
  String get material;
  String get materialJugaKarakter;
  String get mauDitabung;
  String get mauKejarApa;
  String get menuBatalkanSemua;
  String get menuPengaturan;
  String get menuRiwayat;
  String mingguIni(int n);
  String get modeAturTotal;
  String get modeBubble;
  String get modeBubbleSub;
  String get modeNotifDipilih;
  String get modeNotifSub;
  String get modePcJudul;
  String get modePcPetunjuk;
  String modePcProgres(int n, int total);
  String modePcSudahSelesai(int n);
  String get modePemanduLabel;
  String get modeTambah;
  String get muatUlang;
  String nAktivitasStandar(int n);
  List<String> get namaBulan;
  List<String> get namaBulanPendek;
  String get namaContohKoin;
  String get namaContohStage;
  String get namaEvent;
  List<String> get namaHari;
  List<String> get namaHariPendek;
  String get namaKoin;
  String namaPerRun(String nama);
  String get namaResmiPneuma;
  String get namaStage;
  String get nanti;
  String get navHariIni;
  String get navKelola;
  String get navPlanner;
  String get navProgress;
  String get nolGratis;
  String get nolGratisPneuma;
  String get notifHanyaAndroid;
  String get notifikasi;
  String get obBisaDiubah;
  String get obDataLama;
  String get obEnergi;
  String get obHalo;
  String get obIntro;
  String get obMulai;
  String get obReset;
  String get pakaiLagi;
  String get pakaiNotifSaja;
  String get palingEfisien;
  String get panduanBaterai;
  String get pasang;
  String patchBerakhir(int phase, int n);
  String patchKePhase2(String tanggal, int n);
  String patchVersi(String versi, String mulai, String akhir);
  String get pemanduAktifJudul;
  String get pemanduBeresIsi;
  String get pemanduBeresJudul;
  String get pemanduHanyaAndroid;
  String get pemanduNyalaPc;
  String get pemanduNyalaPcBubble;
  String get pemanduPetunjuk;
  String get pemanduPetunjukBubble;
  String pemanduSekarang(String t);
  String pemanduSisaDilewati(int n);
  String get pemanduSisaDilewatiIsi;
  String get pemanduTombolBerhenti;
  String get pemanduTombolLewati;
  String get pemanduTombolSelesai;
  String get pemanduTombolUlang;
  String pemanduUrutan(int n, int total);
  String get pembagianEnergi;
  String pengaturanSub(int energi, int jam);
  String pengingatEventIsi(String kurang);
  String get pengingatEventLabel;
  String pengingatEventSisa(String nama, int n);
  String get pengingatEventSub;
  String pengingatEventTerakhir(String nama);
  String pengingatResetIsiN(int n);
  String get pengingatResetIsiUmum;
  String get pengingatResetJudul;
  String get pengingatResetLabel;
  String pengingatResetSub(String jam);
  String perRunKategori(int energi, String drop, String kategori);
  String get perbaruiDiPlanner;
  String get perbaruiSekarang;
  String peringatanTakCukup(String nama, String butuh, String ada);
  String get perkiraan;
  String get perkiraanKurung;
  String perkiraanRun(int run, String energi);
  String perluTambahUlang(String nama);
  String persenSisaEnergi(int p, String n);
  String get pilihEvent;
  String get pilihFile;
  String get pilihKarakter;
  String get pilihKarakterSub;
  String get pilihKarakterSubFile;
  String get pilihLainnya;
  String get pilihLainnyaSub;
  String get pilihMaterial;
  String get pilihMaterialSub;
  String get plannerDiKomputer;
  String get plannerGagalIsi;
  String get plannerGagalJudul;
  String get plannerHanyaHp;
  String get plannerKarakter;
  String get plannerTidakTerbaca;
  String get pneumaDiPencarian;
  String get pneumaPenjelasan;
  String get pneumaSub;
  String progresBerakhirLagi(String progres, int n);
  String progresBerakhirTanggal(String progres, String tanggal);
  String get pulihkanConfig;
  String get pulihkanConfigSub;
  String rencanaDiperbarui(String nama);
  String get reset;
  String get resetSemua;
  String get resetSemuaIsi;
  String get resetSemuaSub;
  String get resetSemuaTanya;
  String get resmi;
  String get resourceKosong;
  String ringkasEvent(int koin, int stage, String tanggal);
  String runDariTotal(int a, int b);
  String runsBerapa(int n);
  String get runsUbahDikerjakan;
  String get salinDariSebelumnya;
  String get sedangDikejar;
  String get seksiEvent;
  String get seksiGratis;
  String get seksiKarakter;
  String get seksiTarget;
  String get seksiWilderness;
  String selesaiJumlah(int n);
  String get selesaiPenjelasan;
  String get selesaiPesta;
  String selesaiSemua(int n);
  String get sembunyikan;
  String get semuaItemStok;
  String get semuaItemStokSub;
  String get semuaStageSelesai;
  String get semuaSudahDiubah;
  String get siapUpgrade;
  String get simpan;
  String get simpanConfig;
  String get simpanEvent;
  String sisaEnergi(String n);
  String snackDibatalkan(String nama);
  String snackDihapus(String nama);
  String snackDilewati(String nama);
  String snackDisimpan(String nama);
  String snackDitambahkan(String nama);
  String get snackEnergiKurang;
  String snackEnergiTambah(int n);
  String get snackNamaPneuma;
  String get snackPneumaDipasang;
  String get snackResetSemua;
  String snackRun(String nama, int n);
  String get snackSemuaDibatalkan;
  String snackTabunganDihapus(String m);
  String snackTabunganDisimpan(String m);
  String snackTugasSelesai(int n);
  String get stageDifarm;
  String get stageLain;
  String get status;
  String get statusBaterai;
  String get statusBubble;
  String get statusNotif;
  String get stokBerubahIsi;
  String get stokBerubahJudul;
  String get stokCukup;
  String get stokDiGame;
  String get stokItemJudul;
  String get stokItemKosong;
  String get stokItemPetunjuk;
  String stokLabel(String n);
  String stokSekarang(String stok);
  String get stokSekarangLabel;
  String stokSekarangTarget(String stok, String target);
  String get subEventBerakhir;
  String get subEventHariTerakhir;
  String subEventSisa(int n);
  String get subRutinGratis;
  String subTabungan(String m);
  String get subWilderness;
  String get sudahBerakhir;
  String sudahBerakhirJumlah(int n);
  String sudahDikejar(String isi);
  String get tabungan;
  String get tabunganDiAtas;
  String tabunganJumlah(int n);
  String get tabunganKosong;
  String get tabunganKosongSub;
  String tabunganLainN(String n);
  String get tabunganMaterial;
  String get tabunganMaterialSub;
  String get tabunganPenjelasan;
  String get tambah;
  String get tambahAktivitas;
  String get tambahEvent;
  String get tambahEventManual;
  String tambahEventOtomatis(String versi);
  String get tambahTarget;
  String get tambahkan;
  String get tanggalLain;
  String tanyaSisaN(int n);
  String get tanyaSudahSemua;
  String get tapUntukStok;
  String get target;
  String get targetAktivitas;
  String get targetDuluSub;
  String get targetElement;
  String get targetElementBantu;
  String get targetPribadi;
  String get targetPribadiLabel;
  String get targetStok;
  String targetStokSub(int n);
  String get targetTercapai;
  String get targetThoughts;
  String get tersimpan;
  String get tesIsi;
  String get tesJudul;
  String get tipsShopTutup;
  String get titikPerkiraan;
  String titikStok(String n);
  String get tombolBelumLanjut;
  String get tombolEnergi;
  String get tombolMain;
  String get tombolSelesaiMain;
  String get tombolYaSemua;
  String tugasBaruJam(String jam);
  String tugasBergantiJam(String jam);
  String get tugasSelesaiLabel;
  String get tutup;
  String get ubah;
  String get ubahAktivitas;
  String get ubahEvent;
  String get update;
  String get updateRencanaIsi;
  String updateRencanaJudul(String nama);
  String xPerHari(int n);
  String get ya240;
  String get zonaBahaya;
}

class TeksId extends Teks {
  const TeksId();

  @override
  String get kode => "id";

  @override
  String get pemisahRibuan => ".";

  @override
  String akhirPatch(String versi) => "Akhir patch $versi";
  @override
  String get akhirPhase1 => "Akhir phase 1";
  @override
  String get aktivitas => "Aktivitas";
  @override
  String get aktivitasCustom => "Aktivitas custom";
  @override
  String get aktivitasCustomSub => "Isi sendiri, untuk yang tidak umum";
  @override
  String get aktivitasPrioritasInfo => "Geser ☰ untuk mengubah prioritas (dipakai kalau energi tidak cukup). Event selalu didahulukan sesuai tanggal berakhirnya.";
  @override
  String aktivitasSub(int n) => "$n aktivitas (stage event, Pneuma, dll)";
  @override
  String get allInKejar => "All-in (kejar secepatnya)";
  @override
  String get allInMati => "Mati = dibagi rata sampai hari terakhir";
  @override
  String get allInMatiTanggal => "Mati = dibagi rata sampai tanggal berakhir";
  @override
  String get ambilDataStage => "Mengambil data stage dari web…";
  @override
  String get ambilWilderness => "Ambil hasil Wilderness";
  @override
  String get atur => "Atur";
  @override
  String get backupConfig => "Backup config";
  @override
  String get backupConfigSub => "Simpan event, target & aktivitas ke file";
  @override
  String get bahanCrafting => "Bahan crafting";
  @override
  String get bahasa => "Bahasa / Language";
  @override
  String get bahasaOtomatis => "Auto";
  @override
  String get bahasaOtomatisSub => "Auto = mengikuti bahasa HP.";
  @override
  String get batal => "Batal";
  @override
  String get batalkan => "BATALKAN";
  @override
  String get bateraiAman => "Notifikasi aman dari penghemat baterai";
  @override
  String get bateraiBelumAman => "Notifikasi bisa telat atau hilang. Atur sekarang";
  @override
  List<String> get bateraiLangkahHuawei => const ["Buka Autostart (Peluncuran aplikasi) → matikan \"Kelola otomatis\" untuk app ini.", "Di jendela yang muncul, nyalakan ketiga pilihan (mulai otomatis, mulai sekunder, berjalan di latar belakang)."];
  @override
  List<String> get bateraiLangkahLain => const ["Buka info app → Baterai → pilih \"Tidak dibatasi\" atau \"Unrestricted\".", "Pastikan notifikasi app ini tidak dimatikan."];
  @override
  List<String> get bateraiLangkahOppo => const ["Buka info app → Penggunaan baterai → izinkan \"Aktivitas latar belakang\".", "Nyalakan \"Mulai otomatis\" (lewat tombol Buka Autostart).", "Buka daftar app terbaru, lalu kunci app ini."];
  @override
  List<String> get bateraiLangkahSamsung => const ["Buka info app → Baterai → pilih \"Tidak dibatasi\".", "Pengaturan → Perawatan perangkat → Baterai → Batas penggunaan latar belakang: pastikan app ini tidak ada di daftar \"Aplikasi tidur\"."];
  @override
  List<String> get bateraiLangkahTranssion => const ["Buka Autostart (Phone Master) → izinkan app ini.", "Buka info app → Baterai → pilih tanpa batasan."];
  @override
  List<String> get bateraiLangkahVivo => const ["Pengaturan → Baterai → Konsumsi daya latar belakang tinggi → izinkan app ini.", "Nyalakan \"Mulai otomatis\" (lewat tombol Buka Autostart)."];
  @override
  List<String> get bateraiLangkahXiaomi => const ["Buka info app → Penghemat baterai → pilih \"Tanpa batasan\".", "Di info app yang sama, nyalakan \"Mulai otomatis\" (Autostart).", "Buka daftar app terbaru, tahan kartu app ini, lalu ketuk ikon gembok 🔒 supaya tidak ikut ditutup.", "Kalau bubble tidak muncul: info app → Izin lainnya → izinkan \"Tampilkan jendela pop-up saat berjalan di latar belakang\"."];
  @override
  String get bateraiPenjelasan => "Beberapa HP mematikan app di latar belakang untuk menghemat baterai, sehingga pengingat telat atau tidak muncul. Atur sekali saja.";
  @override
  String get belum => "Belum";
  @override
  String get belumAdaDilacak => "Belum ada yang dilacak. Tambahkan dari tab Kelola.";
  @override
  String get belumAdaEventTarget => "Belum ada event/target. Tambahkan dulu di \"Event & target\".";
  @override
  String get belumAdaRiwayat => "Belum ada riwayat.\nSetiap tugas yang kamu centang tercatat di sini.";
  @override
  String get belumAdaTarget => "Belum ada target. Tekan Tambah target untuk mulai.";
  @override
  String get berakhir => "Berakhir";
  @override
  String berakhirHariLagiTanggal(int n, String t) => "Berakhir $n hari lagi ($t)";
  @override
  String berakhirTanggal(String t) => "Berakhir $t";
  @override
  String berakhirTanggalHari(String t, int n) => "berakhir $t ($n hari)";
  @override
  String berakhirTitikDua(String t) => "Berakhir: $t";
  @override
  String get beresHariIni => "Beres hari ini ✓";
  @override
  String get bubbleBukaApp => "Sisa tugas dilewati. Buka app untuk melihat.";
  @override
  String get bubbleKecilkan => "Kecilkan";
  @override
  String get bubbleNotifIsi => "Ketuk bubble untuk mencentang tugas.";
  @override
  String get bubbleSelesai => "Selesai";
  @override
  String bubbleSisaN(int n) => "Sisa $n tugas · ketuk untuk centang";
  @override
  String get bukaAutostart => "Buka Autostart";
  @override
  String get bukaGame => "Buka game";
  @override
  String get bukaInfoApp => "Buka info app";
  @override
  String get butuhInternetStage => "Butuh internet sekali untuk mengambil data stage. Coba lagi nanti.";
  @override
  String butuhTotal(String n) => "Butuh $n";
  @override
  String get cadanganDipulihkan => "✓ Cadangan dipulihkan";
  @override
  String get cadanganPulihkan => "Pulihkan cadangan";
  @override
  String get cadanganPulihkanIsi => "Data sekarang diganti dengan isi file cadangan (file backup config lama hanya mengganti event & aktivitas). Masih bisa dibatalkan lewat tombol BATALKAN sesaat setelahnya.";
  @override
  String get cadanganPulihkanSub => "Untuk pindah HP atau setelah install ulang. File backup config lama juga bisa.";
  @override
  String get cadanganPulihkanTanya => "Pulihkan cadangan?";
  @override
  String get cadanganSimpan => "Simpan cadangan";
  @override
  String get cadanganSimpanSub => "Semua data ke satu file: karakter, stok, event, tabungan, riwayat, pengaturan";
  @override
  String get cadanganTidakDikenali => "❌ File ini bukan file cadangan.";
  @override
  String get cariItemStok => "Cari item…";
  @override
  String get cariMaterial => "Cari material, misal \"starlit\"";
  @override
  String get catatanFarming => "Run farming memakai perkiraan drop, jadi angkanya bisa sedikit berbeda dari game.";
  @override
  String get cekHasilStage => "Isi berapa koin yang didapat per run.";
  @override
  String get cekNamaEvent => "Isi nama event.";
  @override
  String get cekNamaKoin => "Setiap koin perlu nama.";
  @override
  String get cekNamaStage => "Setiap stage perlu nama.";
  @override
  String get cekTargetKoin => "Isi target koin (lebih dari 0).";
  @override
  String get cobaLagi => "Coba lagi";
  @override
  String get cobaNotif => "Coba notifikasi";
  @override
  String get cobaNotifPenjelasan => "Kirim satu notifikasi sekarang untuk memastikan semuanya jalan.";
  @override
  String configDiimport(int r, int a) => "✅ Config di-import: $r resource, $a aktivitas.";
  @override
  String get contohNamaEvent => "misal: Event Shop 4.0";
  @override
  String get contohNamaStage => "misal: Stage 12";
  @override
  String get dataKarakterTidakDikenali => "❌ Data karakter tidak dikenali.";
  @override
  String get dataLamaRusak => "Data lama tidak bisa dibaca, mulai dari awal. Data lama tetap tersimpan di HP.";
  @override
  String get dibatalkan => "Dibatalkan";
  @override
  String dibuatSebelumAkhir(int n) => "Dibuat $n hari sebelum patch berakhir, karena shop event biasanya tutup lebih awal. Cek di game kalau ragu.";
  @override
  String digantiTabungan(String m, String stage, int energi, String drop) => "Diganti jadi tabungan $m, farm di $stage ($energi ⚡, $drop per run).";
  @override
  String get dilacak => "Dilacak";
  @override
  String get dilewati => "dilewati";
  @override
  String get elementDiPencarian => "Pneuma In-Depth · gratis 2x/hari, 9 per run";
  @override
  String get energi => "Energi";
  @override
  String get energiDipakaiLabel => "energi\ndipakai";
  @override
  String energiDirencanakan(String dipakai, String total) => "$dipakai / $total energi direncanakan";
  @override
  String get energiPerHari => "Energi per hari";
  @override
  String get energiPerHariBantu => "Lihat batas aktivitas harian di game (misal 230)";
  @override
  String get energiPerRun => "Energi / run";
  @override
  String get energiPerRunPanjang => "Energi per run";
  @override
  String energiSisa(String sisa) => "Sisa $sisa";
  @override
  String get energiTambahanIsi => "Misalnya dari item penambah energi. Daftar tugas langsung menyesuaikan.";
  @override
  String get energiTambahanJudul => "Energi tambahan hari ini";
  @override
  String energiTermasukEkstra(int ekstra, String sisa) => "Termasuk +$ekstra energi ekstra · sisa $sisa";
  @override
  String get event => "Event";
  @override
  String get eventBaru => "Event baru";
  @override
  String get eventLimited => "Event limited";
  @override
  String get eventPunyaTanggal => "Event (punya tanggal berakhir)";
  @override
  String eventSudahBerakhir(int n) => "Event yang sudah berakhir ($n)";
  @override
  String get eventTarget => "Event & target";
  @override
  String get farmDi => "Farm di";
  @override
  String get fileBukanPlanner => "❌ File bukan hasil planner Kornblume.";
  @override
  String get gagalImport => "❌ Gagal import: format file tidak dikenali.";
  @override
  String get gameTidakDitemukan => "Reverse: 1999 (Play Store) tidak ditemukan. Buka game secara manual, pemandu tetap menyala.";
  @override
  String get gratis => "gratis";
  @override
  String get gratisLabel => "Gratis";
  @override
  String get grupEvent => "Event";
  @override
  String get grupKarakter => "Karakter";
  @override
  String get grupPribadi => "Pribadi";
  @override
  String get hapus => "Hapus";
  @override
  String hapusEnergiEkstra(int n) => "Hapus energi ekstra ($n)";
  @override
  String get hapusEvent => "Hapus event";
  @override
  String get hapusPrioritas => "Hapus prioritas";
  @override
  String get hariAktif30 => "hari aktif\n30 hari";
  @override
  String hariGame(String hari, String tanggal, String iso) => "Hari game: $hari, $tanggal · $iso";
  @override
  String get hariIniKecil => "hari ini";
  @override
  String hariLagi(int n) => "±$n hari lagi";
  @override
  String get hariTerakhir => "Hari terakhir!";
  @override
  String get hariTerakhirEvent => "Hari terakhir event";
  @override
  String hariTerakhirTanggal(String t) => "Hari terakhir: $t";
  @override
  String hasilAngka(String n) => "Hasil: $n";
  @override
  String get hasilPerRun => "Hasil per run";
  @override
  String get hintTambah => "misal 5 (atau -5)";
  @override
  String get hintTotal => "jumlah total di game";
  @override
  String get hitungButuhHp => "Hitung ulang hanya tersedia di HP (Android).";
  @override
  String get hitungButuhInternet => "Web planner tidak bisa dimuat. Periksa internet lalu coba lagi.";
  @override
  String hitungGagalPesan(String pesan) => "Gagal menghitung ulang: $pesan";
  @override
  String get hitungKelamaan => "Hitung ulang terlalu lama. Coba lagi.";
  @override
  String hitungSebagianGagal(int n) => "$n karakter gagal dihitung.";
  @override
  String hitungSelesai(int n) => "✓ Rencana $n karakter diperbarui.";
  @override
  String get hitungTidakAdaKarakter => "Belum ada karakter untuk dihitung ulang.";
  @override
  String get hitungUlangJudul => "Hitung ulang";
  @override
  String get hitungUlangSub => "Rencana karakter dihitung ulang (GLPK) memakai stok sekarang";
  @override
  String hpKamu(String m) => "HP kamu: $m";
  @override
  String get ikutiServer => "Ikuti server Global (otomatis)";
  @override
  String ikutiServerSub(String jam) => "Reset harian Reverse: 1999 Global jam 05:00 UTC-5, yaitu $jam:00 di zona waktu HP ini. Kalau kamu pindah zona waktu, ikut menyesuaikan.";
  @override
  String get importFileCadangan => "Cadangan kalau tidak ada internet. Cara utama: tab Planner.";
  @override
  String get importFileJson => "Import dari file JSON";
  @override
  String get iniFileCadangan => "Ini file cadangan lengkap. Pakai \"Pulihkan cadangan lengkap\".";
  @override
  String get isiBubbleLabel => "Isi bubble saat diketuk";
  @override
  String get isiDaftar => "Daftar";
  @override
  String get isiDaftarSub => "Semua tugas yang belum selesai, bisa di-scroll. Tugas berikutnya disorot.";
  @override
  String get isiSatu => "Satu per satu";
  @override
  String get isiSatuSub => "Satu tugas dengan tombol ✓ Selesai, supaya fokus.";
  @override
  String get isiStokItem => "Isi stok item";
  @override
  String get isiStokItemSub => "Salin jumlah item dari game, rencana bisa dihitung ulang";
  @override
  String get izinBubbleGagal => "Bubble belum diizinkan, sementara pakai notifikasi.";
  @override
  String get izinBubbleIsi => "Bubble tampil di atas game supaya kamu bisa mencentang tugas tanpa keluar dari game.\n\nHP akan membuka pengaturan \"Tampil di atas aplikasi lain\". Nyalakan untuk app ini, lalu kembali.";
  @override
  String get izinBubbleJudul => "Izinkan bubble melayang?";
  @override
  String get izinBubbleNanti => "Izin bubble akan diminta saat kamu menekan ▶ Main.";
  @override
  String get izinNotifDitolak => "Izin notifikasi belum diberikan. Izinkan di pengaturan HP untuk memakai fitur ini.";
  @override
  String get izinkan => "Izinkan";
  @override
  String get jadikanPrioritas => "⭐ Jadikan prioritas";
  @override
  String get jadwalBawaan => "Memakai jadwal bawaan app";
  @override
  String get jadwalDiperbarui => "✓ Jadwal patch diperbarui";
  @override
  String get jadwalGagal => "Tidak bisa terhubung. Jadwal yang tersimpan tetap dipakai.";
  @override
  String get jadwalPatch => "Jadwal patch";
  @override
  String get jadwalPenjelasan => "Diambil otomatis dari web planner, yang setiap hari mencocokkan jadwal dengan pengumuman resmi Reverse: 1999 di Steam. \"Resmi\" = sudah ada di pengumuman, \"perkiraan\" = dihitung dari pola 42 hari per patch. Event yang sudah kamu buat tidak berubah tanggalnya.";
  @override
  String jadwalWaktu(String waktu) => "Diperbarui $waktu";
  @override
  String get jamResetHarian => "Jam reset harian";
  @override
  String get jamTugasBerganti => "Jam tugas harian berganti, sesuai jam di HP kamu";
  @override
  String get jenisKoinLain => "Jenis koin lain";
  @override
  String get jumlahLain => "Jumlah lain";
  @override
  String jumlahTugas(int n) => "$n tugas";
  @override
  String get kanalPemandu => "Pemandu main";
  @override
  String get kanalPengingat => "Pengingat";
  @override
  String get karakter => "Karakter";
  @override
  String get karakterDidahulukan => "Karakter didahulukan";
  @override
  String karakterDitambahkan(String nama) => "✓ $nama ditambahkan";
  @override
  String get karakterDuluSub => "Setelah event, sisa energi untuk karakter dulu, baru target pribadi.";
  @override
  String karakterJumlah(int n) => "Karakter ($n)";
  @override
  String karakterN(String n) => "karakter $n";
  @override
  String karakterPlusTabungan(String k, String t) => "Karakter $k + tabungan $t";
  @override
  String karakterSudahMengejar(String n, String m) => "Karakter sudah mengejar $n $m. Isi tabungan 0 kalau aktivitas ini dulu dibuat untuk karakter yang sama.";
  @override
  String get karakterTidakDikenali => "❌ Data karakter tidak dikenali.";
  @override
  String get kelompokFarming => "Material farming & bahan crafting";
  @override
  String get kelompokStage => "Dari stage Resource & Insight";
  @override
  String ketKarakterPlus(String n) => "Karakter $n + ";
  @override
  String ketMaterialBersama(String angka, String karakter, String pribadi) => "$angka · karakter $karakter + pribadi $pribadi";
  @override
  String ketTabunganStage(String n, String stage, int energi) => "tabungan $n · $stage ($energi ⚡)";
  @override
  String get kirimTes => "Kirim tes";
  @override
  String get koinDikumpulkan => "Koin yang dikumpulkan";
  @override
  String koinKePerRun(int n) => "Koin $n per run";
  @override
  String get konversiPenjelasan => "Pakai data stage resmi: energi & drop otomatis, ada icon, dan stoknya digabung dengan karakter supaya energi tidak terhitung dua kali.";
  @override
  String get kosongBebas => "kosong = bebas";
  @override
  String get kosongIsi => "Tambah karakter, event, atau target di tab Kelola. Event lama bisa dipakai lagi: Kelola → Event limited → Pakai lagi.";
  @override
  String get kosongJudul => "Belum ada tugas hari ini";
  @override
  String get kosongkanDilacak => "Kosongkan / 0 kalau cuma mau dilacak";
  @override
  String get kosongkanTanpaBatas => "Kosongkan kalau tidak ada batas";
  @override
  String kurungHariLagi(int n) => " ($n hari lagi)";
  @override
  String get kurungSudahLewat => " (sudah lewat)";
  @override
  String get lainnya => "Lainnya";
  @override
  String lainnyaJumlah(int n) => "+$n lainnya";
  @override
  String get lainnyaTambahAktivitas => "Sekarang tambahkan cara mendapatkannya (stage & energi).";
  @override
  String langkahUntuk(String m) => "Langkah untuk $m";
  @override
  String get lanjutan => "Lanjutan";
  @override
  String get levelMax => "Level akun sudah max?";
  @override
  String get lewatiHariIni => "Lewati hari ini";
  @override
  String get lihatUbah => "Lihat & ubah";
  @override
  String get mainDiHp => "Main di HP";
  @override
  String get mainDiHpSub => "Buka Reverse: 1999 + bubble / notifikasi pemandu";
  @override
  String get mainDiPc => "Main di PC";
  @override
  String get mainDiPcSub => "Checklist besar di HP, layar tetap menyala";
  @override
  String get mainJudul => "Mau main di mana?";
  @override
  String get mainPenjelasan => "Centang tugas tanpa bolak-balik ke app.";
  @override
  String get maksRunHari => "Maks run/hari";
  @override
  String get maksRunPerHari => "Maks run per hari";
  @override
  String maksXPerHari(int n) => " · maks ${n}x/hari";
  @override
  String get material => "Material";
  @override
  String get materialJugaKarakter => "\n⚠️ material ini juga dikejar karakter";
  @override
  String get mauDitabung => "Mau ditabung";
  @override
  String get mauKejarApa => "Mau kejar apa?";
  @override
  String get menuBatalkanSemua => "Batalkan semua centang hari ini";
  @override
  String get menuPengaturan => "Pengaturan";
  @override
  String get menuRiwayat => "Riwayat";
  @override
  String mingguIni(int n) => "Minggu ini: $n dari 7 hari";
  @override
  String get modeAturTotal => "Atur total";
  @override
  String get modeBubble => "Bubble";
  @override
  String get modeBubbleSub => "Bubble kecil melayang di atas game. Ketuk untuk mencentang tugas.";
  @override
  String get modeNotifDipilih => "Pemandu memakai notifikasi. Bisa diganti di Pengaturan → Notifikasi.";
  @override
  String get modeNotifSub => "Tugas tampil di notifikasi dengan tombol ✓ Selesai dan Lewati.";
  @override
  String get modePcJudul => "Main di PC";
  @override
  String get modePcPetunjuk => "Layar HP tetap menyala selama layar ini terbuka. Ketuk tugas untuk mencentang, tahan untuk atur jumlah run.";
  @override
  String modePcProgres(int n, int total) => "$n dari $total tugas selesai";
  @override
  String modePcSudahSelesai(int n) => "Sudah selesai ($n)";
  @override
  String get modePemanduLabel => "Pemandu saat ▶ Main";
  @override
  String get modeTambah => "+ Tambah";
  @override
  String get muatUlang => "Muat ulang";
  @override
  String nAktivitasStandar(int n) => "$n aktivitas punya versi standar";
  @override
  List<String> get namaBulan => const ["Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"];
  @override
  List<String> get namaBulanPendek => const ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"];
  @override
  String get namaContohKoin => "Nama (misal: Koin Event)";
  @override
  String get namaContohStage => "Nama (misal: Stage Event 12)";
  @override
  String get namaEvent => "Nama event";
  @override
  List<String> get namaHari => const ["Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu", "Minggu"];
  @override
  List<String> get namaHariPendek => const ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];
  @override
  String get namaKoin => "Nama koin";
  @override
  String namaPerRun(String nama) => "$nama per run";
  @override
  String get namaResmiPneuma => "→ nama resmi: Thoughts in Entirety / Thought Element";
  @override
  String get namaStage => "Nama stage";
  @override
  String get nanti => "Nanti";
  @override
  String get navHariIni => "Hari Ini";
  @override
  String get navKelola => "Kelola";
  @override
  String get navPlanner => "Planner";
  @override
  String get navProgress => "Progress";
  @override
  String get nolGratis => "0 = gratis";
  @override
  String get nolGratisPneuma => "0 = gratis (misal Pneuma In-Depth)";
  @override
  String get notifHanyaAndroid => "Notifikasi hanya tersedia di Android.";
  @override
  String get notifikasi => "Notifikasi";
  @override
  String get obBisaDiubah => "Semua bisa diubah nanti di Pengaturan.";
  @override
  String get obDataLama => "✓ Data lama kamu sudah dipindahkan";
  @override
  String get obEnergi => "1. Energi harian";
  @override
  String get obHalo => "Halo, Timekeeper 👋";
  @override
  String get obIntro => "Dua pertanyaan singkat, setelah itu app yang mengatur rencana harianmu.";
  @override
  String get obMulai => "Mulai";
  @override
  String get obReset => "2. Jam reset harian";
  @override
  String get pakaiLagi => "Pakai lagi";
  @override
  String get pakaiNotifSaja => "Pakai notifikasi saja";
  @override
  String get palingEfisien => "  ★ paling efisien";
  @override
  String get panduanBaterai => "Panduan baterai";
  @override
  String get pasang => "Pasang";
  @override
  String patchBerakhir(int phase, int n) => "Phase $phase · patch berakhir $n hari lagi";
  @override
  String patchKePhase2(String tanggal, int n) => "Phase 1 · Phase 2 mulai $tanggal ($n hari lagi)";
  @override
  String patchVersi(String versi, String mulai, String akhir) => "Versi $versi · $mulai – $akhir";
  @override
  String get pemanduAktifJudul => "Pemandu menyala";
  @override
  String get pemanduBeresIsi => "Mantap! Sampai besok.";
  @override
  String get pemanduBeresJudul => "Semua tugas hari ini beres ✓";
  @override
  String get pemanduHanyaAndroid => "Notifikasi pemandu hanya tersedia di Android.";
  @override
  String get pemanduNyalaPc => "Pemandu menyala. Cek notifikasi di HP sambil main di PC.";
  @override
  String get pemanduNyalaPcBubble => "Pemandu menyala. Bubble muncul begitu kamu keluar dari app.";
  @override
  String get pemanduPetunjuk => "Tekan ✓ Selesai atau Lewati di notifikasi.";
  @override
  String get pemanduPetunjukBubble => "Ketuk bubble di atas game untuk mencentang.";
  @override
  String pemanduSekarang(String t) => "Sekarang: $t";
  @override
  String pemanduSisaDilewati(int n) => "$n tugas dilewati";
  @override
  String get pemanduSisaDilewatiIsi => "Sisa tugas sudah dilewati semua.";
  @override
  String get pemanduTombolBerhenti => "Berhenti";
  @override
  String get pemanduTombolLewati => "Lewati";
  @override
  String get pemanduTombolSelesai => "✓ Selesai";
  @override
  String get pemanduTombolUlang => "Ulangi yang dilewati";
  @override
  String pemanduUrutan(int n, int total) => "Tugas $n dari $total";
  @override
  String get pembagianEnergi => "Pembagian energi";
  @override
  String pengaturanSub(int energi, int jam) => "$energi energi/hari · reset jam $jam:00";
  @override
  String pengingatEventIsi(String kurang) => "Masih kurang $kurang koin.";
  @override
  String get pengingatEventLabel => "Pengingat event";
  @override
  String pengingatEventSisa(String nama, int n) => "$nama berakhir $n hari lagi";
  @override
  String get pengingatEventSub => "Tiap hari mulai H-4 sampai hari terakhir, berhenti kalau target tercapai";
  @override
  String pengingatEventTerakhir(String nama) => "Hari terakhir: $nama";
  @override
  String pengingatResetIsiN(int n) => "Masih ada $n tugas hari ini.";
  @override
  String get pengingatResetIsiUmum => "Jangan lupa tugas harian sebelum reset.";
  @override
  String get pengingatResetJudul => "⏰ Reset 2 jam lagi";
  @override
  String get pengingatResetLabel => "Pengingat sebelum reset";
  @override
  String pengingatResetSub(String jam) => "Jam $jam, hanya kalau masih ada tugas";
  @override
  String perRunKategori(int energi, String drop, String kategori) => "$energi ⚡ · $drop per run · $kategori";
  @override
  String get perbaruiDiPlanner => "Perbarui rencana di Planner";
  @override
  String get perbaruiSekarang => "Perbarui sekarang";
  @override
  String peringatanTakCukup(String nama, String butuh, String ada) => "$nama: butuh ±$butuh energi lagi, sedangkan sampai deadline cuma ada ±$ada. Coba aktifkan All-in atau turunkan target.";
  @override
  String get perkiraan => "perkiraan";
  @override
  String get perkiraanKurung => " (perkiraan)";
  @override
  String perkiraanRun(int run, String energi) => "±$run run · ±$energi energi";
  @override
  String perluTambahUlang(String nama) => "Tambahkan ulang dari Planner sekali supaya bisa dihitung ulang: $nama.";
  @override
  String persenSisaEnergi(int p, String n) => "$p% · sisa ±$n energi";
  @override
  String get pilihEvent => "Koin event";
  @override
  String get pilihFile => "Pilih file";
  @override
  String get pilihKarakter => "Karakter";
  @override
  String get pilihKarakterSub => "Hitung kebutuhannya di tab Planner, lalu Tambahkan ke Planner";
  @override
  String get pilihKarakterSubFile => "Import file JSON dari web planner";
  @override
  String get pilihLainnya => "Lainnya";
  @override
  String get pilihLainnyaSub => "Isi sendiri: nama, target, dan cara mendapatkannya";
  @override
  String get pilihMaterial => "Material";
  @override
  String get pilihMaterialSub => "Cari material (termasuk Thoughts in Entirety), stage dipilih otomatis";
  @override
  String get plannerDiKomputer => "Di komputer, buka alamat ini di browser, tekan \"Simpan JSON…\", lalu import filenya:";
  @override
  String get plannerGagalIsi => "Cek koneksi internet. Tugas harian tetap bisa dipakai tanpa internet.";
  @override
  String get plannerGagalJudul => "Planner tidak bisa dibuka";
  @override
  String get plannerHanyaHp => "Planner di dalam app hanya tersedia di HP";
  @override
  String get plannerKarakter => "Planner Karakter";
  @override
  String get plannerTidakTerbaca => "❌ Data dari planner tidak bisa dibaca.";
  @override
  String get pneumaDiPencarian => "Pneuma Analysis · In-Depth gratis + VII";
  @override
  String get pneumaPenjelasan => "• In-Depth: gratis, 2x/hari → 5 Thoughts in Entirety + 9 Thought Element\n• VII: 25 energi → 2 Thoughts in Entirety\n\nYang gratis dihitung dulu, VII hanya untuk kekurangannya.";
  @override
  String get pneumaSub => "In-Depth (gratis 2x) + VII (25 ⚡) untuk Thoughts in Entirety";
  @override
  String progresBerakhirLagi(String progres, int n) => "$progres · berakhir $n hari lagi";
  @override
  String progresBerakhirTanggal(String progres, String tanggal) => "$progres · berakhir $tanggal";
  @override
  String get pulihkanConfig => "Pulihkan config dari file";
  @override
  String get pulihkanConfigSub => "Mengganti event, target & aktivitas (bisa dibatalkan)";
  @override
  String rencanaDiperbarui(String nama) => "✓ Rencana $nama diperbarui";
  @override
  String get reset => "Reset";
  @override
  String get resetSemua => "Reset semua progress";
  @override
  String get resetSemuaIsi => "Semua stok jadi 0, progress karakter dan riwayat dihapus. Masih bisa dibatalkan lewat tombol BATALKAN sesaat setelahnya.";
  @override
  String get resetSemuaSub => "Stok jadi 0, progress karakter & riwayat dihapus. Event, aktivitas & karakter tetap ada.";
  @override
  String get resetSemuaTanya => "Reset semua progress?";
  @override
  String get resmi => "resmi";
  @override
  String get resourceKosong => "Belum ada. Tambahkan misalnya \"Koin Event\" dengan tanggal berakhir, lalu buat aktivitas yang menghasilkannya di menu Aktivitas.";
  @override
  String ringkasEvent(int koin, int stage, String tanggal) => "$koin koin · $stage stage · berakhir $tanggal";
  @override
  String runDariTotal(int a, int b) => "$a/$b run";
  @override
  String runsBerapa(int n) => "Berapa run yang kamu kerjakan? (rencana: $n)";
  @override
  String get runsUbahDikerjakan => "Ubah jumlah run yang sudah dikerjakan";
  @override
  String get salinDariSebelumnya => "Salin dari event sebelumnya";
  @override
  String get sedangDikejar => "Yang sedang dikejar";
  @override
  String get seksiEvent => "Event";
  @override
  String get seksiGratis => "Rutin harian (gratis)";
  @override
  String get seksiKarakter => "Karakter";
  @override
  String get seksiTarget => "Target pribadi";
  @override
  String get seksiWilderness => "Wilderness";
  @override
  String selesaiJumlah(int n) => "Selesai ($n)";
  @override
  String get selesaiPenjelasan => "Kembali ke daftar sendiri kalau stoknya berkurang lagi";
  @override
  String get selesaiPesta => "selesai 🎉";
  @override
  String selesaiSemua(int n) => "Selesai semua ($n)";
  @override
  String get sembunyikan => "Sembunyikan";
  @override
  String get semuaItemStok => "Semua item & stok";
  @override
  String get semuaItemStokSub => "Daftar mentah semua yang dilacak app";
  @override
  String get semuaStageSelesai => "Semua stage selesai 🎉";
  @override
  String get semuaSudahDiubah => "Semua sudah diubah ✓";
  @override
  String get siapUpgrade => "Material lengkap, siap di-upgrade di game ✓";
  @override
  String get simpan => "Simpan";
  @override
  String get simpanConfig => "Simpan config";
  @override
  String get simpanEvent => "Simpan event";
  @override
  String sisaEnergi(String n) => "sisa ±$n energi";
  @override
  String snackDibatalkan(String nama) => "$nama dibatalkan";
  @override
  String snackDihapus(String nama) => "$nama dihapus";
  @override
  String snackDilewati(String nama) => "$nama dilewati hari ini";
  @override
  String snackDisimpan(String nama) => "$nama disimpan";
  @override
  String snackDitambahkan(String nama) => "$nama ditambahkan";
  @override
  String get snackEnergiKurang => "Energi ekstra dikurangi";
  @override
  String snackEnergiTambah(int n) => "+$n energi untuk hari ini";
  @override
  String get snackNamaPneuma => "Nama Pneuma diubah ke nama resmi";
  @override
  String get snackPneumaDipasang => "Pneuma Analysis dipasang";
  @override
  String get snackResetSemua => "Semua progress direset";
  @override
  String snackRun(String nama, int n) => "✓ $nama · $n run";
  @override
  String get snackSemuaDibatalkan => "Semua centang hari ini dibatalkan";
  @override
  String snackTabunganDihapus(String m) => "Tabungan $m dihapus";
  @override
  String snackTabunganDisimpan(String m) => "Tabungan $m disimpan";
  @override
  String snackTugasSelesai(int n) => "✓ $n tugas ditandai selesai";
  @override
  String get stageDifarm => "Stage yang di-farm";
  @override
  String get stageLain => "Stage lain";
  @override
  String get status => "Status";
  @override
  String get statusBaterai => "Tanpa batasan baterai";
  @override
  String get statusBubble => "Izin bubble (tampil di atas app lain)";
  @override
  String get statusNotif => "Izin notifikasi";
  @override
  String get stokBerubahIsi => "Hitung ulang rencana karakter dengan stok terbaru? Stage yang tidak perlu lagi akan hilang.";
  @override
  String get stokBerubahJudul => "Stok berubah";
  @override
  String get stokCukup => "Stok sudah cukup, tidak perlu farm.";
  @override
  String get stokDiGame => "Stok sekarang di game";
  @override
  String get stokItemJudul => "Stok item";
  @override
  String get stokItemKosong => "Belum ada item. Tambahkan karakter atau target dulu.";
  @override
  String get stokItemPetunjuk => "Ketuk angka untuk mengisi stok sesuai game. Stok dipakai bersama semua karakter & target.";
  @override
  String stokLabel(String n) => "Stok $n";
  @override
  String stokSekarang(String stok) => "Sekarang $stok";
  @override
  String get stokSekarangLabel => "Stok sekarang";
  @override
  String stokSekarangTarget(String stok, String target) => "Sekarang $stok / $target";
  @override
  String get subEventBerakhir => "Event · sudah berakhir";
  @override
  String get subEventHariTerakhir => "Event · hari terakhir!";
  @override
  String subEventSisa(int n) => "Event · berakhir $n hari lagi";
  @override
  String get subRutinGratis => "Rutin harian · gratis";
  @override
  String subTabungan(String m) => "Tabungan · $m";
  @override
  String get subWilderness => "Wilderness · gratis";
  @override
  String get sudahBerakhir => "sudah berakhir";
  @override
  String sudahBerakhirJumlah(int n) => "Sudah berakhir ($n)";
  @override
  String sudahDikejar(String isi) => "Sudah dikejar: $isi. Tabungan ini ditambahkan di atasnya.";
  @override
  String get tabungan => "Tabungan";
  @override
  String get tabunganDiAtas => "Tabungan (di atas kebutuhan karakter)";
  @override
  String tabunganJumlah(int n) => "$n material ditabung";
  @override
  String get tabunganKosong => "Belum ada tabungan. Tap Tambah, lalu pilih material.";
  @override
  String get tabunganKosongSub => "Material di luar kebutuhan karakter, stage dipilih otomatis";
  @override
  String tabunganLainN(String n) => "tabungan lain $n";
  @override
  String get tabunganMaterial => "Tabungan material";
  @override
  String get tabunganMaterialSub => "Pilih material, stage terbaik dipilih otomatis (data web)";
  @override
  String get tabunganPenjelasan => "Kumpulkan material di luar kebutuhan karakter, misal untuk karakter yang belum rilis. Stoknya sama dengan stok karakter, jadi tidak ada yang dihitung dua kali.";
  @override
  String get tambah => "Tambah";
  @override
  String get tambahAktivitas => "Tambah aktivitas";
  @override
  String get tambahEvent => "Tambah event";
  @override
  String get tambahEventManual => "Nama, stage, target — tanggal bisa dipilih";
  @override
  String tambahEventOtomatis(String versi) => "Tanggal berakhir terisi otomatis dari jadwal patch $versi";
  @override
  String get tambahTarget => "Tambah target";
  @override
  String get tambahkan => "Tambahkan";
  @override
  String get tanggalLain => "Tanggal lain";
  @override
  String tanyaSisaN(int n) => "Masih ada $n tugas yang belum dicentang.";
  @override
  String get tanyaSudahSemua => "Sudah dikerjakan semua?";
  @override
  String get tapUntukStok => "Tap angka mana pun untuk menambah atau mengoreksi stok.";
  @override
  String get target => "Target";
  @override
  String get targetAktivitas => "Target & aktivitas";
  @override
  String get targetDuluSub => "Setelah event, sisa energi untuk target pribadi dulu, baru karakter.";
  @override
  String get targetElement => "Target Thought Element (opsional)";
  @override
  String get targetElementBantu => "Hanya dari In-Depth (gratis), 0 = cukup dilacak";
  @override
  String get targetPribadi => "Target pribadi";
  @override
  String get targetPribadiLabel => "Target pribadi";
  @override
  String get targetStok => "Target & stok";
  @override
  String targetStokSub(int n) => "$n target pribadi · semua resource";
  @override
  String get targetTercapai => "Target tercapai ✓";
  @override
  String get targetThoughts => "Target Thoughts in Entirety";
  @override
  String get tersimpan => "Tersimpan";
  @override
  String get tesIsi => "Notifikasi Reverse 1999 Planner sudah jalan.";
  @override
  String get tesJudul => "Tes berhasil ✓";
  @override
  String get tipsShopTutup => "Tips: shop event sering tutup 2–3 hari sebelum patch berakhir.";
  @override
  String get titikPerkiraan => " · perkiraan";
  @override
  String titikStok(String n) => " · stok $n";
  @override
  String get tombolBelumLanjut => "Belum, lanjut main";
  @override
  String get tombolEnergi => "Energi";
  @override
  String get tombolMain => "Main";
  @override
  String get tombolSelesaiMain => "Selesai main";
  @override
  String get tombolYaSemua => "Ya, centang semua";
  @override
  String tugasBaruJam(String jam) => "Tugas baru muncul jam $jam";
  @override
  String tugasBergantiJam(String jam) => "Tugas harian berganti jam $jam.";
  @override
  String get tugasSelesaiLabel => "tugas\nselesai";
  @override
  String get tutup => "Tutup";
  @override
  String get ubah => "Ubah";
  @override
  String get ubahAktivitas => "Ubah aktivitas";
  @override
  String get ubahEvent => "Ubah event";
  @override
  String get update => "Update";
  @override
  String get updateRencanaIsi => "Rencana lama diganti hasil hitungan baru.\n\n• Stok material yang sudah terkumpul tetap aman\n• Centang hari ini tetap terhitung";
  @override
  String updateRencanaJudul(String nama) => "Update rencana $nama?";
  @override
  String xPerHari(int n) => " · ${n}x/hari";
  @override
  String get ya240 => "Ya (240)";
  @override
  String get zonaBahaya => "Zona bahaya";
}

class TeksEn extends Teks {
  const TeksEn();

  @override
  String get kode => "en";

  @override
  String get pemisahRibuan => ",";

  @override
  String akhirPatch(String versi) => "End of patch $versi";
  @override
  String get akhirPhase1 => "End of phase 1";
  @override
  String get aktivitas => "Activities";
  @override
  String get aktivitasCustom => "Custom activity";
  @override
  String get aktivitasCustomSub => "Fill in yourself, for uncommon ones";
  @override
  String get aktivitasPrioritasInfo => "Drag ☰ to change priority (used when energy runs short). Events always come first by end date.";
  @override
  String aktivitasSub(int n) => "$n activities (event stages, Pneuma, etc.)";
  @override
  String get allInKejar => "All-in (as fast as possible)";
  @override
  String get allInMati => "Off = spread evenly until the last day";
  @override
  String get allInMatiTanggal => "Off = spread evenly until the end date";
  @override
  String get ambilDataStage => "Fetching stage data from the web…";
  @override
  String get ambilWilderness => "Collect Wilderness";
  @override
  String get atur => "Set up";
  @override
  String get backupConfig => "Back up config";
  @override
  String get backupConfigSub => "Save events, goals & activities to a file";
  @override
  String get bahanCrafting => "Crafting ingredient";
  @override
  String get bahasa => "Language / Bahasa";
  @override
  String get bahasaOtomatis => "Auto";
  @override
  String get bahasaOtomatisSub => "Auto = follows your phone language.";
  @override
  String get batal => "Cancel";
  @override
  String get batalkan => "UNDO";
  @override
  String get bateraiAman => "Notifications are safe from battery saver";
  @override
  String get bateraiBelumAman => "Notifications may be late or missing. Set it up now";
  @override
  List<String> get bateraiLangkahHuawei => const ["Open Autostart (App launch) → turn off \"Manage automatically\" for this app.", "In the window that appears, turn on all three options (auto-launch, secondary launch, run in background)."];
  @override
  List<String> get bateraiLangkahLain => const ["Open app info → Battery → choose \"Unrestricted\".", "Make sure this app's notifications are turned on."];
  @override
  List<String> get bateraiLangkahOppo => const ["Open app info → Battery usage → allow \"Background activity\".", "Turn on \"Auto launch\" (use the Open Autostart button).", "Open recent apps and lock this app."];
  @override
  List<String> get bateraiLangkahSamsung => const ["Open app info → Battery → choose \"Unrestricted\".", "Settings → Device care → Battery → Background usage limits: make sure this app is not in \"Sleeping apps\"."];
  @override
  List<String> get bateraiLangkahTranssion => const ["Open Autostart (Phone Master) → allow this app.", "Open app info → Battery → choose no restrictions."];
  @override
  List<String> get bateraiLangkahVivo => const ["Settings → Battery → High background power consumption → allow this app.", "Turn on \"Autostart\" (use the Open Autostart button)."];
  @override
  List<String> get bateraiLangkahXiaomi => const ["Open app info → Battery saver → choose \"No restrictions\".", "In the same app info, turn on \"Autostart\".", "Open recent apps, long-press this app's card, then tap the lock icon 🔒 so it isn't cleared.", "If the bubble doesn't appear: app info → Other permissions → allow \"Display pop-up windows while running in the background\"."];
  @override
  String get bateraiPenjelasan => "Some phones stop background apps to save battery, so reminders arrive late or not at all. You only need to set this up once.";
  @override
  String get belum => "Not yet";
  @override
  String get belumAdaDilacak => "Nothing tracked yet. Add from the Manage tab.";
  @override
  String get belumAdaEventTarget => "No events/goals yet. Add one first in \"Events & goals\".";
  @override
  String get belumAdaRiwayat => "No history yet.\nEvery task you check is recorded here.";
  @override
  String get belumAdaTarget => "No goals yet. Tap Add a goal to start.";
  @override
  String get berakhir => "Ends";
  @override
  String berakhirHariLagiTanggal(int n, String t) => "Ends in $n days ($t)";
  @override
  String berakhirTanggal(String t) => "Ended $t";
  @override
  String berakhirTanggalHari(String t, int n) => "ends $t ($n days)";
  @override
  String berakhirTitikDua(String t) => "Ends: $t";
  @override
  String get beresHariIni => "All done today ✓";
  @override
  String get bubbleBukaApp => "Remaining tasks were skipped. Open the app to see them.";
  @override
  String get bubbleKecilkan => "Minimize";
  @override
  String get bubbleNotifIsi => "Tap the bubble to check off tasks.";
  @override
  String get bubbleSelesai => "Done";
  @override
  String bubbleSisaN(int n) => "$n left · tap to check off";
  @override
  String get bukaAutostart => "Open Autostart";
  @override
  String get bukaGame => "Open game";
  @override
  String get bukaInfoApp => "Open app info";
  @override
  String get butuhInternetStage => "Internet is needed once to fetch stage data. Try again later.";
  @override
  String butuhTotal(String n) => "Need $n";
  @override
  String get cadanganDipulihkan => "✓ Backup restored";
  @override
  String get cadanganPulihkan => "Restore backup";
  @override
  String get cadanganPulihkanIsi => "Current data will be replaced with the backup file (old config backup files only replace events & activities). You can still undo it with the UNDO button right after.";
  @override
  String get cadanganPulihkanSub => "For moving phones or after reinstalling. Old config backup files work too.";
  @override
  String get cadanganPulihkanTanya => "Restore backup?";
  @override
  String get cadanganSimpan => "Save backup";
  @override
  String get cadanganSimpanSub => "All data in one file: characters, stock, events, savings, history, settings";
  @override
  String get cadanganTidakDikenali => "❌ This file is not a backup file.";
  @override
  String get cariItemStok => "Search items…";
  @override
  String get cariMaterial => "Search materials, e.g. \"starlit\"";
  @override
  String get catatanFarming => "Farming runs use estimated drop rates, so numbers may differ slightly from the game.";
  @override
  String get cekHasilStage => "Enter how many coins you get per run.";
  @override
  String get cekNamaEvent => "Enter an event name.";
  @override
  String get cekNamaKoin => "Every coin needs a name.";
  @override
  String get cekNamaStage => "Every stage needs a name.";
  @override
  String get cekTargetKoin => "Enter a coin target (more than 0).";
  @override
  String get cobaLagi => "Try again";
  @override
  String get cobaNotif => "Test notification";
  @override
  String get cobaNotifPenjelasan => "Send one notification now to make sure everything works.";
  @override
  String configDiimport(int r, int a) => "✅ Config imported: $r resources, $a activities.";
  @override
  String get contohNamaEvent => "e.g. Event Shop 4.0";
  @override
  String get contohNamaStage => "e.g. Stage 12";
  @override
  String get dataKarakterTidakDikenali => "❌ Character data not recognized.";
  @override
  String get dataLamaRusak => "Old data could not be read, starting fresh. The old data is still kept on the phone.";
  @override
  String get dibatalkan => "Cancelled";
  @override
  String dibuatSebelumAkhir(int n) => "Set $n days before the patch ends, because event shops usually close earlier. Check in game if unsure.";
  @override
  String digantiTabungan(String m, String stage, int energi, String drop) => "Becomes savings for $m, farmed at $stage ($energi ⚡, $drop per run).";
  @override
  String get dilacak => "Tracked";
  @override
  String get dilewati => "skipped";
  @override
  String get elementDiPencarian => "Pneuma In-Depth · free 2x/day, 9 per run";
  @override
  String get energi => "Energy";
  @override
  String get energiDipakaiLabel => "energy\nused";
  @override
  String energiDirencanakan(String dipakai, String total) => "$dipakai / $total energy planned";
  @override
  String get energiPerHari => "Energy per day";
  @override
  String get energiPerHariBantu => "Check the daily activity cap in game (e.g. 230)";
  @override
  String get energiPerRun => "Energy / run";
  @override
  String get energiPerRunPanjang => "Energy per run";
  @override
  String energiSisa(String sisa) => "$sisa left";
  @override
  String get energiTambahanIsi => "For example from energy items. The task list adjusts right away.";
  @override
  String get energiTambahanJudul => "Extra energy today";
  @override
  String energiTermasukEkstra(int ekstra, String sisa) => "Includes +$ekstra extra energy · $sisa left";
  @override
  String get event => "Events";
  @override
  String get eventBaru => "New event";
  @override
  String get eventLimited => "Limited events";
  @override
  String get eventPunyaTanggal => "Event (has an end date)";
  @override
  String eventSudahBerakhir(int n) => "Ended events ($n)";
  @override
  String get eventTarget => "Events & goals";
  @override
  String get farmDi => "Farm at";
  @override
  String get fileBukanPlanner => "❌ This file is not a Kornblume planner result.";
  @override
  String get gagalImport => "❌ Import failed: file format not recognized.";
  @override
  String get gameTidakDitemukan => "Reverse: 1999 (Play Store) not found. Open the game manually, the guide stays on.";
  @override
  String get gratis => "free";
  @override
  String get gratisLabel => "Free";
  @override
  String get grupEvent => "Events";
  @override
  String get grupKarakter => "Characters";
  @override
  String get grupPribadi => "Personal";
  @override
  String get hapus => "Delete";
  @override
  String hapusEnergiEkstra(int n) => "Remove extra energy ($n)";
  @override
  String get hapusEvent => "Delete event";
  @override
  String get hapusPrioritas => "Remove priority";
  @override
  String get hariAktif30 => "active days\n30 days";
  @override
  String hariGame(String hari, String tanggal, String iso) => "Game day: $hari, $tanggal · $iso";
  @override
  String get hariIniKecil => "today";
  @override
  String hariLagi(int n) => "±$n days left";
  @override
  String get hariTerakhir => "Last day!";
  @override
  String get hariTerakhirEvent => "Last day of the event";
  @override
  String hariTerakhirTanggal(String t) => "Last day: $t";
  @override
  String hasilAngka(String n) => "Result: $n";
  @override
  String get hasilPerRun => "Yield per run";
  @override
  String get hintTambah => "e.g. 5 (or -5)";
  @override
  String get hintTotal => "total amount in game";
  @override
  String get hitungButuhHp => "Recalculation is only available on the phone (Android).";
  @override
  String get hitungButuhInternet => "The web planner couldn't load. Check your internet and try again.";
  @override
  String hitungGagalPesan(String pesan) => "Recalculation failed: $pesan";
  @override
  String get hitungKelamaan => "Recalculation took too long. Please try again.";
  @override
  String hitungSebagianGagal(int n) => "$n characters failed.";
  @override
  String hitungSelesai(int n) => "✓ Plans for $n characters updated.";
  @override
  String get hitungTidakAdaKarakter => "No characters to recalculate yet.";
  @override
  String get hitungUlangJudul => "Recalculate";
  @override
  String get hitungUlangSub => "Recalculate character plans (GLPK) using your current stock";
  @override
  String hpKamu(String m) => "Your phone: $m";
  @override
  String get ikutiServer => "Follow the Global server (automatic)";
  @override
  String ikutiServerSub(String jam) => "Reverse: 1999 Global resets daily at 05:00 UTC-5, which is $jam:00 in this phone's time zone. It adjusts if you change time zones.";
  @override
  String get importFileCadangan => "Backup option without internet. Main way: Planner tab.";
  @override
  String get importFileJson => "Import from JSON file";
  @override
  String get iniFileCadangan => "This is a full backup file. Use \"Restore full backup\".";
  @override
  String get isiBubbleLabel => "Bubble content when tapped";
  @override
  String get isiDaftar => "List";
  @override
  String get isiDaftarSub => "All unfinished tasks, scrollable. The next task is highlighted.";
  @override
  String get isiSatu => "One at a time";
  @override
  String get isiSatuSub => "One task with a ✓ Done button, to stay focused.";
  @override
  String get isiStokItem => "Fill in item stock";
  @override
  String get isiStokItemSub => "Copy item amounts from the game, then recalculate the plan";
  @override
  String get izinBubbleGagal => "Bubble not allowed yet, using the notification for now.";
  @override
  String get izinBubbleIsi => "The bubble shows on top of the game so you can check off tasks without leaving it.\n\nYour phone will open the \"Display over other apps\" setting. Turn it on for this app, then come back.";
  @override
  String get izinBubbleJudul => "Allow the floating bubble?";
  @override
  String get izinBubbleNanti => "You'll be asked for bubble permission when you tap ▶ Play.";
  @override
  String get izinNotifDitolak => "Notification permission not granted. Allow it in phone settings to use this feature.";
  @override
  String get izinkan => "Allow";
  @override
  String get jadikanPrioritas => "⭐ Make priority";
  @override
  String get jadwalBawaan => "Using the built-in schedule";
  @override
  String get jadwalDiperbarui => "✓ Patch schedule updated";
  @override
  String get jadwalGagal => "Could not connect. The saved schedule is still used.";
  @override
  String get jadwalPatch => "Patch schedule";
  @override
  String get jadwalPenjelasan => "Fetched automatically from the web planner, which checks the schedule daily against official Reverse: 1999 announcements on Steam. \"Official\" = in an announcement, \"estimate\" = calculated from the 42-day patch pattern. Events you already created keep their dates.";
  @override
  String jadwalWaktu(String waktu) => "Updated $waktu";
  @override
  String get jamResetHarian => "Daily reset time";
  @override
  String get jamTugasBerganti => "When daily tasks reset, in your phone's time";
  @override
  String get jenisKoinLain => "Another coin type";
  @override
  String get jumlahLain => "Other amount";
  @override
  String jumlahTugas(int n) => "$n tasks";
  @override
  String get kanalPemandu => "Play guide";
  @override
  String get kanalPengingat => "Reminders";
  @override
  String get karakter => "Characters";
  @override
  String get karakterDidahulukan => "Characters first";
  @override
  String karakterDitambahkan(String nama) => "✓ $nama added";
  @override
  String get karakterDuluSub => "After events, leftover energy goes to characters first, then personal goals.";
  @override
  String karakterJumlah(int n) => "Characters ($n)";
  @override
  String karakterN(String n) => "characters $n";
  @override
  String karakterPlusTabungan(String k, String t) => "Characters $k + savings $t";
  @override
  String karakterSudahMengejar(String n, String m) => "Characters already target $n $m. Enter 0 savings if this activity was made for the same characters.";
  @override
  String get karakterTidakDikenali => "❌ Character data not recognized.";
  @override
  String get kelompokFarming => "Farming materials & crafting ingredients";
  @override
  String get kelompokStage => "From Resource & Insight stages";
  @override
  String ketKarakterPlus(String n) => "Characters $n + ";
  @override
  String ketMaterialBersama(String angka, String karakter, String pribadi) => "$angka · characters $karakter + personal $pribadi";
  @override
  String ketTabunganStage(String n, String stage, int energi) => "savings $n · $stage ($energi ⚡)";
  @override
  String get kirimTes => "Send test";
  @override
  String get koinDikumpulkan => "Coins to collect";
  @override
  String koinKePerRun(int n) => "Coin $n per run";
  @override
  String get konversiPenjelasan => "Use official stage data: automatic energy & drops, icons, and stock shared with characters so energy isn't counted twice.";
  @override
  String get kosongBebas => "empty = no limit";
  @override
  String get kosongIsi => "Add characters, events or goals in the Manage tab. Past events can be reused: Manage → Limited events → Reuse.";
  @override
  String get kosongJudul => "No tasks today yet";
  @override
  String get kosongkanDilacak => "Leave empty / 0 to only track it";
  @override
  String get kosongkanTanpaBatas => "Leave empty if there is no limit";
  @override
  String kurungHariLagi(int n) => " (in $n days)";
  @override
  String get kurungSudahLewat => " (already passed)";
  @override
  String get lainnya => "Other";
  @override
  String lainnyaJumlah(int n) => "+$n more";
  @override
  String get lainnyaTambahAktivitas => "Now add how to get it (stage & energy).";
  @override
  String langkahUntuk(String m) => "Steps for $m";
  @override
  String get lanjutan => "Advanced";
  @override
  String get levelMax => "Is your account level maxed?";
  @override
  String get lewatiHariIni => "Skip today";
  @override
  String get lihatUbah => "View & convert";
  @override
  String get mainDiHp => "Play on this phone";
  @override
  String get mainDiHpSub => "Opens Reverse: 1999 + guide bubble / notification";
  @override
  String get mainDiPc => "Play on PC";
  @override
  String get mainDiPcSub => "Big checklist on your phone, screen stays on";
  @override
  String get mainJudul => "Where are you playing?";
  @override
  String get mainPenjelasan => "Check off tasks without switching back to the app.";
  @override
  String get maksRunHari => "Max runs/day";
  @override
  String get maksRunPerHari => "Max runs per day";
  @override
  String maksXPerHari(int n) => " · max ${n}x/day";
  @override
  String get material => "Materials";
  @override
  String get materialJugaKarakter => "\n⚠️ characters also need this material";
  @override
  String get mauDitabung => "Amount to save";
  @override
  String get mauKejarApa => "What do you want to chase?";
  @override
  String get menuBatalkanSemua => "Undo all of today's checks";
  @override
  String get menuPengaturan => "Settings";
  @override
  String get menuRiwayat => "History";
  @override
  String mingguIni(int n) => "This week: $n of 7 days";
  @override
  String get modeAturTotal => "Set total";
  @override
  String get modeBubble => "Bubble";
  @override
  String get modeBubbleSub => "A small bubble floats over the game. Tap it to check off tasks.";
  @override
  String get modeNotifDipilih => "The guide will use notifications. You can change this in Settings → Notifications.";
  @override
  String get modeNotifSub => "Tasks show in a notification with ✓ Done and Skip buttons.";
  @override
  String get modePcJudul => "Playing on PC";
  @override
  String get modePcPetunjuk => "Your screen stays on while this is open. Tap a task to check it off, hold to set the number of runs.";
  @override
  String modePcProgres(int n, int total) => "$n of $total tasks done";
  @override
  String modePcSudahSelesai(int n) => "Done ($n)";
  @override
  String get modePemanduLabel => "Guide during ▶ Play";
  @override
  String get modeTambah => "+ Add";
  @override
  String get muatUlang => "Reload";
  @override
  String nAktivitasStandar(int n) => "$n activities have a standard version";
  @override
  List<String> get namaBulan => const ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
  @override
  List<String> get namaBulanPendek => const ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
  @override
  String get namaContohKoin => "Name (e.g. Event Coin)";
  @override
  String get namaContohStage => "Name (e.g. Event Stage 12)";
  @override
  String get namaEvent => "Event name";
  @override
  List<String> get namaHari => const ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
  @override
  List<String> get namaHariPendek => const ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  @override
  String get namaKoin => "Coin name";
  @override
  String namaPerRun(String nama) => "$nama per run";
  @override
  String get namaResmiPneuma => "→ official name: Thoughts in Entirety / Thought Element";
  @override
  String get namaStage => "Stage name";
  @override
  String get nanti => "Later";
  @override
  String get navHariIni => "Today";
  @override
  String get navKelola => "Manage";
  @override
  String get navPlanner => "Planner";
  @override
  String get navProgress => "Progress";
  @override
  String get nolGratis => "0 = free";
  @override
  String get nolGratisPneuma => "0 = free (e.g. Pneuma In-Depth)";
  @override
  String get notifHanyaAndroid => "Notifications are only available on Android.";
  @override
  String get notifikasi => "Notifications";
  @override
  String get obBisaDiubah => "You can change all of this later in Settings.";
  @override
  String get obDataLama => "✓ Your previous data has been moved over";
  @override
  String get obEnergi => "1. Daily energy";
  @override
  String get obHalo => "Hello, Timekeeper 👋";
  @override
  String get obIntro => "Two quick questions, then the app plans your days for you.";
  @override
  String get obMulai => "Start";
  @override
  String get obReset => "2. Daily reset time";
  @override
  String get pakaiLagi => "Reuse";
  @override
  String get pakaiNotifSaja => "Use notification instead";
  @override
  String get palingEfisien => "  ★ most efficient";
  @override
  String get panduanBaterai => "Battery guide";
  @override
  String get pasang => "Add";
  @override
  String patchBerakhir(int phase, int n) => "Phase $phase · patch ends in $n days";
  @override
  String patchKePhase2(String tanggal, int n) => "Phase 1 · Phase 2 starts $tanggal (in $n days)";
  @override
  String patchVersi(String versi, String mulai, String akhir) => "Version $versi · $mulai – $akhir";
  @override
  String get pemanduAktifJudul => "Guide is on";
  @override
  String get pemanduBeresIsi => "Nice work! See you tomorrow.";
  @override
  String get pemanduBeresJudul => "All of today's tasks done ✓";
  @override
  String get pemanduHanyaAndroid => "The guide notification is only available on Android.";
  @override
  String get pemanduNyalaPc => "Guide is on. Check the notification on your phone while playing on PC.";
  @override
  String get pemanduNyalaPcBubble => "Guide is on. The bubble appears as soon as you leave the app.";
  @override
  String get pemanduPetunjuk => "Tap ✓ Done or Skip in the notification.";
  @override
  String get pemanduPetunjukBubble => "Tap the bubble over the game to check off tasks.";
  @override
  String pemanduSekarang(String t) => "Now: $t";
  @override
  String pemanduSisaDilewati(int n) => "$n tasks skipped";
  @override
  String get pemanduSisaDilewatiIsi => "All remaining tasks were skipped.";
  @override
  String get pemanduTombolBerhenti => "Stop";
  @override
  String get pemanduTombolLewati => "Skip";
  @override
  String get pemanduTombolSelesai => "✓ Done";
  @override
  String get pemanduTombolUlang => "Back to skipped";
  @override
  String pemanduUrutan(int n, int total) => "Task $n of $total";
  @override
  String get pembagianEnergi => "Energy split";
  @override
  String pengaturanSub(int energi, int jam) => "$energi energy/day · reset at $jam:00";
  @override
  String pengingatEventIsi(String kurang) => "$kurang coins to go.";
  @override
  String get pengingatEventLabel => "Event reminders";
  @override
  String pengingatEventSisa(String nama, int n) => "$nama ends in $n days";
  @override
  String get pengingatEventSub => "Daily from 4 days before until the last day, stops once the target is reached";
  @override
  String pengingatEventTerakhir(String nama) => "Last day: $nama";
  @override
  String pengingatResetIsiN(int n) => "$n tasks left today.";
  @override
  String get pengingatResetIsiUmum => "Don't forget your daily tasks before reset.";
  @override
  String get pengingatResetJudul => "⏰ Reset in 2 hours";
  @override
  String get pengingatResetLabel => "Reminder before reset";
  @override
  String pengingatResetSub(String jam) => "At $jam, only if tasks are left";
  @override
  String perRunKategori(int energi, String drop, String kategori) => "$energi ⚡ · $drop per run · $kategori";
  @override
  String get perbaruiDiPlanner => "Update plan in Planner";
  @override
  String get perbaruiSekarang => "Update now";
  @override
  String peringatanTakCukup(String nama, String butuh, String ada) => "$nama: needs ±$butuh more energy, but only ±$ada is available until the deadline. Try turning on All-in or lowering the target.";
  @override
  String get perkiraan => "estimate";
  @override
  String get perkiraanKurung => " (estimate)";
  @override
  String perkiraanRun(int run, String energi) => "±$run runs · ±$energi energy";
  @override
  String perluTambahUlang(String nama) => "Add these again from the Planner once so they can be recalculated: $nama.";
  @override
  String persenSisaEnergi(int p, String n) => "$p% · ±$n energy left";
  @override
  String get pilihEvent => "Event coins";
  @override
  String get pilihFile => "Choose file";
  @override
  String get pilihKarakter => "Character";
  @override
  String get pilihKarakterSub => "Calculate it in the Planner tab, then Add to Planner";
  @override
  String get pilihKarakterSubFile => "Import a JSON file from the web planner";
  @override
  String get pilihLainnya => "Something else";
  @override
  String get pilihLainnyaSub => "Fill it in yourself: name, target and how to get it";
  @override
  String get pilihMaterial => "Material";
  @override
  String get pilihMaterialSub => "Search a material (Thoughts in Entirety included), stage picked automatically";
  @override
  String get plannerDiKomputer => "On a computer, open this address in a browser, press \"Save JSON…\", then import the file:";
  @override
  String get plannerGagalIsi => "Check your internet connection. Daily tasks still work offline.";
  @override
  String get plannerGagalJudul => "Planner could not be opened";
  @override
  String get plannerHanyaHp => "The in-app planner is only available on phones";
  @override
  String get plannerKarakter => "Character Planner";
  @override
  String get plannerTidakTerbaca => "❌ Could not read the planner data.";
  @override
  String get pneumaDiPencarian => "Pneuma Analysis · free In-Depth + VII";
  @override
  String get pneumaPenjelasan => "• In-Depth: free, 2x/day → 5 Thoughts in Entirety + 9 Thought Element\n• VII: 25 energy → 2 Thoughts in Entirety\n\nThe free runs count first, VII only covers the rest.";
  @override
  String get pneumaSub => "In-Depth (free 2x) + VII (25 ⚡) for Thoughts in Entirety";
  @override
  String progresBerakhirLagi(String progres, int n) => "$progres · ends in $n days";
  @override
  String progresBerakhirTanggal(String progres, String tanggal) => "$progres · ended $tanggal";
  @override
  String get pulihkanConfig => "Restore config from file";
  @override
  String get pulihkanConfigSub => "Replaces events, goals & activities (can be undone)";
  @override
  String rencanaDiperbarui(String nama) => "✓ Plan for $nama updated";
  @override
  String get reset => "Reset";
  @override
  String get resetSemua => "Reset all progress";
  @override
  String get resetSemuaIsi => "All stock becomes 0, character progress and history are cleared. You can still undo it with the UNDO button right after.";
  @override
  String get resetSemuaSub => "Stock becomes 0, character progress & history are cleared. Events, activities & characters stay.";
  @override
  String get resetSemuaTanya => "Reset all progress?";
  @override
  String get resmi => "official";
  @override
  String get resourceKosong => "Nothing yet. Add e.g. \"Event Coin\" with an end date, then create an activity that produces it in the Activities menu.";
  @override
  String ringkasEvent(int koin, int stage, String tanggal) => "$koin coins · $stage stages · ends $tanggal";
  @override
  String runDariTotal(int a, int b) => "$a/$b runs";
  @override
  String runsBerapa(int n) => "How many runs did you do? (planned: $n)";
  @override
  String get runsUbahDikerjakan => "Change how many runs you did";
  @override
  String get salinDariSebelumnya => "Copy from a previous event";
  @override
  String get sedangDikejar => "What you're chasing";
  @override
  String get seksiEvent => "Event";
  @override
  String get seksiGratis => "Daily routine (free)";
  @override
  String get seksiKarakter => "Characters";
  @override
  String get seksiTarget => "Personal goals";
  @override
  String get seksiWilderness => "Wilderness";
  @override
  String selesaiJumlah(int n) => "Done ($n)";
  @override
  String get selesaiPenjelasan => "Moves back to the list by itself if stock drops again";
  @override
  String get selesaiPesta => "done 🎉";
  @override
  String selesaiSemua(int n) => "Mark all done ($n)";
  @override
  String get sembunyikan => "Hide";
  @override
  String get semuaItemStok => "All items & stock";
  @override
  String get semuaItemStokSub => "Raw list of everything the app tracks";
  @override
  String get semuaStageSelesai => "All stages done 🎉";
  @override
  String get semuaSudahDiubah => "All converted ✓";
  @override
  String get siapUpgrade => "All materials collected, ready to upgrade in game ✓";
  @override
  String get simpan => "Save";
  @override
  String get simpanConfig => "Save config";
  @override
  String get simpanEvent => "Save event";
  @override
  String sisaEnergi(String n) => "±$n energy left";
  @override
  String snackDibatalkan(String nama) => "$nama undone";
  @override
  String snackDihapus(String nama) => "$nama deleted";
  @override
  String snackDilewati(String nama) => "$nama skipped today";
  @override
  String snackDisimpan(String nama) => "$nama saved";
  @override
  String snackDitambahkan(String nama) => "$nama added";
  @override
  String get snackEnergiKurang => "Extra energy reduced";
  @override
  String snackEnergiTambah(int n) => "+$n energy for today";
  @override
  String get snackNamaPneuma => "Pneuma renamed to the official name";
  @override
  String get snackPneumaDipasang => "Pneuma Analysis added";
  @override
  String get snackResetSemua => "All progress reset";
  @override
  String snackRun(String nama, int n) => "✓ $nama · $n runs";
  @override
  String get snackSemuaDibatalkan => "All of today's checks undone";
  @override
  String snackTabunganDihapus(String m) => "Savings for $m deleted";
  @override
  String snackTabunganDisimpan(String m) => "Savings for $m saved";
  @override
  String snackTugasSelesai(int n) => "✓ $n tasks marked done";
  @override
  String get stageDifarm => "Stages to farm";
  @override
  String get stageLain => "Another stage";
  @override
  String get status => "Status";
  @override
  String get statusBaterai => "No battery restrictions";
  @override
  String get statusBubble => "Bubble permission (display over other apps)";
  @override
  String get statusNotif => "Notification permission";
  @override
  String get stokBerubahIsi => "Recalculate character plans with your latest stock? Stages you no longer need will be removed.";
  @override
  String get stokBerubahJudul => "Stock changed";
  @override
  String get stokCukup => "You already have enough, no farming needed.";
  @override
  String get stokDiGame => "Current stock in game";
  @override
  String get stokItemJudul => "Item stock";
  @override
  String get stokItemKosong => "No items yet. Add a character or goal first.";
  @override
  String get stokItemPetunjuk => "Tap a number to enter your stock from the game. Stock is shared by all characters & goals.";
  @override
  String stokLabel(String n) => "Stock $n";
  @override
  String stokSekarang(String stok) => "Now $stok";
  @override
  String get stokSekarangLabel => "Current stock";
  @override
  String stokSekarangTarget(String stok, String target) => "Now $stok / $target";
  @override
  String get subEventBerakhir => "Event · ended";
  @override
  String get subEventHariTerakhir => "Event · last day!";
  @override
  String subEventSisa(int n) => "Event · ends in $n days";
  @override
  String get subRutinGratis => "Daily routine · free";
  @override
  String subTabungan(String m) => "Savings · $m";
  @override
  String get subWilderness => "Wilderness · free";
  @override
  String get sudahBerakhir => "ended";
  @override
  String sudahBerakhirJumlah(int n) => "Ended ($n)";
  @override
  String sudahDikejar(String isi) => "Already targeted: $isi. This saving is added on top.";
  @override
  String get tabungan => "Savings";
  @override
  String get tabunganDiAtas => "Savings (on top of characters' needs)";
  @override
  String tabunganJumlah(int n) => "$n materials saved";
  @override
  String get tabunganKosong => "No savings yet. Tap Add, then pick a material.";
  @override
  String get tabunganKosongSub => "Materials beyond character needs, stage picked automatically";
  @override
  String tabunganLainN(String n) => "other savings $n";
  @override
  String get tabunganMaterial => "Material savings";
  @override
  String get tabunganMaterialSub => "Pick a material, the best stage is chosen automatically (web data)";
  @override
  String get tabunganPenjelasan => "Collect materials beyond your characters' needs, e.g. for unreleased characters. It shares stock with your characters, so nothing is counted twice.";
  @override
  String get tambah => "Add";
  @override
  String get tambahAktivitas => "Add activity";
  @override
  String get tambahEvent => "Add event";
  @override
  String get tambahEventManual => "Name, stages, target — pick the date";
  @override
  String tambahEventOtomatis(String versi) => "End date filled in automatically from the $versi patch schedule";
  @override
  String get tambahTarget => "Add a goal";
  @override
  String get tambahkan => "Add";
  @override
  String get tanggalLain => "Other date";
  @override
  String tanyaSisaN(int n) => "$n tasks are still unchecked.";
  @override
  String get tanyaSudahSemua => "Did you finish everything?";
  @override
  String get tapUntukStok => "Tap any number to add to or correct your stock.";
  @override
  String get target => "Target";
  @override
  String get targetAktivitas => "Goals & activities";
  @override
  String get targetDuluSub => "After events, leftover energy goes to personal goals first, then characters.";
  @override
  String get targetElement => "Thought Element target (optional)";
  @override
  String get targetElementBantu => "Only from In-Depth (free), 0 = just track it";
  @override
  String get targetPribadi => "Personal goals";
  @override
  String get targetPribadiLabel => "Personal goal";
  @override
  String get targetStok => "Goals & stock";
  @override
  String targetStokSub(int n) => "$n personal goals · all resources";
  @override
  String get targetTercapai => "Goal reached ✓";
  @override
  String get targetThoughts => "Thoughts in Entirety target";
  @override
  String get tersimpan => "Saved";
  @override
  String get tesIsi => "Reverse 1999 Planner notifications are working.";
  @override
  String get tesJudul => "Test worked ✓";
  @override
  String get tipsShopTutup => "Tip: event shops often close 2–3 days before the patch ends.";
  @override
  String get titikPerkiraan => " · estimate";
  @override
  String titikStok(String n) => " · stock $n";
  @override
  String get tombolBelumLanjut => "Not yet, keep playing";
  @override
  String get tombolEnergi => "Energy";
  @override
  String get tombolMain => "Play";
  @override
  String get tombolSelesaiMain => "Done playing";
  @override
  String get tombolYaSemua => "Yes, check all";
  @override
  String tugasBaruJam(String jam) => "New tasks at $jam";
  @override
  String tugasBergantiJam(String jam) => "Daily tasks reset at $jam.";
  @override
  String get tugasSelesaiLabel => "tasks\ndone";
  @override
  String get tutup => "Close";
  @override
  String get ubah => "Edit";
  @override
  String get ubahAktivitas => "Edit activity";
  @override
  String get ubahEvent => "Edit event";
  @override
  String get update => "Update";
  @override
  String get updateRencanaIsi => "The old plan is replaced with the new calculation.\n\n• Materials you already collected are kept\n• Today's checks still count";
  @override
  String updateRencanaJudul(String nama) => "Update $nama's plan?";
  @override
  String xPerHari(int n) => " · ${n}x/day";
  @override
  String get ya240 => "Yes (240)";
  @override
  String get zonaBahaya => "Danger zone";
}

/// Teks untuk kode bahasa ('id' / 'en'). Selain itu: English.
Teks teksUntuk(String kode) => kode == 'id' ? const TeksId() : const TeksEn();
