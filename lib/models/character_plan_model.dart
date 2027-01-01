class CharacterPlan {
  String id;
  String characterNama;
  int totalActivity;
  double totalDays;

  Map<String, int> materialTargetContrib;

  int dailyDust;
  int dailySharpodonty;

  /// Target yang diisi di web planner ({'goal': {...}, 'frequency_selected': [...]}).
  /// null untuk karakter yang ditambahkan sebelum fitur "Hitung ulang".
  Map<String, dynamic>? masukan;

  /// Kebutuhan total per item (total_material_needed dari web planner).
  Map<String, int> kebutuhan;

  /// Semua item yang relevan: kebutuhan + bahan yang di-craft. Untuk layar "Stok item".
  List<String> daftarItem;

  bool get bisaDihitungUlang => masukan?['goal'] is Map;

  CharacterPlan({
    required this.id,
    required this.characterNama,
    required this.totalActivity,
    required this.totalDays,
    this.materialTargetContrib = const {},
    this.dailyDust = 0,
    this.dailySharpodonty = 0,
    this.masukan,
    Map<String, int>? kebutuhan,
    List<String>? daftarItem,
  })  : kebutuhan = kebutuhan ?? {},
        daftarItem = daftarItem ?? [];

  factory CharacterPlan.fromJson(Map<String, dynamic> j) => CharacterPlan(
    id: j['id'],
    characterNama: j['character_nama'],
    totalActivity: j['total_activity'] ?? 0,
    totalDays: (j['total_days'] ?? 0).toDouble(),
    materialTargetContrib: Map<String, int>.from(j['material_target_contrib'] ?? {}),
    dailyDust: j['daily_dust'] ?? 0,
    dailySharpodonty: j['daily_sharpodonty'] ?? 0,
    masukan: j['masukan'] == null ? null : Map<String, dynamic>.from(j['masukan'] as Map),
    kebutuhan: {
      for (final e in Map<String, dynamic>.from(j['kebutuhan'] as Map? ?? {}).entries) e.key: (e.value as num).round(),
    },
    daftarItem: List<String>.from(j['daftar_item'] as List? ?? const []),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'character_nama': characterNama,
    'total_activity': totalActivity,
    'total_days': totalDays,
    'material_target_contrib': materialTargetContrib,
    'daily_dust': dailyDust,
    'daily_sharpodonty': dailySharpodonty,
    if (masukan != null) 'masukan': masukan,
    'kebutuhan': kebutuhan,
    'daftar_item': daftarItem,
  };
}
