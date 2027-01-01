import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../services/sistem_service.dart';
import '../widgets/home_screen_colors.dart';
import 'today_screen.dart';

/// "Main di PC": HP jadi layar kedua berisi checklist besar.
/// Layar HP tidak mati sendiri selama layar ini terbuka.
class ModePcScreen extends StatefulWidget {
  const ModePcScreen({super.key});

  @override
  State<ModePcScreen> createState() => _ModePcScreenState();
}

class _ModePcScreenState extends State<ModePcScreen> {
  bool _lihatSelesai = false;

  @override
  void initState() {
    super.initState();
    Sistem.layarTetapNyala(true);
  }

  @override
  void dispose() {
    Sistem.layarTetapNyala(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final plan = context.watch<PlannerProvider>().plan;
    final belum = plan.belum;
    final selesai = plan.tasks.where((t) => t.done).toList();
    final total = plan.tasks.length;

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        title: Text(tx.modePcJudul, style: const TextStyle(color: kText, fontSize: 18)),
        iconTheme: const IconThemeData(color: kText),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.modePcProgres(selesai.length, total),
                    style: const TextStyle(color: kText, fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : selesai.length / total,
                      minHeight: 8,
                      color: kGreen,
                      backgroundColor: kBG3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(tx.modePcPetunjuk, style: const TextStyle(color: kSub, fontSize: 13)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  if (belum.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        tx.pemanduBeresJudul,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kGreen, fontSize: 22, fontWeight: FontWeight.w700),
                      ),
                    ),
                  for (final t in belum) TaskTile(task: t),
                  if (selesai.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => setState(() => _lihatSelesai = !_lihatSelesai),
                      icon: Icon(_lihatSelesai ? Icons.expand_less : Icons.expand_more, color: kSub),
                      label: Text(tx.modePcSudahSelesai(selesai.length), style: const TextStyle(color: kSub)),
                    ),
                  if (_lihatSelesai)
                    for (final t in selesai) TaskTile(task: t),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: belum.isEmpty ? kGreen : kBG3,
                  foregroundColor: belum.isEmpty ? kBG : kText,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                },
                child: Text(tx.tombolSelesaiMain, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
