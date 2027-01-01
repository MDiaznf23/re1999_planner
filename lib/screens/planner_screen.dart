import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../config.dart';
import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';

/// Tab Planner: web Kornblume Planner dibuka di dalam app.
/// Tombol "Tambahkan ke Planner" di web mengirim hasilnya langsung ke sini.
class PlannerScreen extends StatefulWidget {
  /// Dipanggil setelah karakter berhasil ditambahkan / diperbarui.
  final VoidCallback onKarakterDisimpan;
  const PlannerScreen({super.key, required this.onKarakterDisimpan});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  /// webview_flutter hanya tersedia di Android & iOS (tidak di Linux desktop).
  final bool _didukung = Platform.isAndroid || Platform.isIOS;

  WebViewController? _controller;
  int _progress = 0;
  bool _gagal = false;
  bool _sibuk = false;
  String _bahasa = 'id';

  @override
  void initState() {
    super.initState();
    if (!_didukung) return;
    final prov = context.read<PlannerProvider>();
    final energi = prov.settings.energiPerHari;
    _bahasa = prov.kodeBahasa;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(kBG)
      ..addJavaScriptChannel('R1999App', onMessageReceived: (m) => _terima(m.message))
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        onPageStarted: (_) {
          if (mounted) setState(() => _gagal = false);
        },
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? true) {
            if (mounted) setState(() => _gagal = true);
          }
        },
      ))
      ..loadRequest(Uri.parse(plannerUrl(energi: energi, bahasa: _bahasa)));
  }

  Future<void> _terima(String pesan) async {
    if (_sibuk) return;
    _sibuk = true;
    try {
      final data = jsonDecode(pesan);
      if (data is! Map || !mounted) return;
      HapticFeedback.mediumImpact();
      final ok = await prosesJsonKarakter(context, Map<String, dynamic>.from(data));
      if (ok) widget.onKarakterDisimpan();
    } catch (_) {
      if (mounted) showInfoSnack(context, context.tx.plannerTidakTerbaca);
    } finally {
      _sibuk = false;
    }
  }

  void _muatUlang() {
    setState(() => _gagal = false);
    _controller?.reload();
  }

  @override
  Widget build(BuildContext context) {
    // Bahasa app diganti → muat ulang web dengan bahasa baru.
    final bahasa = context.select<PlannerProvider, String>((p) => p.kodeBahasa);
    if (_controller != null && bahasa != _bahasa) {
      _bahasa = bahasa;
      final energi = context.read<PlannerProvider>().settings.energiPerHari;
      _controller!.loadRequest(Uri.parse(plannerUrl(energi: energi, bahasa: bahasa)));
    }
    final tx = context.tx;
    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Text(tx.plannerKarakter, style: const TextStyle(color: kText, fontSize: 22, fontWeight: FontWeight.w700)),
        actions: [
          if (_didukung)
            IconButton(
              tooltip: tx.muatUlang,
              icon: const Icon(Icons.refresh, color: kText),
              onPressed: _muatUlang,
            ),
          IconButton(
            tooltip: tx.importFileJson,
            icon: const Icon(Icons.file_open_outlined, color: kText),
            onPressed: () async {
              final ok = await importKarakterDariFile(context);
              if (ok) widget.onKarakterDisimpan();
            },
          ),
        ],
      ),
      body: SafeArea(child: _didukung ? _web() : const _TidakDidukung()),
    );
  }

  Widget _web() {
    final tx = context.tx;
    return Stack(
      children: [
        WebViewWidget(controller: _controller!),
        if (_progress < 100 && !_gagal)
          LinearProgressIndicator(
            value: _progress == 0 ? null : _progress / 100,
            minHeight: 3,
            backgroundColor: Colors.transparent,
            valueColor: const AlwaysStoppedAnimation<Color>(kAccent),
          ),
        if (_gagal)
          Container(
            color: kBG,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, color: kSub, size: 48),
                const SizedBox(height: 12),
                Text(tx.plannerGagalJudul,
                    style: TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(
                  tx.plannerGagalIsi,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kSub, fontSize: 14),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: kBG),
                  onPressed: _muatUlang,
                  icon: const Icon(Icons.refresh),
                  label: Text(tx.cobaLagi),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TidakDidukung extends StatelessWidget {
  const _TidakDidukung();

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.phone_android, color: kSub, size: 48),
            const SizedBox(height: 12),
            Text(tx.plannerHanyaHp,
                textAlign: TextAlign.center,
                style: TextStyle(color: kText, fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(tx.plannerDiKomputer,
                textAlign: TextAlign.center, style: TextStyle(color: kSub, fontSize: 14)),
            const SizedBox(height: 12),
            const SelectableText(plannerBaseUrl, style: TextStyle(color: kAccent, fontSize: 14)),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: kBG),
              onPressed: () => importKarakterDariFile(context),
              icon: const Icon(Icons.file_open),
              label: Text(tx.importFileJson),
            ),
          ],
        ),
      ),
    );
  }
}
