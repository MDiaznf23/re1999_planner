// Katalog stage dari data web (public/data/stages.json, sama dengan Kornblume).
//
// Dipakai untuk: memilih stage terbaik untuk sebuah material, dan mencocokkan
// aktivitas lama yang diisi manual dengan stage resmi.
//
// Murni Dart supaya bisa dites (test/target_material_test.dart).

import 'dart:convert';

class StageKatalog {
  final String nama;

  /// Insight / Resource / Story / Hard
  final String kategori;
  final int energi;

  /// material -> rata-rata drop per run
  final Map<String, double> dropPerRun;

  const StageKatalog({required this.nama, required this.kategori, required this.energi, required this.dropPerRun});
}

class Katalog {
  final List<StageKatalog> stage;
  const Katalog(this.stage);

  static const kosong = Katalog([]);

  bool get tersedia => stage.isNotEmpty;

  factory Katalog.dariJson(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final daftar = <StageKatalog>[];
    j.forEach((nama, v) {
      if (v is! Map) return;
      final count = (v['count'] as num? ?? 1).toDouble();
      final energi = (v['cost'] as num? ?? 0).round();
      if (count <= 0 || energi <= 0) return;
      final drops = <String, double>{
        for (final e in (v['drops'] as Map? ?? {}).entries) e.key as String: (e.value as num).toDouble() / count,
      };
      daftar.add(StageKatalog(nama: nama, kategori: v['category'] as String? ?? '', energi: energi, dropPerRun: drops));
    });
    return Katalog(daftar);
  }

  /// Semua material yang bisa di-farm langsung, urut abjad.
  List<String> get semuaMaterial {
    final s = <String>{for (final st in stage) ...st.dropPerRun.keys};
    return s.toList()..sort();
  }

  /// Stage yang menjatuhkan [material], paling efisien (drop per energi) dulu.
  List<StageKatalog> kandidat(String material) {
    final k = stage.where((st) => (st.dropPerRun[material] ?? 0) > 0).toList();
    k.sort((a, b) => (b.dropPerRun[material]! / b.energi).compareTo(a.dropPerRun[material]! / a.energi));
    return k;
  }

  StageKatalog? stageBernama(String nama) {
    for (final st in stage) {
      if (st.nama == nama) return st;
    }
    return null;
  }

  /// Cocokkan nama aktivitas buatan sendiri, misal "Starfall Locale - 6" atau
  /// "Mineral Echoes - 6", dengan stage Insight/Resource resmi
  /// ("Starfall Locale VI", "Mountain Echoes VI"). null kalau tidak yakin.
  StageKatalog? cocokkan(String namaAktivitas) {
    final kata = _kata(namaAktivitas);
    final level = _level(kata);
    StageKatalog? terbaik;
    var skorTerbaik = 0;
    var seri = false;
    for (final st in stage) {
      if (st.kategori != 'Insight' && st.kategori != 'Resource') continue;
      final kataSt = _kata(st.nama);
      final levelSt = _level(kataSt);
      if (level != null && levelSt != null && level != levelSt) continue;
      final skor = kata.where((w) => _romawi[w] == null && kataSt.contains(w)).length;
      if (skor > skorTerbaik) {
        terbaik = st;
        skorTerbaik = skor;
        seri = false;
      } else if (skor == skorTerbaik && skor > 0) {
        seri = true;
      }
    }
    return skorTerbaik > 0 && !seri ? terbaik : null;
  }
}

const _romawi = {'i': 1, 'ii': 2, 'iii': 3, 'iv': 4, 'v': 5, 'vi': 6, '1': 1, '2': 2, '3': 3, '4': 4, '5': 5, '6': 6};

List<String> _kata(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), ' ').split(' ').where((w) => w.isNotEmpty).toList();

int? _level(List<String> kata) {
  for (final w in kata.reversed) {
    final n = _romawi[w];
    if (n != null) return n;
  }
  return null;
}
