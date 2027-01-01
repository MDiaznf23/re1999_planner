/// Resource = sesuatu yang ingin dikumpulkan (koin event, Thoughts of Entirety, dll).
///
/// Jenisnya ditentukan dari isinya:
///   - punya [deadline]          -> Event (dikejar "secukupnya" sampai deadline)
///   - target > 0, tanpa deadline -> Target pribadi
///   - target == 0               -> Hanya dilacak (stok saja)
class Resource {
  String id;
  String nama;
  int target;
  int stok;

  /// Tanggal terakhir (format yyyy-MM-dd, inklusif). null = tanpa deadline.
  String? deadline;

  /// Kalau true, event ini dikejar secepatnya (all-in), bukan dibagi rata.
  bool allIn;

  /// Id & nama event pemilik resource ini (dari form "Tambah event").
  /// null untuk resource lama / target pribadi.
  String? grup;
  String? grupNama;

  Resource({
    required this.id,
    required this.nama,
    required this.target,
    required this.stok,
    this.deadline,
    this.allIn = false,
    this.grup,
    this.grupNama,
  });

  bool get isEvent => deadline != null;
  bool get hanyaDilacak => target <= 0;
  bool get tercapai => target > 0 && stok >= target;

  factory Resource.fromJson(Map<String, dynamic> j) => Resource(
        id: j['id'],
        nama: j['nama'],
        target: (j['target'] as num? ?? 0).round(),
        stok: (j['stok'] as num? ?? 0).round(),
        deadline: j['deadline'] as String?,
        allIn: j['all_in'] as bool? ?? false,
        grup: j['grup'] as String?,
        grupNama: j['grup_nama'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'target': target,
        'stok': stok,
        'deadline': deadline,
        'all_in': allIn,
        'grup': grup,
        'grup_nama': grupNama,
      };
}
