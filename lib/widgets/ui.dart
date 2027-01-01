import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/konteks.dart';
import '../logic/karakter_ops.dart';
import '../logic/today_planner.dart';
import '../providers/planner_provider.dart';
import 'home_screen_colors.dart';

// ── Snackbar dengan tombol BATALKAN ─────────────────────────────────────────

void showUndoSnack(BuildContext context, String pesan) {
  final prov = context.read<PlannerProvider>();
  final tx = context.tx;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(pesan, style: const TextStyle(fontSize: 15)),
    duration: const Duration(seconds: 4),
    // Flutter baru membuat snackbar bertombol tetap tampil sampai ditutup.
    // Di sini cukup 4 detik, dan bisa digeser ke samping.
    persist: false,
    dismissDirection: DismissDirection.horizontal,
    behavior: SnackBarBehavior.floating,
    action: SnackBarAction(
      label: tx.batalkan,
      textColor: kAccent,
      onPressed: () => prov.undo(),
    ),
  ));
}

void showInfoSnack(BuildContext context, String pesan) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(pesan, style: const TextStyle(fontSize: 15)),
    dismissDirection: DismissDirection.horizontal,
    behavior: SnackBarBehavior.floating,
  ));
}

// ── Elemen kecil ────────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionHeader(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(text.toUpperCase(),
                style: const TextStyle(color: kAccent, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const ProgressBar({super.key, required this.value, this.color = kGreen, this.height = 8});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.isNaN ? 0.0 : (value < 0 ? 0.0 : (value > 1 ? 1.0 : value)),
        minHeight: height,
        backgroundColor: kBG3,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

/// Baris progres "nama  stok / target" + bar. Tap untuk ubah stok.
class StokRow extends StatelessWidget {
  final String nama;
  final int stok;
  final int target;
  final String? keterangan;
  final VoidCallback? onTap;
  final Widget? ikon;
  const StokRow({
    super.key,
    required this.nama,
    required this.stok,
    required this.target,
    this.keterangan,
    this.onTap,
    this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    final tercapai = target > 0 && stok >= target;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (ikon != null) ...[ikon!, const SizedBox(width: 10)],
                Expanded(child: Text(nama, style: const TextStyle(color: kText, fontSize: 15))),
                Text(
                  target > 0 ? '${formatAngka(stok)} / ${formatAngka(target)}' : formatAngka(stok),
                  style: TextStyle(color: tercapai ? kGreen : kText, fontSize: 15, fontWeight: FontWeight.w600),
                ),
                if (onTap != null) const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: Icon(Icons.add_circle_outline, color: kSub, size: 20),
                ),
              ],
            ),
            if (target > 0) ...[
              const SizedBox(height: 6),
              ProgressBar(value: stok / target, color: tercapai ? kGreen : kAccent),
            ],
            if (keterangan != null) ...[
              const SizedBox(height: 4),
              Text(keterangan!, style: const TextStyle(color: kSub, fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Sheet: jumlah run (− / +) ───────────────────────────────────────────────

Future<void> showRunsSheet(BuildContext context, TodayTask t) async {
  final prov = context.read<PlannerProvider>();
  final tx = context.tx;
  var nilai = t.runs;
  final batasAtas = max(t.runs * 2, t.runs + 10);

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: kBG2,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.title, style: const TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                t.done ? tx.runsUbahDikerjakan : tx.runsBerapa(t.runs),
                style: const TextStyle(color: kSub, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _BulatButton(icon: Icons.remove, onTap: nilai > 0 ? () => setState(() => nilai--) : null),
                  SizedBox(
                    width: 110,
                    child: Text('$nilai',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kText, fontSize: 44, fontWeight: FontWeight.w700)),
                  ),
                  _BulatButton(icon: Icons.add, onTap: nilai < batasAtas ? () => setState(() => nilai++) : null),
                ],
              ),
              if (t.energiPerRun > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('${formatAngka(nilai * t.energiPerRun)} ⚡',
                      style: const TextStyle(color: kSub, fontSize: 15)),
                ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kSub,
                        minimumSize: const Size.fromHeight(52),
                        side: const BorderSide(color: kBG3),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        prov.aturRuns(t, 0);
                        showUndoSnack(context, tx.snackDilewati(t.title));
                      },
                      child: Text(tx.lewatiHariIni, style: const TextStyle(fontSize: 15)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: kGreen,
                        foregroundColor: kBG,
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        HapticFeedback.mediumImpact();
                        prov.aturRuns(t, nilai);
                        showUndoSnack(context, tx.snackRun(t.title, nilai));
                      },
                      child: Text(tx.simpan, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _BulatButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _BulatButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? kBG : kBG3,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: SizedBox(
          width: 60,
          height: 60,
          child: Icon(icon, color: onTap == null ? kSub : kText, size: 30),
        ),
      ),
    );
  }
}

// ── Sheet: ubah stok ("+ Tambah" / atur total) ──────────────────────────────

Future<void> showStokSheet(
  BuildContext context, {
  required String nama,
  required int stok,
  required int target,
  required Future<void> Function({int? tambah, int? total}) onSimpan,
}) async {
  final tx = context.tx;
  final ctrl = TextEditingController();
  var modeTambah = true;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: kBG2,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final angka = int.tryParse(ctrl.text.trim());
        final hasil = angka == null ? stok : (modeTambah ? max(0, stok + angka) : max(0, angka));
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(nama, style: const TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                target > 0 ? tx.stokSekarangTarget(formatAngka(stok), formatAngka(target)) : tx.stokSekarang(formatAngka(stok)),
                style: const TextStyle(color: kSub, fontSize: 14),
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(tx.modeTambah), icon: const Icon(Icons.add)),
                  ButtonSegment(value: false, label: Text(tx.modeAturTotal), icon: const Icon(Icons.edit)),
                ],
                selected: {modeTambah},
                onSelectionChanged: (v) => setState(() => modeTambah = v.first),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: ctrl,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(signed: true),
                style: const TextStyle(color: kText, fontSize: 24),
                decoration: InputDecoration(
                  hintText: modeTambah ? tx.hintTambah : tx.hintTotal,
                  hintStyle: const TextStyle(color: kSub, fontSize: 18),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (modeTambah) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final n in [1, 5, 10, 50, 100])
                      ActionChip(
                        label: Text('+$n'),
                        onPressed: () => setState(() {
                          final cur = int.tryParse(ctrl.text.trim()) ?? 0;
                          ctrl.text = '${cur + n}';
                        }),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Text(tx.hasilAngka(formatAngka(hasil)), style: const TextStyle(color: kAccent, fontSize: 15)),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: kAccent,
                  foregroundColor: kBG,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: angka == null
                    ? null
                    : () {
                        Navigator.pop(ctx);
                        if (modeTambah) {
                          onSimpan(tambah: angka);
                        } else {
                          onSimpan(total: angka);
                        }
                        showUndoSnack(context, '$nama: ${formatAngka(hasil)}');
                      },
                child: Text(tx.simpan, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
      },
    ),
  );
}

// ── Sheet: energi ekstra ────────────────────────────────────────────────────

Future<void> showEnergiEkstraSheet(BuildContext context) async {
  final prov = context.read<PlannerProvider>();
  final tx = context.tx;
  final ctrl = TextEditingController();

  void tambah(BuildContext ctx, int n) {
    Navigator.pop(ctx);
    prov.tambahEnergiEkstra(n);
    showUndoSnack(context, n >= 0 ? tx.snackEnergiTambah(n) : tx.snackEnergiKurang);
  }

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: kBG2,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tx.energiTambahanJudul,
              style: const TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(tx.energiTambahanIsi,
              style: const TextStyle(color: kSub, fontSize: 14)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in [20, 40, 60, 120])
                ActionChip(label: Text('+$n ⚡', style: const TextStyle(fontSize: 15)), onPressed: () => tambah(ctx, n)),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: kText, fontSize: 20),
            decoration: InputDecoration(
              hintText: tx.jumlahLain,
              hintStyle: const TextStyle(color: kSub),
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (v) {
              final n = int.tryParse(v.trim());
              if (n != null && n > 0) tambah(ctx, n);
            },
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: kAccent,
              foregroundColor: kBG,
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () {
              final n = int.tryParse(ctrl.text.trim());
              if (n != null && n > 0) tambah(ctx, n);
            },
            child: Text(tx.tambahkan, style: const TextStyle(fontSize: 16)),
          ),
          if (prov.state.hariIni.energiEkstra > 0)
            TextButton(
              onPressed: () => tambah(ctx, -prov.state.hariIni.energiEkstra),
              child: Text(tx.hapusEnergiEkstra(prov.state.hariIni.energiEkstra),
                  style: const TextStyle(color: kRed)),
            ),
        ],
      ),
    ),
  );
}

// ── Tambah / update karakter (dipakai tab Planner & import file) ────────────

/// Menambahkan karakter dari JSON planner. Kalau karakternya sudah ada,
/// tanya dulu apakah rencananya mau diperbarui. Mengembalikan true kalau tersimpan.
Future<bool> prosesJsonKarakter(BuildContext context, Map<String, dynamic> json) async {
  final prov = context.read<PlannerProvider>();
  final tx = context.tx;
  final nama = namaKarakterDariJson(json);
  if (!jsonKarakterValid(json)) {
    showInfoSnack(context, tx.dataKarakterTidakDikenali);
    return false;
  }

  if (prov.karakterSudahAda(nama)) {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBG2,
        title: Text(tx.updateRencanaJudul(nama), style: const TextStyle(color: kText)),
        content: Text(
          tx.updateRencanaIsi,
          style: const TextStyle(color: kText, fontSize: 15),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tx.batal, style: const TextStyle(color: kSub))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: kBG),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tx.update),
          ),
        ],
      ),
    );
    if (ok != true) return false;
  }

  final pesan = await prov.simpanKarakterDariJson(json);
  if (context.mounted) showUndoSnack(context, pesan);
  return true;
}

/// Pilih file JSON hasil planner lalu tambahkan / update karakternya.
Future<bool> importKarakterDariFile(BuildContext context) async {
  final prov = context.read<PlannerProvider>();
  final tx = context.tx;
  try {
    final json = await prov.pilihFileKarakter();
    if (json == null || !context.mounted) return false;
    return await prosesJsonKarakter(context, json);
  } catch (_) {
    if (context.mounted) showInfoSnack(context, tx.fileBukanPlanner);
    return false;
  }
}

// ── Icon dari web (arcanist / material) ─────────────────────────────────────

/// Gambar dari web dengan cadangan huruf awal kalau offline / tidak ada.
class IkonWeb extends StatelessWidget {
  final String? url;
  final String nama;
  final double ukuran;
  final bool bulat;
  const IkonWeb({super.key, required this.url, required this.nama, this.ukuran = 40, this.bulat = true});

  @override
  Widget build(BuildContext context) {
    final cadangan = _Inisial(nama: nama, ukuran: ukuran, bulat: bulat);
    if (url == null) return cadangan;
    final radius = BorderRadius.circular(bulat ? ukuran : ukuran * 0.2);
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        width: ukuran,
        height: ukuran,
        color: kBG3,
        child: Image.network(
          url!,
          width: ukuran,
          height: ukuran,
          fit: BoxFit.cover,
          cacheWidth: (ukuran * MediaQuery.devicePixelRatioOf(context)).round(),
          errorBuilder: (_, _, _) => cadangan,
          loadingBuilder: (c, child, p) => p == null ? child : cadangan,
        ),
      ),
    );
  }
}

class _Inisial extends StatelessWidget {
  final String nama;
  final double ukuran;
  final bool bulat;
  const _Inisial({required this.nama, required this.ukuran, required this.bulat});

  static const _warna = [kAccent, kGreen, Color(0xFF7FA7D9), Color(0xFFC98BD6), Color(0xFFE08E6B)];

  @override
  Widget build(BuildContext context) {
    final teks = nama.trim().isEmpty ? '?' : nama.trim().characters.first.toUpperCase();
    final w = _warna[nama.hashCode.abs() % _warna.length];
    return Container(
      width: ukuran,
      height: ukuran,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: w.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(bulat ? ukuran : ukuran * 0.2),
        border: Border.all(color: w.withValues(alpha: 0.5)),
      ),
      child: Text(teks, style: TextStyle(color: w, fontSize: ukuran * 0.45, fontWeight: FontWeight.w700)),
    );
  }
}

/// Icon untuk event (tidak ada gambar resmi): ikon kalender berwarna.
class IkonEvent extends StatelessWidget {
  final String nama;
  final double ukuran;
  final bool aktif;
  const IkonEvent({super.key, required this.nama, this.ukuran = 40, this.aktif = true});

  @override
  Widget build(BuildContext context) {
    final w = aktif ? kAccent : kSub;
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: w.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(ukuran * 0.25),
        border: Border.all(color: w.withValues(alpha: 0.5)),
      ),
      child: Icon(aktif ? Icons.event : Icons.event_busy, color: w, size: ukuran * 0.55),
    );
  }
}
