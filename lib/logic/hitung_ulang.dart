// "Stok item" & "Hitung ulang": isi stok dari game, lalu rencana karakter dihitung
// ulang oleh GLPK di web planner (di dalam app) dengan stok itu sebagai gudang.
//
// Murni Dart supaya bisa dites (test/hitung_ulang_test.dart).

import '../models/planner_state_model.dart';
import '../models/stage_task_model.dart';
import 'karakter_ops.dart';
import 'target_material_ops.dart';
import 'today_planner.dart';

/// Kelompok item di layar Stok item.
enum KelompokItem {
  /// Didapat langsung dari stage Resource / Insight (termasuk Dust & Sharpodonty).
  stage,

  /// Material farming & bahan crafting.
  farming,
}

class ItemStok {
  final String nama;

  /// Jumlah yang dibutuhkan semua karakter & target (0 = hanya bahan crafting).
  final int butuh;
  final int stok;
  final KelompokItem kelompok;
  const ItemStok({required this.nama, required this.butuh, required this.stok, required this.kelompok});
}

/// Item yang perlu diisi stoknya: kebutuhan karakter, bahan crafting-nya, dan tabungan.
List<ItemStok> kumpulkanItemStok(PlannerState s) {
  final cs = s.chars;
  final dariStage = <String>{
    'Dust',
    'Sharpodonty',
    for (final st in cs.stageTasks)
      if (st.kategori != StageKategori.farming)
        for (final m in st.materialsInfo) m.nama,
  };

  final butuh = <String, int>{};
  for (final c in cs.characters) {
    for (final n in c.daftarItem) {
      butuh.putIfAbsent(n, () => 0);
    }
    for (final e in c.kebutuhan.entries) {
      butuh[e.key] = (butuh[e.key] ?? 0) + e.value;
    }
  }
  for (final m in cs.materialTargets) {
    if (m.target <= 0 && !butuh.containsKey(m.nama)) continue;
    // target material sudah termasuk tabungan pribadi
    final total = totalTargetMaterial(s, m.nama);
    butuh[m.nama] = total > (butuh[m.nama] ?? 0) ? total : (butuh[m.nama] ?? 0);
  }
  for (final t in s.targetMaterial) {
    butuh.putIfAbsent(t.material, () => totalTargetMaterial(s, t.material));
  }

  final hasil = [
    for (final e in butuh.entries)
      ItemStok(
        nama: e.key,
        butuh: e.value,
        stok: cs.getMaterialTarget(e.key)?.stok ?? 0,
        kelompok: dariStage.contains(e.key) ? KelompokItem.stage : KelompokItem.farming,
      ),
  ]..sort((a, b) {
      final k = a.kelompok.index.compareTo(b.kelompok.index);
      return k != 0 ? k : a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
    });
  return hasil;
}

class PermintaanHitung {
  /// Data untuk window.R1999Hitung di web planner.
  final Map<String, dynamic> data;

  /// Karakter lama tanpa data target: harus ditambahkan ulang sekali dari Planner.
  final List<String> tanpaMasukan;
  const PermintaanHitung(this.data, this.tanpaMasukan);

  List get karakter => data['karakter'] as List;
}

/// Susun permintaan hitung ulang. Urutan karakter = prioritas (⭐ dulu), karena
/// karakter yang lebih dulu mendapat stok lebih dulu.
PermintaanHitung buatPermintaanHitung(PlannerState s) {
  final cs = s.chars;
  final urut = [...cs.characters]..sort((a, b) {
      final ba = s.settings.bintang.contains(kunciBintangKarakter(a.characterNama));
      final bb = s.settings.bintang.contains(kunciBintangKarakter(b.characterNama));
      if (ba == bb) return cs.characters.indexOf(a).compareTo(cs.characters.indexOf(b));
      return ba ? -1 : 1;
    });
  final karakter = <Map<String, dynamic>>[];
  final tanpa = <String>[];
  for (final c in urut) {
    if (!c.bisaDihitungUlang) {
      tanpa.add(c.characterNama);
      continue;
    }
    karakter.add({
      'nama': c.characterNama,
      'goal': c.masukan!['goal'],
      'frequency_selected': c.masukan!['frequency_selected'] ?? const [],
    });
  }
  return PermintaanHitung({
    'karakter': karakter,
    'warehouse': {
      for (final m in cs.materialTargets)
        if (m.stok > 0) m.nama: m.stok,
    },
    'dust': cs.dailyDust,
    'sharpo': cs.dailySharpodonty,
  }, tanpa);
}

/// Terapkan hasil hitung ulang (daftar output web planner). Stok yang sudah diisi
/// tidak hilang, urutan karakter tetap, centang hari ini tetap terhitung.
/// Mengembalikan jumlah karakter yang diperbarui.
int terapkanHasilHitung(PlannerState s, List<Map<String, dynamic>> hasil) {
  final cs = s.chars;
  final urutan = [for (final c in cs.characters) c.characterNama.toLowerCase()];
  final stokLama = {
    for (final m in cs.materialTargets)
      if (m.stok > 0) m.nama: m.stok,
  };

  var n = 0;
  for (final j in hasil) {
    if (!jsonKarakterValid(j)) continue;
    tambahAtauGantiKarakter(s, j);
    n++;
  }

  int posisi(String nama) {
    final i = urutan.indexOf(nama.toLowerCase());
    return i < 0 ? urutan.length : i;
  }

  cs.characters.sort((a, b) => posisi(a.characterNama).compareTo(posisi(b.characterNama)));

  // Stok yang diisi pengguna tidak boleh hilang walau item itu tidak lagi ada di rencana.
  for (final e in stokLama.entries) {
    final t = stokMaterial(s, e.key);
    if (t.stok < e.value) t.stok = e.value;
  }
  return n;
}
