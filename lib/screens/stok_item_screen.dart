import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/konteks.dart';
import '../logic/hitung_ulang.dart';
import '../logic/today_planner.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';

/// Satu tempat untuk mengisi stok semua item yang dibutuhkan, disalin dari game.
/// Kembali dengan `true` kalau ada stok yang diubah (supaya Progress menawarkan Hitung ulang).
class StokItemScreen extends StatefulWidget {
  const StokItemScreen({super.key});

  @override
  State<StokItemScreen> createState() => _StokItemScreenState();
}

class _StokItemScreenState extends State<StokItemScreen> {
  String _cari = '';
  bool _berubah = false;

  Future<void> _ubah(ItemStok item) async {
    final tx = context.tx;
    final c = TextEditingController(text: '${item.stok}');
    c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
    final nilai = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBG2,
        title: Text(item.nama, style: const TextStyle(color: kText)),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(color: kText, fontSize: 22),
          decoration: InputDecoration(
            labelText: tx.stokDiGame,
            helperText: item.butuh > 0 ? tx.butuhTotal(formatAngka(item.butuh)) : null,
          ),
          onSubmitted: (v) => Navigator.pop(ctx, int.tryParse(v.trim())),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tx.batal, style: const TextStyle(color: kSub))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: kBG),
            onPressed: () => Navigator.pop(ctx, int.tryParse(c.text.trim())),
            child: Text(tx.simpan),
          ),
        ],
      ),
    );
    if (nilai == null || nilai == item.stok || !mounted) return;
    await context.read<PlannerProvider>().aturStokItem(item.nama, nilai);
    _berubah = true;
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final semua = kumpulkanItemStok(prov.state);
    final q = _cari.trim().toLowerCase();
    final items = q.isEmpty ? semua : semua.where((i) => i.nama.toLowerCase().contains(q)).toList();

    final baris = <Widget>[];
    KelompokItem? kelompokTerakhir;
    for (final i in items) {
      if (i.kelompok != kelompokTerakhir) {
        kelompokTerakhir = i.kelompok;
        baris.add(SectionHeader(i.kelompok == KelompokItem.stage ? tx.kelompokStage : tx.kelompokFarming));
      }
      final cukup = i.butuh > 0 && i.stok >= i.butuh;
      baris.add(Card(
        color: kBG2,
        margin: const EdgeInsets.only(bottom: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          onTap: () => _ubah(i),
          leading: IkonWeb(url: prov.urlIkonItem(i.nama), nama: i.nama, ukuran: 36, bulat: false),
          title: Text(i.nama, style: const TextStyle(color: kText, fontSize: 15)),
          subtitle: Text(
            i.butuh > 0 ? tx.butuhTotal(formatAngka(i.butuh)) : tx.bahanCrafting,
            style: TextStyle(color: cukup ? kGreen : kSub, fontSize: 12),
          ),
          trailing: Container(
            constraints: const BoxConstraints(minWidth: 64),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: kBG3, borderRadius: BorderRadius.circular(10)),
            child: Text(
              formatAngka(i.stok),
              textAlign: TextAlign.center,
              style: TextStyle(color: cukup ? kGreen : kText, fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ));
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _berubah);
      },
      child: Scaffold(
        backgroundColor: kBG,
        appBar: AppBar(
          backgroundColor: kBG3,
          iconTheme: const IconThemeData(color: kText),
          title: Text(tx.stokItemJudul, style: const TextStyle(color: kText, fontSize: 18)),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  style: const TextStyle(color: kText),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, color: kSub),
                    hintText: tx.cariItemStok,
                    hintStyle: const TextStyle(color: kSub),
                    filled: true,
                    fillColor: kBG2,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => setState(() => _cari = v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(tx.stokItemPetunjuk, style: const TextStyle(color: kSub, fontSize: 13)),
              ),
              Expanded(
                child: semua.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(tx.stokItemKosong,
                              textAlign: TextAlign.center, style: const TextStyle(color: kSub, fontSize: 15)),
                        ),
                      )
                    : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: baris),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
