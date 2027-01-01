import 'resource_model.dart';
import 'activity_model.dart';
import 'character_upgrade_state_model.dart';
import 'target_material_model.dart';

/// Pengaturan yang diisi sekali di awal (onboarding) dan bisa diubah di ⚙️.
class PlannerSettings {
  int energiPerHari;
  int resetHour;
  bool onboardingSelesai;

  /// true: sisa energi setelah event dipakai karakter dulu, baru target pribadi.
  bool karakterDulu;

  /// true: jam reset mengikuti server Global (05:00 UTC-5) sesuai zona waktu HP.
  /// null: belum pernah diputuskan (data dari versi lama) -> ditentukan saat app dibuka.
  bool? resetOtomatis;

  /// Versi kartu "Yang baru" terakhir yang sudah ditutup pengguna.
  int infoDilihat;

  /// 'auto' (ikut bahasa HP), 'id', atau 'en'.
  String bahasa;

  /// Notifikasi 2 jam sebelum reset kalau masih ada tugas.
  bool pengingatReset;

  /// Notifikasi event mulai H-4 sampai hari terakhir.
  bool pengingatEvent;

  /// Tampilan pemandu saat ▶ Main: 'bubble' (melayang di atas game) atau 'notif'.
  String modePemandu;

  /// Isi bubble saat diketuk: 'daftar' (semua tugas, bisa di-scroll) atau 'satu' (satu per satu).
  String isiBubble;

  /// Target berbintang (dikejar lebih dulu setelah event).
  /// Kunci: 'k:<nama karakter>', 'tm:<id tabungan>', 'r:<id resource>'.
  List<String> bintang;

  PlannerSettings({
    this.energiPerHari = 240,
    this.resetHour = 17,
    this.onboardingSelesai = false,
    this.karakterDulu = true,
    this.resetOtomatis,
    this.infoDilihat = 0,
    this.bahasa = 'auto',
    this.pengingatReset = false,
    this.pengingatEvent = false,
    this.modePemandu = 'bubble',
    this.isiBubble = 'daftar',
    List<String>? bintang,
  }) : bintang = bintang ?? [];

  factory PlannerSettings.fromJson(Map<String, dynamic> j) => PlannerSettings(
        energiPerHari: (j['energi_per_hari'] as num? ?? 240).round(),
        resetHour: (j['reset_hour'] as num? ?? 17).round(),
        onboardingSelesai: j['onboarding_selesai'] as bool? ?? false,
        karakterDulu: j['karakter_dulu'] as bool? ?? true,
        resetOtomatis: j['reset_otomatis'] as bool?,
        infoDilihat: (j['info_dilihat'] as num? ?? 0).round(),
        bahasa: j['bahasa'] as String? ?? 'auto',
        pengingatReset: j['pengingat_reset'] as bool? ?? false,
        pengingatEvent: j['pengingat_event'] as bool? ?? false,
        modePemandu: j['mode_pemandu'] as String? ?? 'bubble',
        isiBubble: j['isi_bubble'] as String? ?? 'daftar',
        bintang: List<String>.from(j['bintang'] as List? ?? const []),
      );

  Map<String, dynamic> toJson() => {
        'energi_per_hari': energiPerHari,
        'reset_hour': resetHour,
        'onboarding_selesai': onboardingSelesai,
        'karakter_dulu': karakterDulu,
        'reset_otomatis': resetOtomatis,
        'info_dilihat': infoDilihat,
        'bahasa': bahasa,
        'pengingat_reset': pengingatReset,
        'pengingat_event': pengingatEvent,
        'mode_pemandu': modePemandu,
        'isi_bubble': isiBubble,
        'bintang': bintang,
      };
}

/// Progress hari game yang sedang berjalan. Dikosongkan otomatis saat reset harian.
class DayProgress {
  String gameDate;

  /// key task -> jumlah run yang benar-benar dikerjakan.
  /// key: `act:<activityId>` | `stage:<stageId>`
  Map<String, int> done;
  bool wildernessDone;
  int energiEkstra;

  /// Energi yang sudah dipakai hari ini untuk stage yang kemudian dihapus /
  /// diganti (misal karakter di-update). Tetap dihitung supaya rencana konsisten.
  int energiTerpakaiLain;

  /// Nama tugas selesai yang stage-nya sudah tidak ada (untuk riwayat).
  List<String> selesaiLain;

  /// Notifikasi pemandu (▶ Main) sedang aktif.
  bool pemanduAktif;

  /// Tugas yang dilewati lewat notifikasi pemandu hari ini.
  List<String> pemanduLewati;

  DayProgress({
    required this.gameDate,
    Map<String, int>? done,
    this.wildernessDone = false,
    this.energiEkstra = 0,
    this.energiTerpakaiLain = 0,
    List<String>? selesaiLain,
    this.pemanduAktif = false,
    List<String>? pemanduLewati,
  })  : done = done ?? {},
        selesaiLain = selesaiLain ?? [],
        pemanduLewati = pemanduLewati ?? [];

  bool get adaProgress => done.isNotEmpty || wildernessDone || selesaiLain.isNotEmpty;

  factory DayProgress.fromJson(Map<String, dynamic> j) => DayProgress(
        gameDate: j['game_date'] as String? ?? '',
        done: (j['done'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).round())),
        wildernessDone: j['wilderness_done'] as bool? ?? false,
        energiEkstra: (j['energi_ekstra'] as num? ?? 0).round(),
        energiTerpakaiLain: (j['energi_lain'] as num? ?? 0).round(),
        selesaiLain: List<String>.from(j['selesai_lain'] as List? ?? const []),
        pemanduAktif: j['pemandu_aktif'] as bool? ?? false,
        pemanduLewati: List<String>.from(j['pemandu_lewati'] as List? ?? const []),
      );

  Map<String, dynamic> toJson() => {
        'game_date': gameDate,
        'done': done,
        'wilderness_done': wildernessDone,
        'energi_ekstra': energiEkstra,
        'energi_lain': energiTerpakaiLain,
        'selesai_lain': selesaiLain,
        'pemandu_aktif': pemanduAktif,
        'pemandu_lewati': pemanduLewati,
      };
}

/// Satu baris history per hari game (gabungan event, target, karakter).
class HistoryDay {
  String tanggal;
  List<String> items;
  int energi;

  HistoryDay({required this.tanggal, required this.items, this.energi = 0});

  factory HistoryDay.fromJson(Map<String, dynamic> j) => HistoryDay(
        tanggal: j['tanggal'] as String? ?? '',
        items: List<String>.from(j['items'] as List? ?? const []),
        energi: (j['energi'] as num? ?? 0).round(),
      );

  Map<String, dynamic> toJson() => {'tanggal': tanggal, 'items': items, 'energi': energi};
}

/// Satu-satunya sumber data app (menggantikan state Modul 1 & Modul 2 yang terpisah).
class PlannerState {
  static const int versi = 3;

  PlannerSettings settings;
  List<Resource> resources;
  List<Activity> activities;

  /// Data karakter (karakter, stage, target material, wilderness).
  /// Field harian di dalamnya (stageSelesaiHariIni, dll) TIDAK dipakai lagi;
  /// progress harian ada di [hariIni].
  CharacterUpgradeState chars;

  DayProgress hariIni;
  List<HistoryDay> history;

  /// Tabungan material pribadi (stoknya bersama karakter, lihat chars.materialTargets).
  List<TargetMaterial> targetMaterial;

  PlannerState({
    required this.settings,
    required this.resources,
    required this.activities,
    required this.chars,
    required this.hariIni,
    required this.history,
    List<TargetMaterial>? targetMaterial,
  }) : targetMaterial = targetMaterial ?? [];

  factory PlannerState.kosong(String gameDate) => PlannerState(
        settings: PlannerSettings(),
        resources: [],
        activities: [],
        chars: emptyCharacterState(),
        hariIni: DayProgress(gameDate: gameDate),
        history: [],
      );

  factory PlannerState.fromJson(Map<String, dynamic> j) => PlannerState(
        settings: PlannerSettings.fromJson(Map<String, dynamic>.from(j['settings'] as Map? ?? {})),
        resources: (j['resources'] as List? ?? const [])
            .map((r) => Resource.fromJson(Map<String, dynamic>.from(r as Map)))
            .toList(),
        activities: (j['activities'] as List? ?? const [])
            .map((a) => Activity.fromJson(Map<String, dynamic>.from(a as Map)))
            .toList(),
        chars: j['chars'] == null
            ? emptyCharacterState()
            : CharacterUpgradeState.fromJson(Map<String, dynamic>.from(j['chars'] as Map)),
        hariIni: DayProgress.fromJson(Map<String, dynamic>.from(j['hari_ini'] as Map? ?? {})),
        history: (j['history'] as List? ?? const [])
            .map((h) => HistoryDay.fromJson(Map<String, dynamic>.from(h as Map)))
            .toList(),
        targetMaterial: (j['target_material'] as List? ?? const [])
            .map((t) => TargetMaterial.fromJson(Map<String, dynamic>.from(t as Map)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'versi': versi,
        'settings': settings.toJson(),
        'resources': resources.map((r) => r.toJson()).toList(),
        'activities': activities.map((a) => a.toJson()).toList(),
        'chars': chars.toJson(),
        'hari_ini': hariIni.toJson(),
        'history': history.map((h) => h.toJson()).toList(),
        'target_material': targetMaterial.map((t) => t.toJson()).toList(),
      };

  Resource? resourceById(String id) {
    for (final r in resources) {
      if (r.id == id) return r;
    }
    return null;
  }

  Activity? activityById(String id) {
    for (final a in activities) {
      if (a.id == id) return a;
    }
    return null;
  }
}

CharacterUpgradeState emptyCharacterState() => CharacterUpgradeState(
      characters: [],
      stageTasks: [],
      materialTargets: [],
      energiPerHari: 0,
      gameDayResetHour: 17,
      dailyDust: 0,
      dailySharpodonty: 0,
      wildernessSelesaiHariIni: false,
      hariIniGameDate: '',
      history: [],
      stageSelesaiHariIni: [],
      runsHariIniPerStage: {},
      autoCompleteSnapshot: {},
    );
