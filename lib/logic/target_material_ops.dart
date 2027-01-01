// Target material pribadi, konversi aktivitas lama, dan template Pneuma.
//
// Satu stok per material: stok disimpan di chars.materialTargets (sama dengan
// karakter). Target pribadi hanya menambah jumlah yang dikejar.
//
// Murni Dart supaya bisa dites (test/target_material_test.dart).

import 'dart:math';

import 'package:uuid/uuid.dart';

import '../models/activity_model.dart';
import '../models/material_target_model.dart';
import '../models/planner_state_model.dart';
import '../models/resource_model.dart';
import '../models/target_material_model.dart';
import 'katalog.dart';

const _uuid = Uuid();

String keyTargetMaterial(String id) => 'tm:$id';

/// Total tabungan pribadi untuk satu material.
int tabunganMaterial(PlannerState s, String material) =>
    s.targetMaterial.where((t) => t.material == material).fold(0, (a, t) => a + t.jumlah);

/// Total yang dikejar untuk satu material = kebutuhan karakter + tabungan.
int totalTargetMaterial(PlannerState s, String material) =>
    (s.chars.getMaterialTarget(material)?.target ?? 0) + tabunganMaterial(s, material);

/// Stok material (satu stok bersama). Dibuat kalau belum ada.
MaterialTarget stokMaterial(PlannerState s, String material) {
  final ada = s.chars.getMaterialTarget(material);
  if (ada != null) return ada;
  final baru = MaterialTarget(nama: material, target: 0, stok: 0);
  s.chars.materialTargets.add(baru);
  return baru;
}

/// Material yang dipakai target pribadi (supaya stoknya tidak ikut terhapus
/// saat karakter dihapus).
Set<String> materialTabungan(PlannerState s) => {for (final t in s.targetMaterial) t.material};

TargetMaterial tambahTargetMaterial(
  PlannerState s, {
  required String material,
  required int jumlah,
  required StageKatalog stage,
  int? stokSekarang,
}) {
  final t = TargetMaterial(
    id: _uuid.v4(),
    material: material,
    jumlah: max(0, jumlah),
    stage: stage.nama,
    energi: stage.energi,
    perRun: stage.dropPerRun[material] ?? 0,
  );
  s.targetMaterial.add(t);
  final stok = stokMaterial(s, material);
  if (stokSekarang != null) stok.stok = max(0, stokSekarang);
  return t;
}

void ubahTargetMaterial(PlannerState s, String id, {int? jumlah, StageKatalog? stage}) {
  for (final t in s.targetMaterial) {
    if (t.id != id) continue;
    if (jumlah != null) t.jumlah = max(0, jumlah);
    if (stage != null) {
      t
        ..stage = stage.nama
        ..energi = stage.energi
        ..perRun = stage.dropPerRun[t.material] ?? t.perRun;
    }
  }
}

void hapusTargetMaterial(PlannerState s, String id) {
  final cocok = s.targetMaterial.where((t) => t.id == id).toList();
  if (cocok.isEmpty) return;
  final material = cocok.first.material;
  s.targetMaterial.removeWhere((t) => t.id == id);
  s.hariIni.done.remove(keyTargetMaterial(id));
  // Buang catatan stok kalau sudah tidak dipakai siapa pun dan kosong
  final m = s.chars.getMaterialTarget(material);
  if (m != null && m.target == 0 && m.stok == 0 && !materialTabungan(s).contains(material)) {
    s.chars.materialTargets.remove(m);
  }
}

// ── Konversi aktivitas lama ─────────────────────────────────────────────────

class UsulanKonversi {
  final Activity aktivitas;

  /// Resource lama yang dihasilkan aktivitas ini (bisa null kalau tidak ada).
  final Resource? resourceLama;

  /// Stage resmi yang cocok (untuk target material). null untuk Pneuma.
  final StageKatalog? stage;
  final String? material;

  /// true kalau ini aktivitas Pneuma (diganti nama resmi, bukan target material).
  final bool pneuma;

  /// true kalau material ini juga sudah dikejar karakter (dulu energi dobel).
  final bool dipakaiKarakter;

  const UsulanKonversi({
    required this.aktivitas,
    this.resourceLama,
    this.stage,
    this.material,
    this.pneuma = false,
    this.dipakaiKarakter = false,
  });
}

const namaThoughtsEntirety = 'Thoughts in Entirety';
const namaThoughtElement = 'Thought Element';

/// Aktivitas buatan sendiri (bukan event) yang punya versi standar.
List<UsulanKonversi> usulanKonversi(PlannerState s, Katalog k) {
  final hasil = <UsulanKonversi>[];
  for (final a in s.activities) {
    if (a.grup != null) continue; // bagian dari event
    final rs = a.hasil.map((h) => s.resourceById(h.resourceId)).whereType<Resource>().toList();
    if (rs.any((r) => r.isEvent)) continue;
    final nama = a.nama.toLowerCase();

    if (nama.contains('pneuma')) {
      final sudahResmi = rs.every((r) => r.nama == namaThoughtsEntirety || r.nama == namaThoughtElement);
      if (!sudahResmi) hasil.add(UsulanKonversi(aktivitas: a, pneuma: true));
      continue;
    }
    if (!k.tersedia || a.energiPerRound <= 0) continue;
    final st = k.cocokkan(a.nama);
    if (st == null || st.dropPerRun.isEmpty) continue;
    // Material utama stage (drop terbanyak)
    final material = st.dropPerRun.entries.reduce((x, y) => x.value >= y.value ? x : y).key;
    hasil.add(UsulanKonversi(
      aktivitas: a,
      resourceLama: rs.isEmpty ? null : rs.first,
      stage: st,
      material: material,
      dipakaiKarakter: (s.chars.getMaterialTarget(material)?.target ?? 0) > 0,
    ));
  }
  return hasil;
}

/// Ubah aktivitas lama jadi target material. Stok lama ikut ke stok bersama
/// (diambil yang terbesar, karena itu barang yang sama di game).
void konversiKeTargetMaterial(PlannerState s, UsulanKonversi u, {required int jumlah, int? stok}) {
  final stage = u.stage!;
  final material = u.material!;
  final stokBersama = stokMaterial(s, material);
  final stokLama = u.resourceLama?.stok ?? 0;
  stokBersama.stok = max(0, stok ?? max(stokBersama.stok, stokLama));

  if (jumlah > 0) {
    tambahTargetMaterial(s, material: material, jumlah: jumlah, stage: stage);
  }
  _buangAktivitas(s, u.aktivitas);
}

/// Ganti nama resource Pneuma lama ke nama resmi (supaya ada icon & seragam).
void konversiPneuma(PlannerState s) {
  for (final r in s.resources) {
    final n = r.nama.toLowerCase();
    if (n.contains('entiret')) r.nama = namaThoughtsEntirety;
    if (n.contains('element') && n.contains('thought')) r.nama = namaThoughtElement;
  }
}

void _buangAktivitas(PlannerState s, Activity a) {
  s.activities.removeWhere((x) => x.id == a.id);
  s.hariIni.done.remove('act:${a.id}');
  // Resource lama yang tidak dipakai aktivitas lain ikut dibuang
  for (final h in a.hasil) {
    final masihDipakai = s.activities.any((x) => x.hasil.any((y) => y.resourceId == h.resourceId));
    final r = s.resourceById(h.resourceId);
    if (!masihDipakai && r != null && !r.isEvent) s.resources.remove(r);
  }
}

// ── Template Pneuma Analysis ────────────────────────────────────────────────

/// Pasang Pneuma Analysis In-Depth (gratis 2x/hari: 5 Thoughts in Entirety +
/// 9 Thought Element) dan Pneuma Analysis VII (25 energi: 2 Thoughts in Entirety).
/// Resource yang sudah ada dipakai ulang.
///
/// [targetElement]: target Thought Element (hanya dari In-Depth). null = target lama tidak diubah.
void pasangTemplatePneuma(PlannerState s, {required int targetEntirety, int? targetElement}) {
  Resource ambil(String nama, int? target) {
    for (final r in s.resources) {
      if (r.nama == nama) {
        if (target != null) r.target = max(0, target);
        return r;
      }
    }
    final r = Resource(id: _uuid.v4(), nama: nama, target: max(0, target ?? 0), stok: 0);
    s.resources.add(r);
    return r;
  }

  final ent = ambil(namaThoughtsEntirety, targetEntirety);
  final ele = ambil(namaThoughtElement, targetElement);
  var prioritas = s.activities.isEmpty ? 1 : s.activities.map((a) => a.prioritas).reduce(max) + 1;

  bool sudahAda(String nama) => s.activities.any((a) => a.nama == nama);
  if (!sudahAda('Pneuma Analysis In-Depth')) {
    s.activities.add(Activity(
      id: _uuid.v4(),
      nama: 'Pneuma Analysis In-Depth',
      energiPerRound: 0,
      maxRoundPerHari: 2,
      prioritas: prioritas++,
      hasil: [
        ActivityResult(resourceId: ent.id, jumlahPerRound: 5),
        ActivityResult(resourceId: ele.id, jumlahPerRound: 9),
      ],
    ));
  }
  if (!sudahAda('Pneuma Analysis VII')) {
    s.activities.add(Activity(
      id: _uuid.v4(),
      nama: 'Pneuma Analysis VII',
      energiPerRound: 25,
      prioritas: prioritas++,
      hasil: [ActivityResult(resourceId: ent.id, jumlahPerRound: 2)],
    ));
  }
}
