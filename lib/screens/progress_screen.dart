import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/target_material_ops.dart';
import '../logic/today_planner.dart';
import '../models/resource_model.dart';
import '../models/stage_task_model.dart';
import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';
import 'hitung_ulang_screen.dart';
import 'stok_item_screen.dart';
import 'history_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final s = prov.state;
    final today = prov.gameToday;

    final eventAktifList = s.resources.where((r) => eventAktif(r, today)).toList()
      ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
    final eventLewatList = s.resources.where((r) => eventLewat(r, today)).toList();
    final targetList = s.resources.where((r) => !r.isEvent && !r.hanyaDilacak).toList();
    final dilacakList = s.resources.where((r) => !r.isEvent && r.hanyaDilacak).toList();
    final eta = prov.perkiraanHariKarakter;

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Text(tx.navProgress, style: const TextStyle(color: kText, fontSize: 22, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: tx.menuRiwayat,
            icon: const Icon(Icons.history, color: kText),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            // ── Stok item & Hitung ulang ──
            Card(
              color: kBG2,
              margin: const EdgeInsets.only(top: 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.inventory_2, color: kAccent, size: 28),
                    title: Text(tx.isiStokItem, style: const TextStyle(color: kText, fontSize: 16)),
                    subtitle: Text(tx.isiStokItemSub, style: const TextStyle(color: kSub, fontSize: 13)),
                    trailing: const Icon(Icons.chevron_right, color: kSub),
                    onTap: () => bukaStokItem(context),
                  ),
                  if (prov.karakter.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.refresh, color: kGreen, size: 28),
                      title: Text(tx.hitungUlangJudul, style: const TextStyle(color: kText, fontSize: 16)),
                      subtitle: Text(tx.hitungUlangSub, style: const TextStyle(color: kSub, fontSize: 13)),
                      onTap: () => bukaHitungUlang(context),
                    ),
                ],
              ),
            ),

            // ── Karakter ──
            if (prov.karakter.isNotEmpty) ...[
              SectionHeader(tx.karakter,
                  trailing: eta == null
                      ? null
                      : Text(eta == 0 ? tx.selesaiPesta : tx.hariLagi(eta),
                          style: const TextStyle(color: kSub, fontSize: 13))),
              for (final c in prov.karakter) _KarakterCard(nama: c.characterNama),
            ],

            // ── Material (satu stok: karakter + tabungan) ──
            if (s.chars.materialTargets.isNotEmpty) ...[
              SectionHeader(tx.material),
              _Kartu(children: [
                for (final m in s.chars.materialTargets)
                  Builder(builder: (context) {
                    final tabungan = tabunganMaterial(s, m.nama);
                    final total = m.target + tabungan;
                    return StokRow(
                      ikon: IkonWeb(url: prov.urlIkonItem(m.nama), nama: m.nama, ukuran: 28, bulat: false),
                      nama: m.nama,
                      stok: m.stok,
                      target: total,
                      keterangan: tabungan > 0
                          ? (m.target > 0
                              ? tx.karakterPlusTabungan(formatAngka(m.target), formatAngka(tabungan))
                              : tx.tabungan)
                          : null,
                      onTap: () => showStokSheet(context,
                          nama: m.nama,
                          stok: m.stok,
                          target: total,
                          onSimpan: ({int? tambah, int? total}) =>
                              prov.ubahStokMaterial(m.nama, tambah: tambah, total: total)),
                    );
                  }),
              ]),
            ],

            // ── Event ──
            if (eventAktifList.isNotEmpty) ...[
              SectionHeader(tx.event),
              _Kartu(children: [for (final r in eventAktifList) _resourceRow(context, r, today)]),
            ],

            // ── Target pribadi ──
            if (targetList.isNotEmpty) ...[
              SectionHeader(tx.targetPribadi),
              _Kartu(children: [for (final r in targetList) _resourceRow(context, r, today)]),
            ],

            // ── Dilacak ──
            if (dilacakList.isNotEmpty) ...[
              SectionHeader(tx.dilacak),
              _Kartu(children: [for (final r in dilacakList) _resourceRow(context, r, today)]),
            ],

            // ── Event lewat ──
            if (eventLewatList.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                    iconColor: kSub,
                    collapsedIconColor: kSub,
                    title: Text(tx.eventSudahBerakhir(eventLewatList.length),
                        style: const TextStyle(color: kSub, fontSize: 14)),
                    children: [for (final r in eventLewatList) _resourceRow(context, r, today)],
                  ),
                ),
              ),

            if (prov.karakter.isEmpty && s.resources.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 48),
                child: Text(tx.belumAdaDilacak,
                    textAlign: TextAlign.center, style: TextStyle(color: kSub, fontSize: 15)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _resourceRow(BuildContext context, Resource r, DateTime today) {
    final prov = context.read<PlannerProvider>();
    final tx = context.tx;
    String? ket;
    if (r.deadline != null) {
      final sisa = sisaHariDeadline(r.deadline!, today);
      ket = sisa <= 0
          ? tx.berakhirTanggal(tanggalTampil(r.deadline!))
          : sisa == 1
              ? tx.hariTerakhir
              : tx.berakhirHariLagiTanggal(sisa, tanggalTampil(r.deadline!)) + (r.allIn ? ' · All-in' : '');
    }
    return StokRow(
      ikon: r.isEvent
          ? IkonEvent(nama: r.grupNama ?? r.nama, ukuran: 28, aktif: !eventLewat(r, today))
          : IkonWeb(url: prov.urlIkonItem(r.nama), nama: r.nama, ukuran: 28, bulat: false),
      nama: r.isEvent && r.grupNama != null && r.grupNama != r.nama ? '${r.nama} · ${r.grupNama}' : r.nama,
      stok: r.stok,
      target: r.target,
      keterangan: ket,
      onTap: () => showStokSheet(context,
          nama: r.nama,
          stok: r.stok,
          target: r.target,
          onSimpan: ({int? tambah, int? total}) => prov.ubahStokResource(r.id, tambah: tambah, total: total)),
    );
  }
}

class _Kartu extends StatelessWidget {
  final List<Widget> children;
  const _Kartu({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: kBG2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(children: children),
      ),
    );
  }
}

class _KarakterCard extends StatelessWidget {
  final String nama;
  const _KarakterCard({required this.nama});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final stages = prov.state.chars.stageTasks.where((s) => s.characterNama == nama).toList();
    final total = stages.fold<int>(0, (s, st) => s + st.totalRuns * st.energiPerRun);
    final sisa = sisaEnergiKarakter(prov.state, nama);
    final persen = total == 0 ? 1.0 : (total - sisa) / total;
    final farming = stages.where((s) => s.kategori == StageKategori.farming).toList();

    return Card(
      color: kBG2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: kSub,
          collapsedIconColor: kSub,
          leading: IkonWeb(url: prov.urlIkonArcanist(nama), nama: nama, ukuran: 44),
          title: Text(nama, style: const TextStyle(color: kText, fontSize: 17, fontWeight: FontWeight.w600)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProgressBar(value: persen, color: persen >= 1 ? kGreen : kAccent),
                const SizedBox(height: 6),
                Text(
                  sisa <= 0 ? tx.semuaStageSelesai : tx.persenSisaEnergi((persen * 100).round(), formatAngka(sisa)),
                  style: const TextStyle(color: kSub, fontSize: 13),
                ),
              ],
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [
            for (final st in stages)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(st.selesai ? Icons.check_circle : Icons.circle_outlined,
                        size: 16, color: st.selesai ? kGreen : kSub),
                    const SizedBox(width: 8),
                    Expanded(child: Text(st.namaStage, style: const TextStyle(color: kText, fontSize: 14))),
                    Text(tx.runDariTotal(st.runsSelesai, st.totalRuns), style: const TextStyle(color: kSub, fontSize: 13)),
                  ],
                ),
              ),
            if (farming.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(tx.catatanFarming,
                    style: TextStyle(color: kSub, fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Buka layar Stok item; kalau ada yang diubah, tawarkan Hitung ulang.
Future<void> bukaStokItem(BuildContext context) async {
  final berubah = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const StokItemScreen()));
  if (berubah != true || !context.mounted) return;
  final prov = context.read<PlannerProvider>();
  if (prov.karakter.isEmpty) return;
  final tx = context.tx;
  final mau = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kBG2,
      title: Text(tx.stokBerubahJudul, style: const TextStyle(color: kText)),
      content: Text(tx.stokBerubahIsi, style: const TextStyle(color: kText, fontSize: 15)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tx.nanti, style: const TextStyle(color: kSub))),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: kGreen, foregroundColor: kBG),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(tx.hitungUlangJudul),
        ),
      ],
    ),
  );
  if (mau == true && context.mounted) await bukaHitungUlang(context);
}

/// Hitung ulang rencana semua karakter dengan stok terbaru.
Future<void> bukaHitungUlang(BuildContext context) async {
  final pesan = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const HitungUlangScreen()));
  if (pesan != null && context.mounted) showUndoSnack(context, pesan);
}
