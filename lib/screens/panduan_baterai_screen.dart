import 'package:flutter/material.dart';

import '../l10n/konteks.dart';
import '../services/bubble_service.dart';
import '../services/notif_service.dart';
import '../services/sistem_service.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';

/// Panduan supaya notifikasi tidak dimatikan sistem, disesuaikan merek HP.
class PanduanBateraiScreen extends StatefulWidget {
  const PanduanBateraiScreen({super.key});

  @override
  State<PanduanBateraiScreen> createState() => _PanduanBateraiScreenState();
}

class _PanduanBateraiScreenState extends State<PanduanBateraiScreen> with WidgetsBindingObserver {
  String _merek = '';
  bool? _izin;
  bool? _baterai;
  bool? _bubble;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cek();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Kembali dari layar pengaturan sistem → perbarui status.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _cek();
  }

  Future<void> _cek() async {
    final merek = await Sistem.merek();
    final izin = await NotifService.instance.izinAktif();
    final baterai = await Sistem.bebasBaterai();
    final bubble = await BubbleService.izinAda();
    if (!mounted) return;
    setState(() {
      _merek = merek;
      _izin = izin;
      _baterai = baterai;
      _bubble = bubble;
    });
  }

  List<String> _langkah(KelompokMerek k) {
    final tx = context.tx;
    return switch (k) {
      KelompokMerek.xiaomi => tx.bateraiLangkahXiaomi,
      KelompokMerek.samsung => tx.bateraiLangkahSamsung,
      KelompokMerek.oppo => tx.bateraiLangkahOppo,
      KelompokMerek.vivo => tx.bateraiLangkahVivo,
      KelompokMerek.huawei => tx.bateraiLangkahHuawei,
      KelompokMerek.transsion => tx.bateraiLangkahTranssion,
      KelompokMerek.lain => tx.bateraiLangkahLain,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final kelompok = kelompokMerek(_merek);
    final punyaAutostart = kelompok != KelompokMerek.samsung && kelompok != KelompokMerek.lain;
    final namaMerek = _merek.isEmpty ? '-' : _merek[0].toUpperCase() + _merek.substring(1);

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        title: Text(tx.panduanBaterai, style: const TextStyle(color: kText, fontSize: 18)),
        iconTheme: const IconThemeData(color: kText),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Text(tx.bateraiPenjelasan, style: const TextStyle(color: kSub, fontSize: 14)),
            const SizedBox(height: 4),
            Text(tx.hpKamu(namaMerek), style: const TextStyle(color: kText, fontSize: 14)),
            SectionHeader(tx.status),
            _Kartu(children: [
              _BarisStatus(
                ok: _izin,
                teks: tx.statusNotif,
                tombol: tx.izinkan,
                onTap: () async {
                  await NotifService.instance.mintaIzin();
                  _cek();
                },
              ),
              const Divider(color: kBG3),
              _BarisStatus(
                ok: _baterai,
                teks: tx.statusBaterai,
                tombol: tx.atur,
                onTap: () => Sistem.mintaBebasBaterai(),
              ),
              const Divider(color: kBG3),
              _BarisStatus(
                ok: _bubble,
                teks: tx.statusBubble,
                tombol: tx.izinkan,
                onTap: () async {
                  await BubbleService.mintaIzin();
                  _cek();
                },
              ),
            ]),
            SectionHeader(tx.langkahUntuk(namaMerek)),
            _Kartu(children: [
              for (final (i, l) in _langkah(kelompok).indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: kAccent.withValues(alpha: 0.2),
                        child: Text('${i + 1}', style: const TextStyle(color: kAccent, fontSize: 12)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l, style: const TextStyle(color: kText, fontSize: 14))),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Sistem.bukaInfoApp(),
                    icon: const Icon(Icons.info_outline),
                    label: Text(tx.bukaInfoApp),
                  ),
                  if (punyaAutostart)
                    OutlinedButton.icon(
                      onPressed: () async {
                        final ok = await Sistem.bukaAutostart();
                        if (!ok) {
                          await Sistem.bukaInfoApp();
                        }
                      },
                      icon: const Icon(Icons.rocket_launch_outlined),
                      label: Text(tx.bukaAutostart),
                    ),
                ],
              ),
            ]),
            SectionHeader(tx.cobaNotif),
            _Kartu(children: [
              Text(tx.cobaNotifPenjelasan, style: const TextStyle(color: kSub, fontSize: 13)),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: kBG),
                  onPressed: () async {
                    final tx = context.tx;
                    if (!await NotifService.instance.mintaIzin()) {
                      if (context.mounted) showInfoSnack(context, tx.izinNotifDitolak);
                      return;
                    }
                    await NotifService.instance.kirimTes(tx.tesJudul, tx.tesIsi, tx.kanalPengingat);
                  },
                  icon: const Icon(Icons.notifications),
                  label: Text(tx.kirimTes),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _BarisStatus extends StatelessWidget {
  final bool? ok;
  final String teks;
  final String tombol;
  final VoidCallback onTap;
  const _BarisStatus({required this.ok, required this.teks, required this.tombol, required this.onTap});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(
            ok == true ? Icons.check_circle : Icons.error_outline,
            color: ok == true ? kGreen : kYellow,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(teks, style: const TextStyle(color: kText, fontSize: 15))),
          if (ok == false) TextButton(onPressed: onTap, child: Text(tombol)),
        ],
      );
}

class _Kartu extends StatelessWidget {
  final List<Widget> children;
  const _Kartu({required this.children});

  @override
  Widget build(BuildContext context) => Card(
        color: kBG2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      );
}
