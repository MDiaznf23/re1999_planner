import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/daftar_target.dart';
import '../widgets/ui.dart';
import 'manage_activity_screen.dart';
import 'manage_resource_screen.dart';
import 'settings_screen.dart';

class KelolaScreen extends StatelessWidget {
  const KelolaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final s = prov.state;

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Text(tx.navKelola, style: const TextStyle(color: kText, fontSize: 22, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            // ── Yang sedang dikejar (karakter, event, pribadi) ──
            const DaftarTarget(),

            // ── Lanjutan (jarang dibutuhkan) ──
            SectionHeader(tx.lanjutan),
            Card(
              color: kBG2,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.bolt, color: kSub),
                    title: Text(tx.aktivitas, style: const TextStyle(color: kText, fontSize: 16)),
                    subtitle: Text(tx.aktivitasSub(s.activities.length),
                        style: const TextStyle(color: kSub, fontSize: 13)),
                    trailing: const Icon(Icons.chevron_right, color: kSub),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageActivityScreen())),
                  ),
                  ListTile(
                    leading: const Icon(Icons.inventory, color: kSub),
                    title: Text(tx.semuaItemStok, style: const TextStyle(color: kText, fontSize: 16)),
                    subtitle: Text(tx.semuaItemStokSub, style: const TextStyle(color: kSub, fontSize: 13)),
                    trailing: const Icon(Icons.chevron_right, color: kSub),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageResourceScreen())),
                  ),
                  ListTile(
                    leading: const Icon(Icons.file_open, color: kSub),
                    title: Text(tx.importFileJson, style: const TextStyle(color: kText, fontSize: 16)),
                    subtitle: Text(tx.importFileCadangan, style: const TextStyle(color: kSub, fontSize: 13)),
                    onTap: () => importKarakterDariFile(context),
                  ),
                ],
              ),
            ),

            // ── Lainnya ──
            SectionHeader(tx.lainnya),
            Card(
              color: kBG2,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.settings, color: kSub),
                    title: Text(tx.menuPengaturan, style: const TextStyle(color: kText, fontSize: 16)),
                    subtitle: Text(tx.pengaturanSub(s.settings.energiPerHari, s.settings.resetHour),
                        style: const TextStyle(color: kSub, fontSize: 13)),
                    trailing: const Icon(Icons.chevron_right, color: kSub),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                  ),
                  ListTile(
                    leading: const Icon(Icons.save_alt, color: kAccent),
                    title: Text(tx.cadanganSimpan, style: const TextStyle(color: kText, fontSize: 16)),
                    subtitle: Text(tx.cadanganSimpanSub, style: const TextStyle(color: kSub, fontSize: 13)),
                    onTap: () async {
                      final path = await context.read<PlannerProvider>().eksporCadangan();
                      if (context.mounted) showInfoSnack(context, path != null ? context.tx.tersimpan : context.tx.dibatalkan);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.restore, color: kAccent),
                    title: Text(tx.cadanganPulihkan, style: const TextStyle(color: kText, fontSize: 16)),
                    subtitle: Text(tx.cadanganPulihkanSub, style: const TextStyle(color: kSub, fontSize: 13)),
                    onTap: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: kBG2,
                          title: Text(ctx.tx.cadanganPulihkanTanya, style: const TextStyle(color: kText)),
                          content: Text(ctx.tx.cadanganPulihkanIsi, style: const TextStyle(color: kText)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(ctx.tx.batal, style: const TextStyle(color: kSub)),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(ctx.tx.pilihFile),
                            ),
                          ],
                        ),
                      );
                      if (ok != true || !context.mounted) return;
                      final pesan = await context.read<PlannerProvider>().imporCadangan();
                      if (pesan != null && context.mounted) showUndoSnack(context, pesan);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
