// Operasi karakter: tambah, update rencana, hapus.
//
// Murni Dart (tanpa Flutter) supaya bisa dites di test/karakter_ops_test.dart.

import 'dart:math';

import '../models/planner_state_model.dart';
import 'character_plan_parser.dart';
import 'target_material_ops.dart';

String namaKarakterDariJson(Map<String, dynamic> json) =>
    (json['character'] ?? json['arcanist'] ?? '').toString().trim();

/// Cek sekilas bahwa JSON ini memang hasil planner Kornblume.
bool jsonKarakterValid(Map<String, dynamic> json) =>
    namaKarakterDariJson(json).isNotEmpty &&
    (json.containsKey('resource_stages') || json.containsKey('insight_stages') || json.containsKey('farming_stages'));

String? idKarakterBernama(PlannerState s, String nama) {
  final cari = nama.trim().toLowerCase();
  for (final c in s.chars.characters) {
    if (c.characterNama.trim().toLowerCase() == cari) return c.id;
  }
  return null;
}

/// Hapus karakter dari state.
///
/// Stage karakter ini yang sudah dicentang hari ini tetap dihitung: energinya
/// dipindah ke [DayProgress.energiTerpakaiLain] dan namanya ke
/// [DayProgress.selesaiLain] (untuk riwayat), supaya rencana hari ini tidak
/// tiba-tiba memberi tugas tambahan.
void hapusKarakterDariState(PlannerState s, String characterId) {
  final cs = s.chars;
  final cocok = cs.characters.where((c) => c.id == characterId).toList();
  if (cocok.isEmpty) return;
  final char = cocok.first;

  final stages = cs.stageTasks.where((st) => st.characterNama == char.characterNama).toList();
  final stageIds = stages.map((st) => st.id).toSet();

  for (final st in stages) {
    final runs = s.hariIni.done.remove('stage:${st.id}');
    if (runs == null) continue;
    s.hariIni.energiTerpakaiLain += runs * st.energiPerRun;
    if (runs > 0) s.hariIni.selesaiLain.add('${st.characterNama} · ${st.namaStage} ×$runs');
  }

  cs.characters.removeWhere((c) => c.id == characterId);
  cs.stageTasks.removeWhere((st) => stageIds.contains(st.id));
  cs.autoCompleteSnapshot.removeWhere((id, _) => stageIds.contains(id));

  // Wilderness: nilai terbesar dari karakter yang tersisa
  var dust = 0;
  var sharp = 0;
  for (final c in cs.characters) {
    dust = max(dust, c.dailyDust);
    sharp = max(sharp, c.dailySharpodonty);
  }
  cs.dailyDust = dust;
  cs.dailySharpodonty = sharp;

  // Kurangi target material sebesar kontribusi karakter ini
  final masihDipakai = <String>{
    for (final st in cs.stageTasks)
      if (st.hasProgressBar)
        for (final m in st.materialsInfo) m.nama,
    if (dust > 0) 'Dust',
    if (sharp > 0) 'Sharpodonty',
    ...materialTabungan(s),
  };
  for (final e in char.materialTargetContrib.entries) {
    final t = cs.getMaterialTarget(e.key);
    if (t == null) continue;
    if (!masihDipakai.contains(e.key)) {
      cs.materialTargets.remove(t);
    } else {
      t.target = max(0, t.target - e.value);
    }
  }
}

class HasilImportKarakter {
  final String nama;
  final bool diperbarui;
  HasilImportKarakter(this.nama, this.diperbarui);
}

/// Tambah karakter baru, atau ganti rencananya kalau nama yang sama sudah ada.
///
/// Saat update: stok material yang sudah terkumpul TIDAK hilang, centang hari
/// ini tetap terhitung, dan stage diganti hasil hitungan baru.
HasilImportKarakter tambahAtauGantiKarakter(PlannerState s, Map<String, dynamic> json) {
  final nama = namaKarakterDariJson(json);
  final cs = s.chars;
  final stokLama = {for (final m in cs.materialTargets) m.nama: m.stok};

  final idLama = idKarakterBernama(s, nama);
  if (idLama != null) hapusKarakterDariState(s, idLama);

  final startPrioritas = cs.stageTasks.isEmpty ? 1 : cs.stageTasks.map((st) => st.prioritas).reduce(max) + 1;
  final data = parseCharacterJson(json, startPrioritas);
  mergeCharacterToState(cs, data);

  // Kembalikan stok material yang sempat terhapus bersama rencana lama
  for (final m in cs.materialTargets) {
    final lama = stokLama[m.nama];
    if (lama != null && m.stok < lama) m.stok = lama;
  }

  return HasilImportKarakter(data.plan.characterNama, idLama != null);
}
