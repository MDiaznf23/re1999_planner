import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/game_day.dart';
import '../logic/today_planner.dart';
import '../models/planner_state_model.dart';
import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';


DateTime? _tgl(String s) => DateTime.tryParse(s);

/// Satu baris riwayat: "Aleph · Mountain Echoes II ×3" -> (karakter, judul, run)
class _Item {
  final String? karakter;
  final String judul;
  final String? runs;
  _Item(this.karakter, this.judul, this.runs);

  factory _Item.parse(String s, Set<String> namaKarakter) {
    String? runs;
    var teks = s;
    final m = RegExp(r'\s×(\d+)$').firstMatch(teks);
    if (m != null) {
      runs = m.group(1);
      teks = teks.substring(0, m.start);
    }
    final i = teks.indexOf(' · ');
    if (i > 0 && namaKarakter.contains(teks.substring(0, i))) {
      return _Item(teks.substring(0, i), teks.substring(i + 3), runs);
    }
    return _Item(null, teks, runs);
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final history = prov.state.history;
    final today = prov.gameToday;
    final namaKarakter = {
      ...prov.karakter.map((c) => c.characterNama),
      for (final h in history)
        for (final item in h.items)
          if (item.contains(' · ')) item.substring(0, item.indexOf(' · ')),
    };

    // Hari ini (masih berjalan) di paling atas
    final hariIni = HistoryDay(
      tanggal: formatGameDate(today),
      items: prov.selesaiHariIni,
      energi: prov.energiTerpakaiHariIni,
    );
    final semua = [if (hariIni.items.isNotEmpty) hariIni, ...history];

    // Kelompokkan per bulan
    final widgets = <Widget>[_Ringkasan(history: semua, today: today)];
    String? bulanTerakhir;
    for (final h in semua) {
      final d = _tgl(h.tanggal);
      final kunciBulan = d == null ? '' : '${tx.namaBulan[d.month - 1]} ${d.year}';
      if (kunciBulan != bulanTerakhir) {
        widgets.add(SectionHeader(kunciBulan));
        bulanTerakhir = kunciBulan;
      }
      widgets.add(_KartuHari(
        hari: h,
        berjalan: identical(h, hariIni),
        items: h.items.map((s) => _Item.parse(s, namaKarakter)).toList(),
      ));
    }

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        title: Text(tx.menuRiwayat, style: const TextStyle(color: kText, fontSize: 18)),
        iconTheme: const IconThemeData(color: kText),
      ),
      body: SafeArea(
        child: semua.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    tx.belumAdaRiwayat,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kSub, fontSize: 15),
                  ),
                ),
              )
            : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: widgets),
      ),
    );
  }
}

// ── Ringkasan minggu ini & 30 hari ──────────────────────────────────────────

class _Ringkasan extends StatelessWidget {
  final List<HistoryDay> history;
  final DateTime today;
  const _Ringkasan({required this.history, required this.today});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final aktif = {for (final h in history) if (h.items.isNotEmpty) h.tanggal};
    final senin = DateTime(today.year, today.month, today.day - (today.weekday - 1));
    final minggu = [for (var i = 0; i < 7; i++) DateTime(senin.year, senin.month, senin.day + i)];
    final jmlMinggu = minggu.where((d) => aktif.contains(formatGameDate(d))).length;

    final batas30 = DateTime(today.year, today.month, today.day - 29);
    final dalam30 = history.where((h) {
      final d = _tgl(h.tanggal);
      return d != null && !d.isBefore(batas30);
    }).toList();
    final hari30 = dalam30.where((h) => h.items.isNotEmpty).length;
    final tugas30 = dalam30.fold<int>(0, (s, h) => s + h.items.length);
    final energi30 = dalam30.fold<int>(0, (s, h) => s + h.energi);

    return Card(
      color: kBG2,
      margin: const EdgeInsets.only(top: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tx.mingguIni(jmlMinggu),
                style: const TextStyle(color: kText, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 7; i++)
                  _TitikHari(
                    label: tx.namaHariPendek[i],
                    aktif: aktif.contains(formatGameDate(minggu[i])),
                    hariIni: formatGameDate(minggu[i]) == formatGameDate(today),
                    nanti: minggu[i].isAfter(today),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: kBG3, height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                _Angka(label: tx.hariAktif30, nilai: '$hari30'),
                _Angka(label: tx.tugasSelesaiLabel, nilai: formatAngka(tugas30)),
                _Angka(label: tx.energiDipakaiLabel, nilai: formatAngka(energi30)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TitikHari extends StatelessWidget {
  final String label;
  final bool aktif;
  final bool hariIni;
  final bool nanti;
  const _TitikHari({required this.label, required this.aktif, required this.hariIni, required this.nanti});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: aktif ? kGreen : (nanti ? Colors.transparent : kBG3),
            border: Border.all(color: hariIni ? kAccent : (aktif ? kGreen : kBG3), width: hariIni ? 2 : 1),
          ),
          child: aktif ? const Icon(Icons.check, color: kBG, size: 18) : null,
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: hariIni ? kAccent : kSub, fontSize: 12)),
      ],
    );
  }
}

class _Angka extends StatelessWidget {
  final String label;
  final String nilai;
  const _Angka({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(nilai, style: const TextStyle(color: kText, fontSize: 20, fontWeight: FontWeight.w700)),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: kSub, fontSize: 12)),
        ],
      ),
    );
  }
}

// ── Kartu per hari ──────────────────────────────────────────────────────────

class _KartuHari extends StatefulWidget {
  final HistoryDay hari;
  final bool berjalan;
  final List<_Item> items;
  const _KartuHari({required this.hari, required this.berjalan, required this.items});

  @override
  State<_KartuHari> createState() => _KartuHariState();
}

class _KartuHariState extends State<_KartuHari> {
  static const _batas = 4;
  bool _lengkap = false;

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.read<PlannerProvider>();
    final h = widget.hari;
    final d = _tgl(h.tanggal);
    final items = widget.items;
    final tampil = _lengkap ? items : items.take(_batas).toList();

    return Card(
      color: kBG2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: widget.berjalan ? const BorderSide(color: kAccent) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tanggal
            SizedBox(
              width: 52,
              child: Column(
                children: [
                  Text(d == null ? '?' : '${d.day}',
                      style: const TextStyle(color: kText, fontSize: 26, fontWeight: FontWeight.w700, height: 1.1)),
                  Text(d == null ? '' : tx.namaHari[d.weekday - 1],
                      style: const TextStyle(color: kSub, fontSize: 11)),
                  if (widget.berjalan)
                    Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(tx.hariIniKecil, style: const TextStyle(color: kAccent, fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Isi
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(tx.jumlahTugas(items.length), style: const TextStyle(color: kText, fontSize: 15, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      if (h.energi > 0)
                        Text('${formatAngka(h.energi)} ⚡', style: const TextStyle(color: kSub, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final it in tampil)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          if (it.karakter != null)
                            IkonWeb(url: prov.urlIkonArcanist(it.karakter!), nama: it.karakter!, ukuran: 22)
                          else
                            const SizedBox(
                              width: 22,
                              child: Icon(Icons.check_circle, color: kGreen, size: 18),
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(it.judul,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: kText, fontSize: 14)),
                          ),
                          if (it.runs != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: kBG3, borderRadius: BorderRadius.circular(10)),
                              child: Text('${it.runs}×', style: const TextStyle(color: kSub, fontSize: 12)),
                            ),
                        ],
                      ),
                    ),
                  if (items.length > _batas)
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
                      onPressed: () => setState(() => _lengkap = !_lengkap),
                      child: Text(_lengkap ? tx.sembunyikan : tx.lainnyaJumlah(items.length - _batas)),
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
