import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../logic/target_material_ops.dart';
import '../logic/today_planner.dart';
import '../models/activity_model.dart';
import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';
import 'tabungan_screen.dart';

/// Aktivitas = sesuatu yang dikerjakan di game dan menghasilkan resource
/// (stage event, Pneuma Analysis, dll). Urutan = prioritas kalau energi tidak cukup.
class ManageActivityScreen extends StatelessWidget {
  const ManageActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final activities = List<Activity>.from(prov.state.activities)..sort((a, b) => a.prioritas.compareTo(b.prioritas));

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        title: Text(tx.aktivitas, style: const TextStyle(color: kText, fontSize: 18)),
        iconTheme: const IconThemeData(color: kText),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kAccent,
        foregroundColor: kBG,
        onPressed: () => _pilihJenis(context),
        icon: const Icon(Icons.add),
        label: Text(tx.tambah),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (prov.usulanKonversiAktivitas.isNotEmpty) const _BannerKonversi(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                tx.aktivitasPrioritasInfo,
                style: const TextStyle(color: kSub, fontSize: 13),
              ),
            ),
            Expanded(
              child: ReorderableListView.builder(
                // Pegangan geser hanya ikon ☰ di kanan (tanpa ini muncul dua).
                buildDefaultDragHandles: false,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                itemCount: activities.length,
                onReorderItem: (o, n) => context.read<PlannerProvider>().urutkanActivity(o, n),
                itemBuilder: (context, i) {
                  final a = activities[i];
                  final hasil = a.hasil.map((h) {
                    final r = prov.state.resourceById(h.resourceId);
                    return '+${formatAngka(h.jumlahPerRound)} ${r?.nama ?? '?'}';
                  }).join(', ');
                  final biaya = a.isGratis
                      ? '${tx.gratisLabel}${a.maxRoundPerHari != null ? tx.xPerHari(a.maxRoundPerHari!) : ''}'
                      : '${a.energiPerRound} ⚡/run${a.maxRoundPerHari != null ? tx.maksXPerHari(a.maxRoundPerHari!) : ''}';
                  return Card(
                    key: ValueKey(a.id),
                    color: kBG2,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () => _showEditDialog(context, a),
                      title: Text(a.nama, style: const TextStyle(color: kText, fontSize: 16)),
                      subtitle: Text('$biaya\n$hasil', style: const TextStyle(color: kSub, fontSize: 13)),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: kRed),
                            onPressed: () {
                              prov.hapusActivity(a.id);
                              showUndoSnack(context, tx.snackDihapus(a.nama));
                            },
                          ),
                          ReorderableDragStartListener(
                            index: i,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(Icons.drag_handle, color: kSub),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _pilihJenis(BuildContext context) {
    final tx = context.tx;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: kBG2,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.inventory_2, color: kGreen),
              title: Text(tx.tabunganMaterial, style: const TextStyle(color: kText, fontSize: 16)),
              subtitle: Text(tx.tabunganMaterialSub,
                  style: const TextStyle(color: kSub, fontSize: 13)),
              onTap: () {
                Navigator.pop(ctx);
                bukaTambahTabungan(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.psychology, color: kAccent),
              title: const Text('Pneuma Analysis', style: TextStyle(color: kText, fontSize: 16)),
              subtitle: Text(tx.pneumaSub,
                  style: const TextStyle(color: kSub, fontSize: 13)),
              onTap: () {
                Navigator.pop(ctx);
                _templatePneuma(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note, color: kSub),
              title: Text(tx.aktivitasCustom, style: const TextStyle(color: kText, fontSize: 16)),
              subtitle: Text(tx.aktivitasCustomSub, style: const TextStyle(color: kSub, fontSize: 13)),
              onTap: () {
                Navigator.pop(ctx);
                _showEditDialog(context, null);
              },
            ),
          ],
        ),
      ),
        ),
    );
  }

  void _templatePneuma(BuildContext context) => bukaPneuma(context);

  void _showEditDialog(BuildContext context, Activity? existing) {
    final tx = context.tx;
    final prov = context.read<PlannerProvider>();
    final resources = prov.state.resources;
    final cNama = TextEditingController(text: existing?.nama ?? '');
    final cEnergi = TextEditingController(text: existing == null ? '' : '${existing.energiPerRound}');
    final cMax = TextEditingController(text: existing?.maxRoundPerHari?.toString() ?? '');
    final cHasil = {
      for (final r in resources)
        r.id: TextEditingController(
          text: () {
            for (final h in existing?.hasil ?? const <ActivityResult>[]) {
              if (h.resourceId == r.id) return '${h.jumlahPerRound}';
            }
            return '';
          }(),
        ),
    };

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBG2,
        title: Text(existing == null ? tx.tambahAktivitas : tx.ubahAktivitas, style: const TextStyle(color: kText)),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: cNama,
                  style: const TextStyle(color: kText, fontSize: 16),
                  decoration: InputDecoration(labelText: tx.namaContohStage),
                ),
                TextField(
                  controller: cEnergi,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: kText, fontSize: 16),
                  decoration: InputDecoration(labelText: tx.energiPerRunPanjang, helperText: tx.nolGratisPneuma),
                ),
                TextField(
                  controller: cMax,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: kText, fontSize: 16),
                  decoration: InputDecoration(labelText: tx.maksRunPerHari, helperText: tx.kosongkanTanpaBatas),
                ),
                const SizedBox(height: 16),
                Text(tx.hasilPerRun, style: const TextStyle(color: kAccent, fontSize: 14, fontWeight: FontWeight.w600)),
                if (resources.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(tx.belumAdaEventTarget,
                        style: const TextStyle(color: kRed, fontSize: 13)),
                  ),
                for (final r in resources)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Expanded(child: Text(r.nama, style: const TextStyle(color: kText, fontSize: 15))),
                        SizedBox(
                          width: 90,
                          child: TextField(
                            controller: cHasil[r.id],
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: kText, fontSize: 15),
                            decoration: const InputDecoration(isDense: true, hintText: '0'),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tx.batal, style: const TextStyle(color: kSub))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: kBG),
            onPressed: () {
              final nama = cNama.text.trim();
              if (nama.isEmpty) return;
              final hasil = <ActivityResult>[];
              cHasil.forEach((id, c) {
                final n = int.tryParse(c.text.trim()) ?? 0;
                if (n > 0) hasil.add(ActivityResult(resourceId: id, jumlahPerRound: n));
              });
              final a = Activity(
                id: existing?.id ?? const Uuid().v4(),
                nama: nama,
                energiPerRound: int.tryParse(cEnergi.text.trim()) ?? 0,
                hasil: hasil,
                prioritas: existing?.prioritas ?? 0,
                maxRoundPerHari: int.tryParse(cMax.text.trim()),
              );
              prov.simpanActivity(a);
              Navigator.pop(ctx);
              showUndoSnack(context, existing == null ? tx.snackDitambahkan(a.nama) : tx.snackDisimpan(a.nama));
            },
            child: Text(tx.simpan),
          ),
        ],
      ),
    );
  }
}

// ── Banner: ubah aktivitas lama ke versi standar ────────────────────────────

class _BannerKonversi extends StatelessWidget {
  const _BannerKonversi();

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final usulan = prov.usulanKonversiAktivitas;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
      decoration: BoxDecoration(
        color: kGreen.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kGreen.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tx.nAktivitasStandar(usulan.length),
              style: const TextStyle(color: kText, fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            tx.konversiPenjelasan,
            style: const TextStyle(color: kText, fontSize: 13),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _daftar(context),
              child: Text(tx.lihatUbah),
            ),
          ),
        ],
      ),
    );
  }

  void _daftar(BuildContext context) {
    final tx = context.tx;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: kBG2,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => Consumer<PlannerProvider>(
        builder: (ctx, prov, _) {
          final usulan = prov.usulanKonversiAktivitas;
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              children: [
                if (usulan.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(tx.semuaSudahDiubah, textAlign: TextAlign.center, style: const TextStyle(color: kText, fontSize: 16)),
                  ),
                for (final u in usulan)
                  ListTile(
                    leading: u.pneuma
                        ? IkonWeb(url: prov.urlIkonItem(namaThoughtsEntirety), nama: 'Pneuma', ukuran: 36, bulat: false)
                        : IkonWeb(url: prov.urlIkonItem(u.material!), nama: u.material!, ukuran: 36, bulat: false),
                    title: Text(u.aktivitas.nama, style: const TextStyle(color: kText, fontSize: 15)),
                    subtitle: Text(
                      u.pneuma
                          ? tx.namaResmiPneuma
                          : '→ ${u.stage!.nama} · ${u.material}${u.dipakaiKarakter ? tx.materialJugaKarakter : ''}',
                      style: TextStyle(color: u.dipakaiKarakter ? kYellow : kSub, fontSize: 13),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: kSub),
                    onTap: () => u.pneuma ? _pneuma(ctx) : _konversi(ctx, u),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _pneuma(BuildContext context) {
    context.read<PlannerProvider>().ubahPneumaKeNamaResmi();
    showUndoSnack(context, context.tx.snackNamaPneuma);
  }

  void _konversi(BuildContext context, UsulanKonversi u) {
    final tx = context.tx;
    final prov = context.read<PlannerProvider>();
    final stokBersama = prov.state.chars.getMaterialTarget(u.material!)?.stok ?? 0;
    final stokLama = u.resourceLama?.stok ?? 0;
    final karakter = prov.state.chars.getMaterialTarget(u.material!)?.target ?? 0;
    final cJumlah = TextEditingController(
        text: '${u.dipakaiKarakter ? 0 : (u.resourceLama?.target ?? 0)}');
    final cStok = TextEditingController(text: '${stokBersama > stokLama ? stokBersama : stokLama}');
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBG2,
        title: Text(u.aktivitas.nama, style: const TextStyle(color: kText)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tx.digantiTabungan(u.material!, u.stage!.nama, u.stage!.energi, u.stage!.dropPerRun[u.material]!.toStringAsFixed(0)),
                style: const TextStyle(color: kText, fontSize: 14),
              ),
              if (u.dipakaiKarakter)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    tx.karakterSudahMengejar(formatAngka(karakter), u.material!),
                    style: const TextStyle(color: kYellow, fontSize: 13),
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: cJumlah,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: kText, fontSize: 18),
                decoration: InputDecoration(labelText: tx.tabunganDiAtas),
              ),
              TextField(
                controller: cStok,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: kText, fontSize: 18),
                decoration: InputDecoration(labelText: tx.stokDiGame),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tx.batal, style: const TextStyle(color: kSub))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kGreen, foregroundColor: kBG),
            onPressed: () {
              prov.konversiAktivitas(u,
                  jumlah: int.tryParse(cJumlah.text.trim()) ?? 0, stok: int.tryParse(cStok.text.trim()));
              Navigator.pop(ctx);
              showUndoSnack(context, '${u.aktivitas.nama} → ${u.stage!.nama}');
            },
            child: Text(tx.ubah),
          ),
        ],
      ),
    );
  }
}
