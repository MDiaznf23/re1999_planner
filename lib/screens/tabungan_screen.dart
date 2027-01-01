import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/katalog.dart';
import '../logic/target_material_ops.dart';
import '../logic/today_planner.dart';
import '../models/target_material_model.dart';
import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';

/// Daftar tabungan material (target material pribadi).
class TabunganScreen extends StatelessWidget {
  const TabunganScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final s = prov.state;
    final daftar = s.targetMaterial;

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        title: Text(tx.tabunganMaterial, style: const TextStyle(color: kText, fontSize: 18)),
        iconTheme: const IconThemeData(color: kText),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kAccent,
        foregroundColor: kBG,
        onPressed: () => bukaTambahTabungan(context),
        icon: const Icon(Icons.add),
        label: Text(tx.tambah),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Text(
              tx.tabunganPenjelasan,
              style: const TextStyle(color: kSub, fontSize: 13),
            ),
            const SizedBox(height: 12),
            if (daftar.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: 40),
                child: Text(tx.tabunganKosong,
                    textAlign: TextAlign.center, style: const TextStyle(color: kSub, fontSize: 15)),
              ),
            for (final t in daftar) _TabunganTile(t: t),
          ],
        ),
      ),
    );
  }
}

class _TabunganTile extends StatelessWidget {
  final TargetMaterial t;
  const _TabunganTile({required this.t});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.read<PlannerProvider>();
    final s = prov.state;
    final stok = s.chars.getMaterialTarget(t.material)?.stok ?? 0;
    final karakter = s.chars.getMaterialTarget(t.material)?.target ?? 0;
    final total = totalTargetMaterial(s, t.material);
    return Card(
      color: kBG2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
        child: Column(
          children: [
            StokRow(
              ikon: IkonWeb(url: prov.urlIkonItem(t.material), nama: t.material, ukuran: 32, bulat: false),
              nama: t.material,
              stok: stok,
              target: total,
              keterangan: (karakter > 0 ? tx.ketKarakterPlus(formatAngka(karakter)) : '') +
                  tx.ketTabunganStage(formatAngka(t.jumlah), t.stage, t.energi),
              onTap: () => showStokSheet(context,
                  nama: t.material,
                  stok: stok,
                  target: total,
                  onSimpan: ({int? tambah, int? total}) => prov.ubahStokMaterial(t.material, tambah: tambah, total: total)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _ubah(context),
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(tx.ubah),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: kRed),
                  onPressed: () {
                    prov.hapusTabungan(t.id);
                    showUndoSnack(context, tx.snackTabunganDihapus(t.material));
                  },
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(tx.hapus),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _ubah(BuildContext context) => bukaUbahTabungan(context, t);
}

/// Pasang Pneuma Analysis (target Thoughts in Entirety).
void bukaPneuma(BuildContext context, {bool fokusElement = false}) {
  final tx = context.tx;
  final prov = context.read<PlannerProvider>();
  // Isi awal: target yang sudah ada (kalau Pneuma pernah dipasang).
  int? targetLama(String nama) {
    for (final r in prov.state.resources) {
      if (r.nama == nama) return r.target;
    }
    return null;
  }

  final cEnt = TextEditingController(text: '${targetLama(namaThoughtsEntirety) ?? 300}');
  final cEle = TextEditingController(text: '${targetLama(namaThoughtElement) ?? 0}');
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kBG2,
      title: const Text('Pneuma Analysis', style: TextStyle(color: kText)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tx.pneumaPenjelasan,
              style: const TextStyle(color: kText, fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cEnt,
              autofocus: !fokusElement,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: kText, fontSize: 18),
              decoration: InputDecoration(labelText: tx.targetThoughts),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: cEle,
              autofocus: fokusElement,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: kText, fontSize: 18),
              decoration: InputDecoration(labelText: tx.targetElement, helperText: tx.targetElementBantu),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tx.batal, style: const TextStyle(color: kSub))),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: kAccent, foregroundColor: kBG),
          onPressed: () {
            prov.pasangPneuma(
              int.tryParse(cEnt.text.trim()) ?? 0,
              targetElement: int.tryParse(cEle.text.trim()) ?? 0,
            );
            Navigator.pop(ctx);
            showUndoSnack(context, tx.snackPneumaDipasang);
          },
          child: Text(tx.pasang),
        ),
      ],
    ),
  );
}

// ── Tambah: pilih material ──────────────────────────────────────────────────

Future<void> bukaTambahTabungan(BuildContext context) async {
  final prov = context.read<PlannerProvider>();
  final tx = context.tx;
  if (!prov.katalog.tersedia) {
    showInfoSnack(context, tx.ambilDataStage);
    await prov.perbaruiJadwal();
    if (!context.mounted) return;
    if (!prov.katalog.tersedia) {
      showInfoSnack(context, tx.butuhInternetStage);
      return;
    }
  }
  final material = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const _PilihMaterial()));
  if (material == _pilihanPneuma || material == _pilihanElement) {
    if (context.mounted) bukaPneuma(context, fokusElement: material == _pilihanElement);
    return;
  }
  if (material == null || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: kBG2,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _FormTabungan(material: material),
  );
}

/// Hasil khusus dari pencarian material: Thoughts in Entirety lewat Pneuma Analysis.
const _pilihanPneuma = '__pneuma__';
const _pilihanElement = '__pneuma_element__';

/// Ubah tabungan yang sudah ada (dipakai juga dari daftar Target di Kelola).
void bukaUbahTabungan(BuildContext context, TargetMaterial t) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: kBG2,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _FormTabungan(material: t.material, awal: t),
  );
}

class _PilihMaterial extends StatefulWidget {
  const _PilihMaterial();

  @override
  State<_PilihMaterial> createState() => _PilihMaterialState();
}

class _PilihMaterialState extends State<_PilihMaterial> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.read<PlannerProvider>();
    final semua = prov.katalog.semuaMaterial;
    final q = _cari.trim().toLowerCase();
    final hasil = q.isEmpty ? semua : semua.where((m) => m.toLowerCase().contains(q)).toList();
    // Thoughts in Entirety bukan drop stage biasa (dari Pneuma Analysis), jadi ditambahkan sendiri.
    final tampilPneuma = q.isEmpty || ['thought', 'entire', 'pneuma'].any((k) => k.contains(q) || q.contains(k));
    final tampilElement = q.isEmpty || ['thought', 'element', 'pneuma'].any((k) => k.contains(q) || q.contains(k));
    final khusus = [
      if (tampilPneuma) (namaThoughtsEntirety, tx.pneumaDiPencarian, _pilihanPneuma),
      if (tampilElement) (namaThoughtElement, tx.elementDiPencarian, _pilihanElement),
    ];

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        iconTheme: const IconThemeData(color: kText),
        title: TextField(
          autofocus: true,
          style: const TextStyle(color: kText, fontSize: 17),
          decoration: InputDecoration(
            hintText: tx.cariMaterial,
            hintStyle: const TextStyle(color: kSub),
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _cari = v),
        ),
      ),
      body: ListView.builder(
        itemCount: hasil.length + khusus.length,
        itemBuilder: (_, indeks) {
          // Hasil Pneuma Analysis (bukan drop stage biasa) di atas.
          if (indeks < khusus.length) {
            final (nama, sub, kode) = khusus[indeks];
            final url = prov.urlIkonItem(nama);
            return ListTile(
              leading: url != null
                  ? IkonWeb(url: url, nama: nama, ukuran: 40, bulat: false)
                  : const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(Icons.psychology_alt, color: kAccent, size: 32),
                    ),
              title: Text(nama, style: const TextStyle(color: kText, fontSize: 16)),
              subtitle: Text(sub, style: const TextStyle(color: kSub, fontSize: 13)),
              onTap: () => Navigator.pop(context, kode),
            );
          }
          final m = hasil[indeks - khusus.length];
          final terbaik = prov.katalog.kandidat(m).first;
          final stok = prov.state.chars.getMaterialTarget(m)?.stok;
          return ListTile(
            leading: IkonWeb(url: prov.urlIkonItem(m), nama: m, ukuran: 40, bulat: false),
            title: Text(m, style: const TextStyle(color: kText, fontSize: 16)),
            subtitle: Text(
              '${terbaik.nama} · ${terbaik.energi} ⚡${stok != null ? tx.titikStok(formatAngka(stok)) : ''}',
              style: const TextStyle(color: kSub, fontSize: 13),
            ),
            onTap: () => Navigator.pop(context, m),
          );
        },
      ),
    );
  }
}

// ── Form jumlah + stage ─────────────────────────────────────────────────────

class _FormTabungan extends StatefulWidget {
  final String material;
  final TargetMaterial? awal;
  const _FormTabungan({required this.material, this.awal});

  @override
  State<_FormTabungan> createState() => _FormTabunganState();
}

class _FormTabunganState extends State<_FormTabungan> {
  late final TextEditingController _jumlah;
  late final TextEditingController _stok;
  StageKatalog? _stage;

  @override
  void initState() {
    super.initState();
    final prov = context.read<PlannerProvider>();
    _jumlah = TextEditingController(text: widget.awal == null ? '' : '${widget.awal!.jumlah}');
    _stok = TextEditingController(text: '${prov.state.chars.getMaterialTarget(widget.material)?.stok ?? 0}');
    final kandidat = prov.katalog.kandidat(widget.material);
    _stage = widget.awal == null
        ? (kandidat.isEmpty ? null : kandidat.first)
        : (prov.katalog.stageBernama(widget.awal!.stage) ?? (kandidat.isEmpty ? null : kandidat.first));
  }

  @override
  void dispose() {
    _jumlah.dispose();
    _stok.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.read<PlannerProvider>();
    final s = prov.state;
    final m = widget.material;
    final kandidat = prov.katalog.kandidat(m).take(4).toList();
    final jumlah = int.tryParse(_jumlah.text.trim()) ?? 0;
    final stok = int.tryParse(_stok.text.trim()) ?? 0;
    final karakter = s.chars.getMaterialTarget(m)?.target ?? 0;
    final tabunganLain = tabunganMaterial(s, m) - (widget.awal?.jumlah ?? 0);
    final kurang = karakter + tabunganLain + jumlah - stok;
    final perRun = _stage?.dropPerRun[m] ?? 0;
    final run = perRun > 0 && kurang > 0 ? (kurang / perRun).ceil() : 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IkonWeb(url: prov.urlIkonItem(m), nama: m, ukuran: 40, bulat: false),
                const SizedBox(width: 12),
                Expanded(child: Text(m, style: const TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.w600))),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _jumlah,
                    autofocus: widget.awal == null,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: kText, fontSize: 20),
                    decoration: InputDecoration(labelText: tx.mauDitabung, border: const OutlineInputBorder()),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _stok,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: kText, fontSize: 20),
                    decoration: InputDecoration(labelText: tx.stokSekarangLabel, border: const OutlineInputBorder()),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            if (karakter > 0 || tabunganLain > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  tx.sudahDikejar([
                    if (karakter > 0) tx.karakterN(formatAngka(karakter)),
                    if (tabunganLain > 0) tx.tabunganLainN(formatAngka(tabunganLain)),
                  ].join(' + ')),
                  style: const TextStyle(color: kSub, fontSize: 13),
                ),
              ),
            const SizedBox(height: 16),
            Text(tx.farmDi, style: const TextStyle(color: kSub, fontSize: 13)),
            const SizedBox(height: 4),
            for (var i = 0; i < kandidat.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  _stage?.nama == kandidat[i].nama ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: _stage?.nama == kandidat[i].nama ? kAccent : kSub,
                ),
                onTap: () => setState(() => _stage = kandidat[i]),
                title: Text('${kandidat[i].nama}${i == 0 ? tx.palingEfisien : ''}',
                    style: const TextStyle(color: kText, fontSize: 15)),
                subtitle: Text(
                  tx.perRunKategori(kandidat[i].energi, _angkaDrop(kandidat[i].dropPerRun[m]!), kandidat[i].kategori),
                  style: const TextStyle(color: kSub, fontSize: 12),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              kurang <= 0
                  ? tx.stokCukup
                  : tx.perkiraanRun(run, formatAngka(run * (_stage?.energi ?? 0))),
              style: const TextStyle(color: kAccent, fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kAccent,
                foregroundColor: kBG,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _stage == null || jumlah <= 0
                  ? null
                  : () {
                      final p = context.read<PlannerProvider>();
                      if (widget.awal == null) {
                        p.tambahTabungan(material: m, jumlah: jumlah, stage: _stage!, stokSekarang: stok);
                      } else {
                        p.ubahTabungan(widget.awal!.id, jumlah: jumlah, stage: _stage);
                        p.ubahStokMaterial(m, total: stok);
                      }
                      Navigator.pop(context);
                      showUndoSnack(context, tx.snackTabunganDisimpan(m));
                    },
              child: Text(tx.simpan, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  static String _angkaDrop(double v) =>
      v == v.roundToDouble() ? formatAngka(v) : v.toStringAsFixed(v < 1 ? 2 : 1);
}
