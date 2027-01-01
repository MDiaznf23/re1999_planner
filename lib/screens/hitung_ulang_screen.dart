import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../config.dart';
import '../l10n/konteks.dart';
import '../logic/hitung_ulang.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';

/// "Hitung ulang": membuka web planner dalam mode hitung (?hitung=1), mengirim
/// target karakter + stok, lalu menerapkan hasil GLPK. Kembali dengan pesan untuk snackbar.
class HitungUlangScreen extends StatefulWidget {
  const HitungUlangScreen({super.key});

  @override
  State<HitungUlangScreen> createState() => _HitungUlangScreenState();
}

class _HitungUlangScreenState extends State<HitungUlangScreen> {
  WebViewController? _c;
  PermintaanHitung? _minta;
  String? _galat;
  bool _dikirim = false;
  bool _selesai = false;
  Timer? _batas;

  @override
  void initState() {
    super.initState();
    final prov = context.read<PlannerProvider>();
    final tx = prov.tx;
    if (!(Platform.isAndroid || Platform.isIOS)) {
      _galat = tx.hitungButuhHp;
      return;
    }
    final minta = buatPermintaanHitung(prov.state);
    _minta = minta;
    if (minta.karakter.isEmpty) {
      _galat = minta.tanpaMasukan.isEmpty ? tx.hitungTidakAdaKarakter : tx.perluTambahUlang(minta.tanpaMasukan.join(', '));
      return;
    }
    final url = '${plannerUrl(energi: prov.settings.energiPerHari, bahasa: prov.kodeBahasa)}&hitung=1';
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(kBG)
      ..addJavaScriptChannel('R1999App', onMessageReceived: (m) => _terima(m.message))
      ..setNavigationDelegate(NavigationDelegate(
        onWebResourceError: (e) {
          if ((e.isForMainFrame ?? true) && mounted && !_selesai) setState(() => _galat = tx.hitungButuhInternet);
        },
      ))
      ..loadRequest(Uri.parse(url));
    // Batas waktu: muat halaman + hitung beberapa karakter.
    _batas = Timer(const Duration(seconds: 120), () {
      if (mounted && !_selesai) setState(() => _galat = tx.hitungKelamaan);
    });
  }

  @override
  void dispose() {
    _batas?.cancel();
    super.dispose();
  }

  Future<void> _terima(String teks) async {
    Map<String, dynamic> pesan;
    try {
      pesan = Map<String, dynamic>.from(jsonDecode(teks) as Map);
    } catch (_) {
      return;
    }
    if (!mounted || _selesai) return;
    final tx = context.read<PlannerProvider>().tx;
    switch (pesan['jenis']) {
      case 'siap':
        if (_dikirim) return;
        _dikirim = true;
        // Dikirim sebagai string JSON (di-escape dua kali) supaya aman di dalam JavaScript.
        final isi = jsonEncode(jsonEncode(_minta!.data));
        await _c?.runJavaScript('window.R1999Hitung($isi)');
      case 'hasilHitung':
        _selesai = true;
        _batas?.cancel();
        final hasil = [
          for (final h in (pesan['hasil'] as List? ?? const []))
            if (h is Map) Map<String, dynamic>.from(h),
        ];
        final gagal = (pesan['gagal'] as List? ?? const []).length;
        final prov = context.read<PlannerProvider>();
        final n = await prov.terapkanHitungUlang(hasil);
        if (!mounted) return;
        final bagian = [
          tx.hitungSelesai(n),
          if (gagal > 0) tx.hitungSebagianGagal(gagal),
          if (_minta!.tanpaMasukan.isNotEmpty) tx.perluTambahUlang(_minta!.tanpaMasukan.join(', ')),
        ];
        Navigator.pop(context, bagian.join(' '));
      case 'gagalHitung':
        _batas?.cancel();
        setState(() => _galat = tx.hitungGagalPesan('${pesan['pesan'] ?? ''}'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        iconTheme: const IconThemeData(color: kText),
        title: Text(tx.hitungUlangJudul, style: const TextStyle(color: kText, fontSize: 18)),
      ),
      body: SafeArea(
        child: _galat != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, color: kYellow, size: 40),
                      const SizedBox(height: 12),
                      Text(_galat!, textAlign: TextAlign.center, style: const TextStyle(color: kText, fontSize: 15)),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(tx.tutup),
                      ),
                    ],
                  ),
                ),
              )
            : WebViewWidget(controller: _c!),
      ),
    );
  }
}
