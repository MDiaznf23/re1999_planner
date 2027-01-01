import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show IsolateNameServer;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import '../l10n/teks.dart';
import '../logic/pengingat.dart';
import '../logic/today_planner.dart';
import '../providers/planner_provider.dart';
import '../services/bubble_service.dart';
import '../widgets/home_screen_colors.dart';

/// Dijalankan dari `overlayMain()` di main.dart (engine Flutter terpisah).
/// Engine ini ikut jalan setiap app dibuka, jadi jangan lakukan kerja berat sebelum bubble tampil.
void jalankanBubble() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _BubbleApp());
}

class _BubbleApp extends StatelessWidget {
  const _BubbleApp();

  @override
  // Tanpa halaman/Navigator: halaman bawaan punya latar sendiri yang terlihat sebagai kotak.
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        color: Colors.transparent,
        theme: ThemeData(
          brightness: Brightness.dark,
          useMaterial3: true,
          canvasColor: Colors.transparent,
          scaffoldBackgroundColor: Colors.transparent,
        ),
        builder: (_, _) => const Material(type: MaterialType.transparency, child: _Bubble()),
      );
}

/// Satu tugas di daftar bubble.
class _Baris {
  final String kunci;
  final String judul;
  final String rincian;
  const _Baris(this.kunci, this.judul, this.rincian);
}

/// Isi bubble yang ditampilkan.
class _Isi {
  final Teks tx;
  final bool aktif;
  final bool semuaSelesai;
  final bool daftar;
  final int urutan;
  final int total;
  final List<_Baris> belum;

  /// Tugas pemandu sekarang (mode satu per satu). null = sisanya dilewati.
  final _Baris? sekarang;

  const _Isi({
    required this.tx,
    required this.aktif,
    required this.semuaSelesai,
    required this.daftar,
    required this.urutan,
    required this.total,
    required this.belum,
    required this.sekarang,
  });

  int get sisa => belum.length;

  factory _Isi.dari(PlannerProvider p) {
    final plan = p.plan;
    _Baris baris(TodayTask t) {
      final energi = t.runs * t.energiPerRun;
      return _Baris(t.key, t.title, '${t.runs}×${energi > 0 ? ' · $energi ⚡' : ''}');
    }

    final t = p.tugasPemanduSekarang;
    return _Isi(
      tx: p.tx,
      aktif: p.pemanduAktif,
      semuaSelesai: plan.semuaSelesai,
      daftar: p.settings.isiBubble != 'satu',
      urutan: plan.tasks.where((x) => x.done).length + 1,
      total: plan.tasks.length,
      belum: [for (final b in plan.belum) baris(b)],
      sekarang: t == null ? null : baris(t),
    );
  }
}

const _tinggiBaris = 56.0;
const _tinggiKepala = 44.0;

/// Jarak kartu ke tepi jendela, tempat bayangan (supaya tidak terpotong jadi kotak).
const _tepi = 6.0;

/// Diameter lingkaran bubble (di dalam jendela [ukuranBubble]).
const _lingkaran = 52.0;

final _accentGelap = Color.lerp(kAccent, Colors.black, 0.28)!;

class _Bubble extends StatefulWidget {
  const _Bubble();

  @override
  State<_Bubble> createState() => _BubbleState();
}

class _BubbleState extends State<_Bubble> {
  _Isi? _isi;
  bool _terbuka = false;
  bool _beres = false;

  /// Kunci tugas yang sedang dikirim (tombolnya menampilkan putaran).
  String? _sibuk;
  Timer? _cadangan;
  Timer? _catatPosisi;
  StreamSubscription<dynamic>? _dengar;

  /// Posisi bubble bulat (dp) sebelum dibuka jadi kartu.
  OverlayPosition? _posBulat;

  /// Orientasi layar terakhir yang diketahui (game biasanya landscape).
  bool _landscape = false;

  /// Tinggi kartu daftar (dp), dihitung dari jumlah tugas & tinggi layar.
  double _tinggiDaftar = 200;

  @override
  void initState() {
    super.initState();
    _dengar = FlutterOverlayWindow.overlayListener.listen((pesan) {
      if (pesan == pesanTampil) {
        _baruTampil();
      } else if (pesan == pesanSegarkan) {
        _muat();
      }
    });
    // Kalau engine ini baru dibuat bersamaan dengan bubble, pesan "tampil" bisa terlewat.
    Future<void>.delayed(const Duration(milliseconds: 900), () async {
      if (mounted && _isi == null && await _tampil()) await _baruTampil();
    });
  }

  @override
  void dispose() {
    _cadangan?.cancel();
    _catatPosisi?.cancel();
    _dengar?.cancel();
    super.dispose();
  }

  // ── tampil, posisi, ukuran ────────────────────────────────────────────────

  /// Bubble baru dimunculkan app: kecilkan, pindah ke posisi terakhir.
  Future<void> _baruTampil() async {
    setState(() {
      _terbuka = false;
      _beres = false;
    });
    await _ukuranBulat();
    _landscape = await _cekLandscape() ?? false;
    await _keTempatnya();
    await _muat();
    _mulaiCatatPosisi();
  }

  /// true kalau layar sedang miring. null kalau ukuran layar tidak diketahui.
  Future<bool?> _cekLandscape() async {
    try {
      final layar = await FlutterOverlayWindow.getScreenSize();
      if (layar.x <= 0 || layar.y <= 0) return null;
      return layar.x > layar.y;
    } catch (_) {
      return null;
    }
  }

  /// Pindahkan bubble ke posisi tersimpan untuk orientasi sekarang
  /// (pertama kali: pinggir kanan, sedikit di atas tengah).
  Future<void> _keTempatnya() async {
    var pos = await muatPosisiBubble(landscape: _landscape);
    if (pos == null) {
      try {
        final layar = await FlutterOverlayWindow.getScreenSize();
        pos = OverlayPosition(layar.x - ukuranBubble - 8, layar.y * 0.35);
      } catch (_) {}
    }
    if (pos != null) await _pindah(pos);
  }

  /// Selama bubble kecil, catat posisinya sesekali supaya diingat setelah digeser,
  /// dan pindahkan ke posisi yang sesuai kalau layar diputar.
  void _mulaiCatatPosisi() {
    _catatPosisi?.cancel();
    OverlayPosition? terakhir;
    _catatPosisi = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (_terbuka || !await _tampil()) return;
      final ls = await _cekLandscape();
      if (ls != null && ls != _landscape) {
        _landscape = ls;
        terakhir = null;
        await _keTempatnya();
        return;
      }
      try {
        final pos = await FlutterOverlayWindow.getOverlayPosition();
        if (terakhir == null || (pos.x - terakhir!.x).abs() > 1 || (pos.y - terakhir!.y).abs() > 1) {
          terakhir = pos;
          await simpanPosisiBubble(pos, landscape: _landscape);
        }
      } catch (_) {}
    });
  }

  Future<bool> _tampil() async {
    try {
      return await FlutterOverlayWindow.isActive();
    } catch (_) {
      return false;
    }
  }

  Future<void> _pindah(OverlayPosition pos) async {
    try {
      await FlutterOverlayWindow.moveOverlay(pos);
    } catch (_) {}
  }

  Future<void> _ukuranBulat() async {
    try {
      await FlutterOverlayWindow.resizeOverlay(ukuranBubble, ukuranBubble, true);
    } catch (_) {}
  }

  Future<void> _ukuranKartu(_Isi isi) async {
    try {
      if (isi.daftar && !_beres) {
        var maks = 320.0;
        try {
          final layar = await FlutterOverlayWindow.getScreenSize();
          // Game biasanya landscape (layar pendek): beri ruang lebih supaya lebih banyak tugas terlihat.
          if (layar.y > 0) maks = layar.y * (layar.x > layar.y ? 0.72 : 0.55);
        } catch (_) {}
        final isiTinggi = _tinggiKepala + math.max(1, isi.sisa) * _tinggiBaris + 12 + _tepi * 2;
        _tinggiDaftar = math.max(150, math.min(isiTinggi, maks));
        if (mounted) setState(() {});
        // enableDrag false: saat kartu terbuka, gerakan jari dipakai untuk scroll, bukan menggeser jendela.
        await FlutterOverlayWindow.resizeOverlay((lebarKartuBubble + 20 + _tepi * 2).round(), _tinggiDaftar.round(), false);
      } else {
        await FlutterOverlayWindow.resizeOverlay(
            (lebarKartuBubble + _tepi * 2).round(), (tinggiKartuBubble + _tepi * 2).round(), false);
      }
    } catch (_) {}
  }

  Future<void> _buka(bool v) async {
    HapticFeedback.selectionClick();
    final isi = _isi;
    if (v) {
      try {
        _posBulat = await FlutterOverlayWindow.getOverlayPosition();
        await simpanPosisiBubble(_posBulat!, landscape: _landscape);
      } catch (_) {}
      setState(() => _terbuka = true);
      if (isi != null) await _ukuranKartu(isi);
    } else {
      setState(() => _terbuka = false);
      await _ukuranBulat();
      // Kartu bisa tergeser supaya muat di layar; kembalikan bubble ke tempatnya.
      if (_posBulat != null) await _pindah(_posBulat!);
    }
  }

  // ── data & aksi ───────────────────────────────────────────────────────────

  /// Baca data terbaru dari penyimpanan (app utama yang menyimpan).
  Future<void> _muat() async {
    _cadangan?.cancel();
    final p = PlannerProvider();
    if (!await p.muatLatar()) return;
    final isi = _Isi.dari(p);
    if (!mounted) return;
    setState(() {
      _isi = isi;
      _sibuk = null;
    });
    if (!isi.aktif) {
      // Engine bubble juga berjalan saat app dibuka tanpa bubble: hanya tutup kalau tampil.
      if (!await _tampil()) return;
      _catatPosisi?.cancel();
      if (isi.semuaSelesai && !_beres) {
        setState(() => _beres = true);
        await _ukuranKartu(isi);
        await Future<void>.delayed(const Duration(milliseconds: 1600));
      }
      try {
        await FlutterOverlayWindow.closeOverlay();
      } catch (_) {}
      if (mounted) {
        setState(() {
          _beres = false;
          _terbuka = false;
        });
      }
      return;
    }
    if (_terbuka) await _ukuranKartu(isi);
  }

  /// Centang: diteruskan ke app utama kalau masih hidup; kalau tidak, dikerjakan di sini.
  Future<void> _centang(String aksi, String kunci) async {
    if (_sibuk != null) return;
    HapticFeedback.mediumImpact();
    setState(() => _sibuk = kunci);
    final port = IsolateNameServer.lookupPortByName(namaPortPemandu);
    if (port != null) {
      port.send(aksi);
      // App utama akan mengirim "segarkan"; cadangan kalau pesan itu tidak sampai.
      _cadangan = Timer(const Duration(seconds: 2), _muat);
      return;
    }
    final p = PlannerProvider();
    if (await p.muatLatar()) await p.aksiPemandu(aksi);
    await _muat();
  }

  // ── tampilan ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isi = _isi;
    if (isi == null) return const SizedBox.shrink();
    final lebarSatu = lebarKartuBubble + _tepi * 2;
    final tinggiSatu = tinggiKartuBubble + _tepi * 2;
    if (_beres) return _bingkai(lebar: lebarSatu, tinggi: tinggiSatu, child: _teksBeres(isi));
    if (!_terbuka) return _bulat(isi);
    if (isi.daftar) {
      return _bingkai(lebar: lebarKartuBubble + 20 + _tepi * 2, tinggi: _tinggiDaftar, child: _daftar(isi));
    }
    return _bingkai(lebar: lebarSatu, tinggi: tinggiSatu, child: _satu(isi));
  }

  /// Bubble kecil: lingkaran bergradasi dengan jumlah tugas tersisa.
  Widget _bulat(_Isi isi) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _buka(true),
        child: SizedBox(
          width: ukuranBubble.toDouble(),
          height: ukuranBubble.toDouble(),
          child: Center(
            child: Container(
              width: _lingkaran,
              height: _lingkaran,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [kAccent, _accentGelap],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 2),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 4, offset: const Offset(0, 1.5)),
                ],
              ),
              alignment: Alignment.center,
              child: isi.sisa == 0
                  ? const Icon(Icons.check, color: Colors.white, size: 26)
                  : Text(
                      '${isi.sisa}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        shadows: [Shadow(color: Colors.black38, blurRadius: 2)],
                      ),
                    ),
            ),
          ),
        ),
      );

  /// Kartu (daftar / satu per satu), diberi jarak [_tepi] supaya bayangannya muat di jendela.
  Widget _bingkai({required double lebar, required double tinggi, required Widget child}) => SizedBox(
        width: lebar,
        height: tinggi,
        child: Padding(
          padding: const EdgeInsets.all(_tepi),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [kBG2, Color.lerp(kBG2, kBG, 0.5)!],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: kAccent.withValues(alpha: 0.45)),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 5, offset: const Offset(0, 2)),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        ),
      );

  Widget _teksBeres(_Isi isi) => Center(
        child: Text(
          isi.tx.pemanduBeresJudul,
          textAlign: TextAlign.center,
          style: const TextStyle(color: kGreen, fontSize: 18, fontWeight: FontWeight.w700),
        ),
      );

  Widget _kepala(String teks) => SizedBox(
        height: _tinggiKepala,
        child: Row(
          children: [
            const SizedBox(width: 12),
            const Icon(Icons.checklist_rounded, color: kAccent, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                teks,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: kText, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            // Tombol kecilkan (tanpa tooltip: bubble tidak punya lapisan tooltip).
            Semantics(
              button: true,
              label: _isi?.tx.bubbleKecilkan,
              child: InkResponse(
                onTap: () => _buka(false),
                radius: 20,
                child: Container(
                  width: 30,
                  height: 30,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(color: kBG3, borderRadius: BorderRadius.circular(15)),
                  child: const Icon(Icons.keyboard_arrow_down_rounded, color: kSub, size: 22),
                ),
              ),
            ),
          ],
        ),
      );

  /// Mode daftar: semua tugas belum selesai, tugas berikutnya disorot.
  Widget _daftar(_Isi isi) {
    final tx = isi.tx;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _kepala(tx.bubbleSisaN(isi.sisa)),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            itemCount: isi.belum.length,
            itemExtent: _tinggiBaris,
            itemBuilder: (_, i) {
              final b = isi.belum[i];
              final pertama = i == 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  // Material (bukan dekorasi) supaya efek ketuk terlihat.
                  color: pertama ? kAccent.withValues(alpha: 0.16) : kBG3.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                  onTap: () => _centang('$awalanSelesaiTugas${b.kunci}', b.kunci),
                  child: Row(
                    children: [
                      // garis aksen untuk tugas berikutnya
                      Container(width: 3, color: pertama ? kAccent : Colors.transparent),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.judul,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: kText,
                                fontSize: 14,
                                fontWeight: pertama ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                            Text(b.rincian, style: const TextStyle(color: kSub, fontSize: 12)),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: _sibuk == b.kunci
                            ? const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: kGreen),
                                ),
                              )
                            : const Icon(Icons.radio_button_unchecked, color: kGreen, size: 28),
                      ),
                    ],
                  ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Mode satu per satu: satu tugas + tombol ✓ Selesai.
  Widget _satu(_Isi isi) {
    final tx = isi.tx;
    final b = isi.sekarang;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _kepala(b == null ? tx.pemanduSisaDilewati(isi.sisa) : tx.pemanduUrutan(isi.urutan, isi.total)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b?.judul ?? tx.bubbleBukaApp,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w700, height: 1.2),
                ),
                if (b != null) Text(b.rincian, style: const TextStyle(color: kSub, fontSize: 13)),
              ],
            ),
          ),
          const Spacer(),
          if (b != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: kGreen,
                  foregroundColor: kBG,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _sibuk != null ? null : () => _centang(aksiPemanduSelesai, b.kunci),
                icon: _sibuk != null
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: kBG),
                      )
                    : const Icon(Icons.check),
                label: Text(tx.bubbleSelesai, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
        ],
      ),
    );
  }
}
