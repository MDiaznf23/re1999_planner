import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../logic/game_day.dart';
import '../logic/patch_schedule.dart';
import '../logic/today_planner.dart';
import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/pemandu_ui.dart';
import '../widgets/ui.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final plan = prov.plan;
    final belum = plan.belum;

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tx.navHariIni, style: TextStyle(color: kText, fontSize: 22, fontWeight: FontWeight.w700)),
            Text(_tanggalLabel(tx, prov.gameToday), style: const TextStyle(color: kSub, fontSize: 13)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: kText),
            color: kBG2,
            onSelected: (v) => _menu(context, v),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'riwayat', child: Text(tx.menuRiwayat)),
              PopupMenuItem(value: 'pengaturan', child: Text(tx.menuPengaturan)),
              PopupMenuItem(value: 'reset', child: Text(tx.menuBatalkanSemua, style: const TextStyle(color: kRed))),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  if (prov.pemanduAktif && !plan.semuaSelesai) const KartuPemandu(),
                  if (prov.patchSaatIni != null) _PatchInfo(patch: prov.patchSaatIni!, hari: prov.gameToday),
                  _EnergiCard(plan: plan),
                  for (final p in plan.peringatan) _Peringatan(p),
                  if (!plan.adaTask) const _Kosong(),
                  if (plan.semuaSelesai) _Beres(resetHour: prov.settings.resetHour),
                  ..._daftarTask(context, plan),
                ],
              ),
            ),
            if (belum.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    if (!prov.pemanduAktif) ...[
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kAccent,
                          side: const BorderSide(color: kAccent),
                          minimumSize: const Size(0, 56),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        icon: const Icon(Icons.play_arrow, size: 26),
                        label: Text(tx.tombolMain, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        onPressed: () => bukaPilihanMain(context),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: kGreen,
                          foregroundColor: kBG,
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        icon: const Icon(Icons.done_all, size: 24),
                        label: Text(tx.selesaiSemua(belum.length),
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        onPressed: () async {
                          HapticFeedback.heavyImpact();
                          final n = await context.read<PlannerProvider>().selesaikanSemua();
                          if (context.mounted) showUndoSnack(context, context.tx.snackTugasSelesai(n));
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _daftarTask(BuildContext context, TodayPlan plan) {
    final widgets = <Widget>[];
    for (final sec in TaskSection.values) {
      final tasks = plan.tasks.where((t) => t.section == sec).toList();
      if (tasks.isEmpty) continue;
      final energi = tasks.fold<int>(0, (s, t) => s + t.energi);
      widgets.add(SectionHeader(
        labelSection(context.tx, sec),
        trailing: energi > 0 ? Text('${formatAngka(energi)} ⚡', style: const TextStyle(color: kSub, fontSize: 13)) : null,
      ));
      for (final t in tasks) {
        widgets.add(TaskTile(task: t));
      }
    }
    return widgets;
  }

  void _menu(BuildContext context, String v) {
    switch (v) {
      case 'riwayat':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
      case 'pengaturan':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
      case 'reset':
        context.read<PlannerProvider>().resetHariIni();
        showUndoSnack(context, context.tx.snackSemuaDibatalkan);
    }
  }

  static String _tanggalLabel(Teks tx, DateTime d) =>
      tx.hariGame(tx.namaHari[d.weekday - 1], '${d.day} ${tx.namaBulanPendek[d.month - 1]}', tanggalTampil(formatGameDate(d)));
}

// ── Info patch ──────────────────────────────────────────────────────────────

class _PatchInfo extends StatelessWidget {
  final PatchInfo patch;
  final DateTime hari;
  const _PatchInfo({required this.patch, required this.hari});

  static String _tgl(Teks tx, DateTime d) => '${d.day} ${tx.namaBulanPendek[d.month - 1]}';

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final phase = patch.phase(hari);
    final keP2 = patch.sisaHariKePhase2(hari);
    final sisa = patch.sisaHari(hari);
    final baris2 = keP2 != null
        ? tx.patchKePhase2(_tgl(tx, patch.phase2!), keP2)
        : tx.patchBerakhir(phase, sisa);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
      child: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(Icons.calendar_month, color: kSub, size: 16),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.patchVersi(patch.versi, _tgl(tx, patch.mulai), _tgl(tx, patch.akhir)) +
                        (patch.perkiraan ? tx.perkiraanKurung : ''),
                    style: const TextStyle(color: kText, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Text(baris2, style: const TextStyle(color: kSub, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Kartu energi ────────────────────────────────────────────────────────────

class _EnergiCard extends StatelessWidget {
  final TodayPlan plan;
  const _EnergiCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.read<PlannerProvider>();
    final ekstra = prov.state.hariIni.energiEkstra;
    final dipakai = min(plan.energiTotal, max(0, plan.energiTerpakai));
    return Card(
      color: kBG2,
      margin: const EdgeInsets.only(top: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('⚡', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tx.energiDirencanakan(formatAngka(dipakai), formatAngka(plan.energiTotal)),
                          style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w600)),
                      Text(
                        ekstra > 0
                            ? tx.energiTermasukEkstra(ekstra, formatAngka(plan.energiSisa))
                            : tx.energiSisa(formatAngka(plan.energiSisa)),
                        style: const TextStyle(color: kSub, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: kAccent),
                  onPressed: () => showEnergiEkstraSheet(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(tx.tombolEnergi, style: const TextStyle(fontSize: 14)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ProgressBar(value: plan.energiTotal == 0 ? 0.0 : dipakai / plan.energiTotal, color: kAccent, height: 10),
          ],
        ),
      ),
    );
  }
}

// ── Satu task ───────────────────────────────────────────────────────────────

class TaskTile extends StatelessWidget {
  final TodayTask task;
  const TaskTile({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final t = task;
    final bisaAturRun = t.key != keyWilderness;
    return Opacity(
      opacity: t.done ? 0.55 : 1,
      child: Card(
        color: kBG2,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            HapticFeedback.lightImpact();
            context.read<PlannerProvider>().toggle(t);
            showUndoSnack(context, t.done ? context.tx.snackDibatalkan(t.title) : '✓ ${t.title}');
          },
          onLongPress: bisaAturRun
              ? () {
                  HapticFeedback.mediumImpact();
                  showRunsSheet(context, t);
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
            child: Row(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                  child: Icon(
                    t.done ? Icons.check_circle : Icons.radio_button_unchecked,
                    key: ValueKey(t.done),
                    color: t.done ? kGreen : kSub,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        style: TextStyle(
                          color: kText,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          decoration: t.done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (t.karakter != null) ...[
                            IkonWeb(
                              url: context.read<PlannerProvider>().urlIkonArcanist(t.karakter!),
                              nama: t.karakter!,
                              ukuran: 20,
                            ),
                            const SizedBox(width: 6),
                          ] else if (t.material != null) ...[
                            IkonWeb(
                              url: context.read<PlannerProvider>().urlIkonItem(t.material!),
                              nama: t.material!,
                              ukuran: 20,
                              bulat: false,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Expanded(child: Text(t.subtitle, style: const TextStyle(color: kSub, fontSize: 13))),
                        ],
                      ),
                      if (t.hasilText.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(t.hasilText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: kGreen, fontSize: 13)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (t.key != keyWilderness)
                      Text(t.done && t.runs == 0 ? tx.dilewati : '${t.runs}×',
                          style: const TextStyle(color: kText, fontSize: 20, fontWeight: FontWeight.w700)),
                    if (t.energi > 0)
                      Text('${formatAngka(t.energi)} ⚡', style: const TextStyle(color: kSub, fontSize: 13)),
                    if (t.energi == 0 && t.key != keyWilderness)
                      Text(tx.gratis, style: const TextStyle(color: kSub, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Status ──────────────────────────────────────────────────────────────────

class _Beres extends StatelessWidget {
  final int resetHour;
  const _Beres({required this.resetHour});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    return Card(
      color: kGreen.withValues(alpha: 0.15),
      margin: const EdgeInsets.only(top: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            const Icon(Icons.celebration, color: kGreen, size: 44),
            const SizedBox(height: 8),
            Text(tx.beresHariIni, style: TextStyle(color: kText, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(tx.tugasBaruJam('${resetHour.toString().padLeft(2, '0')}:00'),
                style: const TextStyle(color: kSub, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong();

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Column(
        children: [
          Icon(Icons.event_available, color: kSub, size: 48),
          SizedBox(height: 12),
          Text(tx.kosongJudul, style: TextStyle(color: kText, fontSize: 17, fontWeight: FontWeight.w600)),
          SizedBox(height: 6),
          Text(
            tx.kosongIsi,
            textAlign: TextAlign.center,
            style: TextStyle(color: kSub, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _Peringatan extends StatelessWidget {
  final String text;
  const _Peringatan(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kYellow.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kYellow.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: kYellow, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: kText, fontSize: 13))),
        ],
      ),
    );
  }
}
