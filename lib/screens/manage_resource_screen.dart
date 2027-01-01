import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../logic/game_day.dart';
import '../logic/today_planner.dart';
import '../models/resource_model.dart';
import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';

/// Daftar event, target pribadi, dan resource yang hanya dilacak.
class ManageResourceScreen extends StatelessWidget {
  const ManageResourceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final today = prov.gameToday;
    final list = List<Resource>.from(prov.state.resources);

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        title: Text(tx.eventTarget, style: const TextStyle(color: kText, fontSize: 18)),
        iconTheme: const IconThemeData(color: kText),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kAccent,
        foregroundColor: kBG,
        onPressed: () => showResourceDialog(context, null),
        icon: const Icon(Icons.add),
        label: Text(tx.tambah),
      ),
      body: SafeArea(
        child: list.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    tx.resourceKosong,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kSub, fontSize: 15),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                children: [
                  for (final r in list)
                    Card(
                      color: kBG2,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        onTap: () => showResourceDialog(context, r),
                        leading: Icon(_ikon(r, today), color: _warna(r, today)),
                        title: Text(r.nama, style: const TextStyle(color: kText, fontSize: 16)),
                        subtitle: Text(_keterangan(tx, r, today), style: const TextStyle(color: kSub, fontSize: 13)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: kRed),
                          onPressed: () {
                            prov.hapusResource(r.id);
                            showUndoSnack(context, tx.snackDihapus(r.nama));
                          },
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  static IconData _ikon(Resource r, DateTime today) {
    if (r.isEvent) return eventLewat(r, today) ? Icons.event_busy : Icons.event;
    if (r.hanyaDilacak) return Icons.visibility;
    return Icons.flag;
  }

  static Color _warna(Resource r, DateTime today) {
    if (r.isEvent) return eventLewat(r, today) ? kSub : kAccent;
    if (r.hanyaDilacak) return kSub;
    return kGreen;
  }

  static String _keterangan(Teks tx, Resource r, DateTime today) {
    final stok = tx.stokLabel('${formatAngka(r.stok)}${r.target > 0 ? ' / ${formatAngka(r.target)}' : ''}');
    if (r.isEvent) {
      final sisa = sisaHariDeadline(r.deadline!, today);
      final waktu = sisa <= 0 ? tx.sudahBerakhir : tx.berakhirTanggalHari(tanggalTampil(r.deadline!), sisa);
      return '${tx.event} · $waktu · $stok';
    }
    if (r.hanyaDilacak) return '${tx.dilacak} · $stok';
    return '${tx.targetPribadiLabel} · $stok';
  }
}

Future<void> showResourceDialog(BuildContext context, Resource? existing) async {
  final tx = context.tx;
  final prov = context.read<PlannerProvider>();
  final cNama = TextEditingController(text: existing?.nama ?? '');
  final cTarget = TextEditingController(text: existing == null ? '' : '${existing.target}');
  var isEvent = existing?.isEvent ?? false;
  var deadline = existing?.deadline;
  var allIn = existing?.allIn ?? false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        backgroundColor: kBG2,
        title: Text(existing == null ? tx.tambah : tx.ubah, style: const TextStyle(color: kText)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: cNama,
                style: const TextStyle(color: kText, fontSize: 16),
                decoration: InputDecoration(labelText: tx.namaContohKoin),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cTarget,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: kText, fontSize: 16),
                decoration: InputDecoration(
                  labelText: tx.target,
                  helperText: tx.kosongkanDilacak,
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: isEvent,
                title: Text(tx.eventPunyaTanggal, style: const TextStyle(color: kText, fontSize: 15)),
                onChanged: (v) => setState(() {
                  isEvent = v;
                  if (v && deadline == null) {
                    deadline = formatGameDate(prov.gameToday.add(const Duration(days: 14)));
                  }
                }),
              ),
              if (isEvent) ...[
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_month),
                  label: Text(tx.berakhirTitikDua(deadline == null ? '-' : tanggalTampil(deadline!))),
                  onPressed: () async {
                    final awal = DateTime.tryParse(deadline ?? '') ?? prov.gameToday;
                    final pilih = await showDatePicker(
                      context: ctx,
                      initialDate: awal,
                      firstDate: DateTime(2023),
                      lastDate: DateTime(2035),
                      helpText: tx.hariTerakhirEvent,
                    );
                    if (pilih != null) setState(() => deadline = formatGameDate(pilih));
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(tx.tipsShopTutup,
                      style: const TextStyle(color: kSub, fontSize: 12)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: allIn,
                  title: Text(tx.allInKejar, style: const TextStyle(color: kText, fontSize: 15)),
                  subtitle: Text(tx.allInMatiTanggal,
                      style: const TextStyle(color: kSub, fontSize: 12)),
                  onChanged: (v) => setState(() => allIn = v),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tx.batal, style: const TextStyle(color: kSub))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: kBG),
            onPressed: () {
              final nama = cNama.text.trim();
              if (nama.isEmpty) return;
              final r = Resource(
                id: existing?.id ?? const Uuid().v4(),
                nama: nama,
                target: int.tryParse(cTarget.text.trim()) ?? 0,
                stok: existing?.stok ?? 0,
                deadline: isEvent ? deadline : null,
                allIn: isEvent && allIn,
                grup: existing?.grup,
                grupNama: existing?.grupNama,
              );
              prov.simpanResource(r);
              Navigator.pop(ctx);
              showUndoSnack(context, existing == null ? tx.snackDitambahkan(r.nama) : tx.snackDisimpan(r.nama));
            },
            child: Text(tx.simpan),
          ),
        ],
      ),
    ),
  );
}
