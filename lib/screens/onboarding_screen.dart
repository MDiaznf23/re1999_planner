import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import 'settings_screen.dart';

/// Setup sekali di awal: energi harian & jam reset.
/// Kalau ada data dari versi lama, tampilkan ringkasan migrasinya juga.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final s = prov.settings;

    return Scaffold(
      backgroundColor: kBG,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          children: [
            Text(tx.obHalo,
                style: TextStyle(color: kText, fontSize: 26, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              tx.obIntro,
              style: TextStyle(color: kSub, fontSize: 16),
            ),
            if (prov.dariVersiLama) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kGreen.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx.obDataLama,
                        style: TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    for (final c in prov.catatanMigrasi)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('• $c', style: const TextStyle(color: kText, fontSize: 14)),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 28),
            Text(tx.obEnergi, style: const TextStyle(color: kAccent, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            EnergiPicker(nilai: s.energiPerHari, onChanged: (v) => prov.simpanSettings(energiPerHari: v)),
            const SizedBox(height: 28),
            Text(tx.obReset, style: const TextStyle(color: kAccent, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            const ResetSetting(),
            const SizedBox(height: 40),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kAccent,
                foregroundColor: kBG,
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () => prov.simpanSettings(onboardingSelesai: true),
              child: Text(tx.obMulai, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
            Text(tx.obBisaDiubah,
                textAlign: TextAlign.center, style: TextStyle(color: kSub, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
