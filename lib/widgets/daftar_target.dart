import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/konteks.dart';
import '../logic/event_ops.dart';
import '../logic/target_material_ops.dart';
import '../logic/today_planner.dart';
import '../providers/planner_provider.dart';
import '../screens/event_form_screen.dart';
import '../screens/manage_activity_screen.dart';
import '../screens/manage_resource_screen.dart';
import '../screens/tabungan_screen.dart';
import 'home_screen_colors.dart';
import 'navigasi.dart';
import 'ui.dart';

enum _Jenis { karakter, event, pribadi }

/// Satu baris di daftar "Yang sedang dikejar".
class _Item {
  final _Jenis jenis;
  final String judul;
  final String keterangan;
  final double progres;
  final bool selesai;
  final Widget ikon;

  /// Kunci ⭐ (null = tidak bisa diberi bintang, misal event yang selalu didahulukan).
  final String? kunciBintang;
  final VoidCallback onTap;
  final VoidCallback onHapus;

  /// Aksi tambahan di menu ⋮ (misal "Pakai lagi" untuk event yang sudah berakhir).
  final List<(String, VoidCallback)> aksiLain;

  _Item({
    required this.jenis,
    required this.judul,
    required this.keterangan,
    required this.progres,
    required this.selesai,
    required this.ikon,
    required this.kunciBintang,
    required this.onTap,
    required this.onHapus,
    this.aksiLain = const [],
  });
}

/// Bagian "Yang sedang dikejar" di Kelola: satu tombol tambah, daftar dikelompokkan
/// Karakter / Event / Pribadi, dan bagian Selesai yang dihitung dari progres (adaptif).
class DaftarTarget extends StatelessWidget {
  const DaftarTarget({super.key});

  List<_Item> _kumpulkan(BuildContext context, PlannerProvider prov) {
    final tx = context.tx;
    final s = prov.state;
    final today = prov.gameToday;
    final hasil = <_Item>[];

    // Karakter
    for (final c in prov.karakter) {
      final nama = c.characterNama;
      final stages = s.chars.stageTasks.where((st) => st.characterNama == nama).toList();
      final total = stages.fold<int>(0, (a, st) => a + st.totalRuns * st.energiPerRun);
      final sisa = sisaEnergiKarakter(s, nama);
      final persen = total == 0 ? 1.0 : (total - sisa) / total;
      final selesai = sisa <= 0;
      hasil.add(_Item(
        jenis: _Jenis.karakter,
        judul: nama,
        keterangan: selesai
            ? tx.siapUpgrade
            : tx.persenSisaEnergi((persen * 100).round(), formatAngka(sisa)),
        progres: persen,
        selesai: selesai,
        ikon: IkonWeb(url: prov.urlIkonArcanist(nama), nama: nama, ukuran: 40),
        kunciBintang: kunciBintangKarakter(nama),
        onTap: () => mintaPindahTab.value = tabProgress,
        onHapus: () {
          prov.hapusKarakter(c.id);
          showUndoSnack(context, tx.snackDihapus(nama));
        },
        aksiLain: [(tx.perbaruiDiPlanner, () => mintaPindahTab.value = tabPlanner)],
      ));
    }

    // Event
    for (final e in prov.semuaEvent) {
      final tercapai = e.target > 0 && e.koin.every((r) => r.target <= 0 || r.stok >= r.target);
      final sisaHari = sisaHariDeadline(e.deadline, today);
      final progresTeks = e.target > 0 ? '${formatAngka(e.stok)} / ${formatAngka(e.target)}' : formatAngka(e.stok);
      hasil.add(_Item(
        jenis: _Jenis.event,
        judul: e.nama,
        keterangan: !e.aktif
            ? tx.progresBerakhirTanggal(progresTeks, tanggalTampil(e.deadline))
            : tercapai
                ? tx.targetTercapai
                : tx.progresBerakhirLagi(progresTeks, sisaHari),
        progres: e.target > 0 ? min(1.0, e.stok / e.target) : 0,
        selesai: !e.aktif || tercapai,
        ikon: IkonEvent(nama: e.nama, ukuran: 40, aktif: e.aktif),
        kunciBintang: null,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EventFormScreen(awal: formDariEvent(e))),
        ),
        onHapus: () {
          prov.hapusEventDenganKunci(e.kunci);
          showUndoSnack(context, tx.snackDihapus(e.nama));
        },
        aksiLain: [
          if (!e.aktif)
            (
              tx.pakaiLagi,
              () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EventFormScreen(awal: salinEvent(e, prov.deadlineDefault()))),
                  ),
            ),
        ],
      ));
    }

    // Pribadi: tabungan material (stok bersama karakter)
    for (final t in s.targetMaterial) {
      final stok = s.chars.getMaterialTarget(t.material)?.stok ?? 0;
      final total = totalTargetMaterial(s, t.material);
      final untukKarakter = s.chars.getMaterialTarget(t.material)?.target ?? 0;
      final angka = '${formatAngka(stok)} / ${formatAngka(total)}';
      hasil.add(_Item(
        jenis: _Jenis.pribadi,
        judul: t.material,
        keterangan: untukKarakter > 0
            ? tx.ketMaterialBersama(angka, formatAngka(untukKarakter), formatAngka(tabunganMaterial(s, t.material)))
            : angka,
        progres: total <= 0 ? 1.0 : min(1.0, stok / total),
        selesai: stok >= total,
        ikon: IkonWeb(url: prov.urlIkonItem(t.material), nama: t.material, ukuran: 40, bulat: false),
        kunciBintang: kunciBintangTabungan(t.id),
        onTap: () => bukaUbahTabungan(context, t),
        onHapus: () {
          prov.hapusTabungan(t.id);
          showUndoSnack(context, tx.snackTabunganDihapus(t.material));
        },
      ));
    }

    // Pribadi: target lain (misal Thoughts in Entirety dari Pneuma, atau buatan sendiri)
    for (final r in s.resources.where((r) => !r.isEvent && !r.hanyaDilacak)) {
      final ikonUrl = prov.urlIkonItem(r.nama);
      hasil.add(_Item(
        jenis: _Jenis.pribadi,
        judul: r.nama,
        keterangan: '${formatAngka(r.stok)} / ${formatAngka(r.target)}',
        progres: min(1.0, r.stok / r.target),
        selesai: r.stok >= r.target,
        ikon: ikonUrl != null
            ? IkonWeb(url: ikonUrl, nama: r.nama, ukuran: 40, bulat: false)
            : const SizedBox(width: 40, height: 40, child: Icon(Icons.flag, color: kAccent, size: 28)),
        kunciBintang: kunciBintangResource(r.id),
        onTap: () => showResourceDialog(context, r),
        onHapus: () {
          prov.hapusResource(r.id);
          showUndoSnack(context, tx.snackDihapus(r.nama));
        },
      ));
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final semua = _kumpulkan(context, prov);
    final aktif = semua.where((i) => !i.selesai).toList();
    final selesai = semua.where((i) => i.selesai).toList();

    // ⭐ di atas dalam tiap kelompok
    List<_Item> kelompok(_Jenis j) => aktif.where((i) => i.jenis == j).toList()
      ..sort((a, b) {
        final ba = a.kunciBintang != null && prov.berbintang(a.kunciBintang!);
        final bb = b.kunciBintang != null && prov.berbintang(b.kunciBintang!);
        return ba == bb ? 0 : (ba ? -1 : 1);
      });

    final grup = [
      (tx.grupKarakter, kelompok(_Jenis.karakter)),
      (tx.grupEvent, kelompok(_Jenis.event)),
      (tx.grupPribadi, kelompok(_Jenis.pribadi)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(tx.sedangDikejar),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: kAccent,
            foregroundColor: kBG,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: const Icon(Icons.add),
          label: Text(tx.tambahTarget, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          onPressed: () => bukaTambahTarget(context),
        ),
        if (aktif.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(tx.belumAdaTarget, textAlign: TextAlign.center, style: const TextStyle(color: kSub, fontSize: 14)),
          ),
        for (final (judul, items) in grup)
          if (items.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
              child: Text(
                judul.toUpperCase(),
                style: const TextStyle(color: kSub, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.8),
              ),
            ),
            _Kartu(children: [for (final i in items) _Baris(item: i)]),
          ],
        if (selesai.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            color: kBG2,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                iconColor: kSub,
                collapsedIconColor: kSub,
                leading: const Icon(Icons.check_circle, color: kGreen),
                title: Text(tx.selesaiJumlah(selesai.length), style: const TextStyle(color: kText, fontSize: 15)),
                subtitle: Text(tx.selesaiPenjelasan, style: const TextStyle(color: kSub, fontSize: 12)),
                children: [for (final i in selesai) _Baris(item: i)],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Kartu extends StatelessWidget {
  final List<Widget> children;
  const _Kartu({required this.children});

  @override
  Widget build(BuildContext context) => Card(
        color: kBG2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Column(children: children),
      );
}

class _Baris extends StatelessWidget {
  final _Item item;
  const _Baris({required this.item});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.read<PlannerProvider>();
    final i = item;
    final bintang = i.kunciBintang != null && prov.berbintang(i.kunciBintang!);
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      leading: i.ikon,
      title: Row(
        children: [
          Flexible(
            child: Text(
              i.judul,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: kText, fontSize: 16),
            ),
          ),
          if (bintang) ...[
            const SizedBox(width: 6),
            const Icon(Icons.star_rounded, color: kYellow, size: 18),
          ],
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(i.keterangan, style: TextStyle(color: i.selesai ? kGreen : kSub, fontSize: 13)),
            const SizedBox(height: 6),
            ProgressBar(value: i.progres, color: i.selesai ? kGreen : kAccent, height: 5),
          ],
        ),
      ),
      onTap: i.onTap,
      trailing: PopupMenuButton<VoidCallback>(
        icon: const Icon(Icons.more_vert, color: kSub),
        color: kBG3,
        onSelected: (aksi) => aksi(),
        itemBuilder: (_) => [
          if (i.kunciBintang != null)
            PopupMenuItem(
              value: () => prov.aturBintang(i.kunciBintang!, !bintang),
              child: Text(bintang ? tx.hapusPrioritas : tx.jadikanPrioritas, style: const TextStyle(color: kText)),
            ),
          for (final (label, aksi) in i.aksiLain)
            PopupMenuItem(value: aksi, child: Text(label, style: const TextStyle(color: kText))),
          PopupMenuItem(value: i.onHapus, child: Text(tx.hapus, style: const TextStyle(color: kRed))),
        ],
      ),
    );
  }
}

/// "＋ Tambah target": tanya dulu mau kejar apa.
Future<void> bukaTambahTarget(BuildContext context) async {
  final tx = context.tx;
  final prov = context.read<PlannerProvider>();
  final adaWebView = Platform.isAndroid || Platform.isIOS;

  Widget pilihan(IconData ikon, Color warna, String judul, String sub, VoidCallback aksi) => ListTile(
        leading: Icon(ikon, color: warna, size: 30),
        title: Text(judul, style: const TextStyle(color: kText, fontSize: 16)),
        subtitle: Text(sub, style: const TextStyle(color: kSub, fontSize: 13)),
        onTap: aksi,
      );

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: kBG2,
    showDragHandle: true,
    // Boleh lebih tinggi dari setengah layar, dan bisa di-scroll kalau layar kecil.
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(tx.mauKejarApa, style: const TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.w700)),
          ),
          pilihan(Icons.person_add_alt_1, kAccent, tx.pilihKarakter,
              adaWebView ? tx.pilihKarakterSub : tx.pilihKarakterSubFile, () {
            Navigator.pop(ctx);
            if (adaWebView) {
              mintaPindahTab.value = tabPlanner;
            } else {
              importKarakterDariFile(context);
            }
          }),
          pilihan(
            Icons.event,
            kYellow,
            tx.pilihEvent,
            prov.patchSaatIni == null ? tx.tambahEventManual : tx.tambahEventOtomatis(prov.patchSaatIni!.versi),
            () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const EventFormScreen()));
            },
          ),
          pilihan(Icons.inventory_2, kGreen, tx.pilihMaterial, tx.pilihMaterialSub, () {
            Navigator.pop(ctx);
            bukaTambahTabungan(context);
          }),
          pilihan(Icons.edit_note, kSub, tx.pilihLainnya, tx.pilihLainnyaSub, () async {
            Navigator.pop(ctx);
            final sebelum = prov.state.resources.length;
            await showResourceDialog(context, null);
            if (!context.mounted || prov.state.resources.length <= sebelum) return;
            // Target baru perlu cara mendapatkannya.
            showInfoSnack(context, tx.lainnyaTambahAktivitas);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageActivityScreen()));
          }),
          const SizedBox(height: 8),
        ],
      ),
      ),
    ),
  );
}
