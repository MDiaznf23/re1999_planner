import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../screens/mode_pc_screen.dart';
import '../services/bubble_service.dart';
import '../services/notif_service.dart';
import '../services/sistem_service.dart';
import 'home_screen_colors.dart';
import 'ui.dart';

/// Pilihan "▶ Main": di HP (buka game) atau di PC (notifikasi saja).
Future<void> bukaPilihanMain(BuildContext context) async {
  final tx = context.tx;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: kBG2,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Text(tx.mainJudul, style: const TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.w700)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(tx.mainPenjelasan, style: const TextStyle(color: kSub, fontSize: 13)),
          ),
          ListTile(
            leading: const Icon(Icons.phone_android, color: kAccent, size: 30),
            title: Text(tx.mainDiHp, style: const TextStyle(color: kText, fontSize: 16)),
            subtitle: Text(tx.mainDiHpSub, style: const TextStyle(color: kSub, fontSize: 13)),
            onTap: () {
              Navigator.pop(ctx);
              mulaiMain(context, diHp: true);
            },
          ),
          ListTile(
            leading: const Icon(Icons.computer, color: kGreen, size: 30),
            title: Text(tx.mainDiPc, style: const TextStyle(color: kText, fontSize: 16)),
            subtitle: Text(tx.mainDiPcSub, style: const TextStyle(color: kSub, fontSize: 13)),
            onTap: () {
              Navigator.pop(ctx);
              mulaiMain(context, diHp: false);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
      ),
    ),
  );
}

/// Main di HP: nyalakan pemandu (bubble / notifikasi) lalu buka game.
/// Main di PC: buka layar checklist.
Future<void> mulaiMain(BuildContext context, {required bool diHp}) async {
  // Main di PC: layar checklist besar di app (tanpa bubble / notifikasi).
  if (!diHp) {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const ModePcScreen()));
    return;
  }
  final tx = context.tx;
  final prov = context.read<PlannerProvider>();
  final notif = NotifService.instance;
  if (!notif.didukung) {
    showInfoSnack(context, tx.pemanduHanyaAndroid);
    return;
  }

  // Bubble (bawaan): butuh izin "Tampil di atas aplikasi lain".
  var bubble = prov.settings.modePemandu == 'bubble';
  if (bubble && !await BubbleService.izinAda()) {
    if (!context.mounted) return;
    final mau = await _tanyaIzinBubble(context);
    if (mau == null) return;
    if (mau) {
      bubble = await BubbleService.mintaIzin();
      if (!bubble && context.mounted) showInfoSnack(context, tx.izinBubbleGagal);
    } else {
      bubble = false;
      await prov.simpanSettings(modePemandu: 'notif');
      if (context.mounted) showInfoSnack(context, tx.modeNotifDipilih);
    }
  }
  if (!context.mounted) return;

  if (!bubble) {
    final izin = await notif.mintaIzin();
    if (!context.mounted) return;
    if (!izin) {
      showInfoSnack(context, tx.izinNotifDitolak);
      return;
    }
  }

  HapticFeedback.mediumImpact();
  await prov.mulaiPemandu();
  final ok = await Sistem.bukaGame();
  if (!ok && context.mounted) showInfoSnack(context, tx.gameTidakDitemukan);
}

/// true = izinkan bubble, false = pakai notifikasi saja, null = batal.
Future<bool?> _tanyaIzinBubble(BuildContext context) {
  final tx = context.tx;
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kBG2,
      title: Text(tx.izinBubbleJudul, style: const TextStyle(color: kText)),
      content: Text(tx.izinBubbleIsi, style: const TextStyle(color: kText, fontSize: 15)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(tx.pakaiNotifSaja, style: const TextStyle(color: kSub)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: kBG),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(tx.izinkan),
        ),
      ],
    ),
  );
}

/// Kartu di Hari Ini saat pemandu menyala.
class KartuPemandu extends StatelessWidget {
  const KartuPemandu({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final t = prov.tugasPemanduSekarang;
    return Card(
      color: kAccent.withValues(alpha: 0.12),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: kAccent.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications_active, color: kAccent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(tx.pemanduAktifJudul,
                      style: const TextStyle(color: kText, fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              t == null ? tx.pemanduSisaDilewatiIsi : tx.pemanduSekarang(t.title),
              style: const TextStyle(color: kText, fontSize: 14),
            ),
            Text(
              prov.settings.modePemandu == 'bubble' ? tx.pemanduPetunjukBubble : tx.pemanduPetunjuk,
              style: const TextStyle(color: kSub, fontSize: 12),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (Sistem.didukung)
                  TextButton.icon(
                    onPressed: () async {
                      final ok = await Sistem.bukaGame();
                      if (!ok && context.mounted) showInfoSnack(context, context.tx.gameTidakDitemukan);
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: Text(tx.bukaGame),
                  ),
                TextButton(
                  onPressed: () => context.read<PlannerProvider>().berhentiPemandu(),
                  child: Text(tx.pemanduTombolBerhenti, style: const TextStyle(color: kSub)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Ditanyakan saat kembali ke app setelah main, kalau masih ada tugas.
Future<void> tanyaSetelahMain(BuildContext context) async {
  final prov = context.read<PlannerProvider>();
  if (!prov.pemanduAktif) return;
  final n = prov.plan.belum.length;
  if (n == 0) return;
  final tx = context.tx;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kBG2,
      title: Text(tx.tanyaSudahSemua, style: const TextStyle(color: kText)),
      content: Text(tx.tanyaSisaN(n), style: const TextStyle(color: kText, fontSize: 15)),
      actionsOverflowDirection: VerticalDirection.up,
      actionsOverflowButtonSpacing: 4,
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(ctx);
            prov.berhentiPemandu();
          },
          child: Text(tx.tombolSelesaiMain, style: const TextStyle(color: kSub)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(tx.tombolBelumLanjut),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: kGreen, foregroundColor: kBG),
          onPressed: () async {
            Navigator.pop(ctx);
            HapticFeedback.heavyImpact();
            final jml = await prov.selesaikanSemua();
            if (context.mounted) showUndoSnack(context, context.tx.snackTugasSelesai(jml));
          },
          child: Text(tx.tombolYaSemua),
        ),
      ],
    ),
  );
}
