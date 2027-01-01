// Migrasi data dari app versi lama (Modul 1 + Modul 2 terpisah) ke PlannerState v3.
//
// Data lama TIDAK dihapus dari HP (key lama dibiarkan), jadi kalau ada masalah
// masih bisa dipulihkan. Migrasi hanya berjalan sekali: saat data v3 belum ada.
//
// File ini murni Dart supaya bisa dites tanpa HP.

import '../models/activity_model.dart';
import '../models/character_upgrade_state_model.dart';
import '../models/planner_state_model.dart';
import '../models/resource_model.dart';

class HasilMigrasi {
  final PlannerState state;
  final List<String> catatan;
  HasilMigrasi(this.state, this.catatan);
}

/// [modul1] = json lama key 'r1999_app_state_v2'
/// [modul2] = json lama key 'r1999_character_upgrade_state'
/// [gameToday] = tanggal game hari ini, format yyyy-MM-dd
HasilMigrasi migrasiDariVersiLama({
  Map<String, dynamic>? modul1,
  Map<String, dynamic>? modul2,
  required String gameToday,
}) {
  final state = PlannerState.kosong(gameToday);
  final catatan = <String>[];

  // ── Modul 1: resource & activity ──────────────────────────────────────────
  if (modul1 != null) {
    final cfg = Map<String, dynamic>.from(modul1['planner_config'] as Map? ?? {});
    final patch = Map<String, dynamic>.from(cfg['patch'] as Map? ?? {});
    final tanggalAkhir = patch['tanggal_akhir'] as String?;

    for (final r in (modul1['resources'] as List? ?? const [])) {
      final res = Resource.fromJson(Map<String, dynamic>.from(r as Map));
      // Versi lama tidak membedakan event; yang namanya mengandung "event"
      // dianggap event dengan deadline = tanggal akhir patch lama.
      if (res.deadline == null && tanggalAkhir != null && res.nama.toLowerCase().contains('event')) {
        res.deadline = tanggalAkhir;
        catatan.add('"${res.nama}" dijadikan Event (berakhir $tanggalAkhir).');
      }
      state.resources.add(res);
    }
    for (final a in (modul1['activities'] as List? ?? const [])) {
      state.activities.add(Activity.fromJson(Map<String, dynamic>.from(a as Map)));
    }

    final energi = (cfg['energi_per_hari'] as num?)?.round();
    if (energi != null && energi > 0) state.settings.energiPerHari = energi;
    final reset = (cfg['game_day_reset_hour'] as num?)?.round();
    if (reset != null) state.settings.resetHour = reset;

    // Progress hari ini (kalau masih hari yang sama)
    if (modul1['hari_ini_game_date'] == gameToday) {
      final selesai = List<String>.from(modul1['activity_selesai_hari_ini'] as List? ?? const []);
      final rounds = Map<String, dynamic>.from(modul1['round_hari_ini_per_activity'] as Map? ?? {});
      for (final id in selesai) {
        state.hariIni.done['act:$id'] = (rounds[id] as num? ?? 0).round();
      }
    }

    for (final h in (modul1['history'] as List? ?? const [])) {
      final m = Map<String, dynamic>.from(h as Map);
      _gabungHistory(state, m['tanggal'] as String? ?? '',
          List<String>.from(m['activity_selesai'] as List? ?? const []));
    }
  }

  // ── Modul 2: karakter ─────────────────────────────────────────────────────
  if (modul2 != null) {
    final cs = CharacterUpgradeState.fromJson(modul2);
    final namaStage = {for (final s in cs.stageTasks) s.id: '${s.characterNama} · ${s.namaStage}'};

    if (modul1 == null && cs.energiPerHari > 0) state.settings.energiPerHari = cs.energiPerHari;
    if (modul1 == null) state.settings.resetHour = cs.gameDayResetHour;

    if (cs.hariIniGameDate == gameToday) {
      for (final id in cs.stageSelesaiHariIni) {
        state.hariIni.done['stage:$id'] = cs.runsHariIniPerStage[id] ?? 0;
      }
      state.hariIni.wildernessDone = cs.wildernessSelesaiHariIni;
    }

    for (final h in cs.history) {
      _gabungHistory(state, h.tanggal, h.stageSelesai.map((id) => namaStage[id] ?? 'Stage karakter').toList());
    }

    // Field harian lama tidak dipakai lagi di v3
    cs.history = [];
    cs.stageSelesaiHariIni = [];
    cs.runsHariIniPerStage = {};
    cs.autoCompleteSnapshot = Map<String, int>.from(cs.autoCompleteSnapshot);
    state.chars = cs;

    if (cs.characters.isNotEmpty) {
      catatan.add('${cs.characters.length} karakter dipindahkan: '
          '${cs.characters.map((c) => c.characterNama).join(', ')}.');
    }
  }

  state.history.sort((a, b) => b.tanggal.compareTo(a.tanggal));
  if (state.resources.isNotEmpty || state.activities.isNotEmpty) {
    catatan.insert(0,
        '${state.resources.length} resource & ${state.activities.length} aktivitas dipindahkan, stok tetap.');
  }
  if (state.hariIni.adaProgress) catatan.add('Centang hari ini ikut dipindahkan.');

  return HasilMigrasi(state, catatan);
}

void _gabungHistory(PlannerState state, String tanggal, List<String> items) {
  if (tanggal.isEmpty || items.isEmpty) return;
  for (final h in state.history) {
    if (h.tanggal == tanggal) {
      h.items.addAll(items);
      return;
    }
  }
  state.history.add(HistoryDay(tanggal: tanggal, items: List<String>.from(items)));
}
