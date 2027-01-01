/// Target material pribadi (tabungan), misal "20 Tome of Starlit Ascent".
///
/// Stoknya SAMA dengan stok material karakter (satu stok per material):
/// total yang dikejar = kebutuhan karakter + [jumlah].
///
/// Info stage disalin saat dibuat, supaya tetap jalan offline walau data
/// stage dari web belum termuat.
class TargetMaterial {
  String id;
  String material;

  /// Tambahan di atas kebutuhan karakter.
  int jumlah;

  String stage;
  int energi;

  /// Rata-rata drop material per run (bisa pecahan untuk stage cerita/Hard).
  double perRun;

  TargetMaterial({
    required this.id,
    required this.material,
    required this.jumlah,
    required this.stage,
    required this.energi,
    required this.perRun,
  });

  factory TargetMaterial.fromJson(Map<String, dynamic> j) => TargetMaterial(
        id: j['id'] as String,
        material: j['material'] as String,
        jumlah: (j['jumlah'] as num? ?? 0).round(),
        stage: j['stage'] as String? ?? '',
        energi: (j['energi'] as num? ?? 0).round(),
        perRun: (j['per_run'] as num? ?? 0).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'material': material,
        'jumlah': jumlah,
        'stage': stage,
        'energi': energi,
        'per_run': perRun,
      };
}
