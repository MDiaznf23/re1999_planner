// Jadwal patch Reverse: 1999 (versi Dart dari src/lib/patchSchedule.js di web).
//
// Sumber data: patches.json di web (diambil saat online & disimpan), dengan
// salinan bawaan [patchesBawaan] untuk pertama kali / offline.
//
// Murni Dart supaya bisa dites (test/patch_schedule_test.dart).

import 'dart:convert';
import 'dart:math';

/// Salinan bawaan public/data/patches.json (dipakai sebelum app pernah online).
const patchesBawaan = '''
{
  "durasi_hari": 42,
  "phase2_hari_ke": 21,
  "event_tutup_hari_sebelum_akhir": 3,
  "terkonfirmasi": {"3.7": "2026-08-13", "3.8": "2026-09-24", "4.0": "2026-12-17"}
}
''';

DateTime _tgl(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

/// Semua tanggal jadwal disimpan sebagai tengah malam UTC dengan tahun/bulan/hari
/// yang sama, supaya selisih hari tidak meleset karena jam musim panas.
DateTime _hari(DateTime d) => DateTime.utc(d.year, d.month, d.day);

DateTime _tambahHari(DateTime d, int n) => DateTime.utc(d.year, d.month, d.day + n);

String versiBerikutnya(String v) {
  final p = v.split('.').map(int.parse).toList();
  return p[1] >= 9 ? '${p[0] + 1}.0' : '${p[0]}.${p[1] + 1}';
}

class PatchInfo {
  final String versi;
  final DateTime mulai;

  /// null kalau patch terlalu pendek untuk punya phase 2.
  final DateTime? phase2;

  /// Hari patch berikutnya dimulai (eksklusif).
  final DateTime akhir;
  final bool perkiraan;

  const PatchInfo({
    required this.versi,
    required this.mulai,
    required this.phase2,
    required this.akhir,
    required this.perkiraan,
  });

  int phase(DateTime hari) => phase2 != null && !_hari(hari).isBefore(phase2!) ? 2 : 1;

  /// Hari tersisa sampai patch berakhir (termasuk hari ini).
  int sisaHari(DateTime hari) => akhir.difference(_hari(hari)).inDays;

  /// Hari tersisa sampai phase 2 dimulai. null kalau sudah phase 2 / tidak ada.
  int? sisaHariKePhase2(DateTime hari) {
    if (phase2 == null || phase(hari) == 2) return null;
    return phase2!.difference(_hari(hari)).inDays;
  }
}

class JadwalPatch {
  final int durasiHari;
  final int phase2HariKe;
  final int eventTutupHariSebelumAkhir;
  final Map<String, DateTime> terkonfirmasi;
  final List<PatchInfo> daftar;

  JadwalPatch._(this.durasiHari, this.phase2HariKe, this.eventTutupHariSebelumAkhir, this.terkonfirmasi, this.daftar);

  factory JadwalPatch.dariJson(String raw, {int jumlahKeDepan = 12}) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final durasi = (j['durasi_hari'] as num? ?? 42).round();
    final p2 = (j['phase2_hari_ke'] as num? ?? 21).round();
    final tutup = (j['event_tutup_hari_sebelum_akhir'] as num? ?? 3).round();
    final konf = <String, DateTime>{
      for (final e in (j['terkonfirmasi'] as Map? ?? {}).entries) e.key as String: _tgl(e.value as String),
    };
    final entri = konf.entries.toList()..sort((a, b) => a.value.compareTo(b.value));

    final daftar = <PatchInfo>[];
    for (var i = 0; i < entri.length; i++) {
      final adaBerikut = i + 1 < entri.length;
      final jumlah = adaBerikut ? _jumlahPatchAntara(entri[i], entri[i + 1], durasi) : jumlahKeDepan;
      var mulai = entri[i].value;
      var versi = entri[i].key;
      for (var k = 0; k < jumlah; k++) {
        final terakhir = adaBerikut && k == jumlah - 1;
        final akhir = terakhir ? entri[i + 1].value : _tambahHari(mulai, durasi);
        final fase2 = _tambahHari(mulai, p2);
        daftar.add(PatchInfo(
          versi: versi,
          mulai: mulai,
          phase2: fase2.isBefore(akhir) ? fase2 : null,
          akhir: akhir,
          perkiraan: k > 0,
        ));
        mulai = akhir;
        versi = versiBerikutnya(versi);
      }
    }
    return JadwalPatch._(durasi, p2, tutup, konf, daftar);
  }

  factory JadwalPatch.bawaan() => JadwalPatch.dariJson(patchesBawaan);

  /// Patch yang sedang berjalan pada [hari] (hari game). null kalau di luar jadwal.
  PatchInfo? pada(DateTime hari) {
    final h = _hari(hari);
    for (final p in daftar) {
      if (!h.isBefore(p.mulai) && h.isBefore(p.akhir)) return p;
    }
    return null;
  }

  /// Default tanggal terakhir event: akhir patch dikurangi beberapa hari
  /// (shop event biasanya tutup 2–3 hari lebih awal). Tidak pernah sebelum hari ini.
  DateTime? deadlineAkhirPatch(DateTime hari) {
    final p = pada(hari);
    if (p == null) return null;
    final d = _tambahHari(p.akhir, -eventTutupHariSebelumAkhir);
    return d.isBefore(_hari(hari)) ? _tambahHari(p.akhir, -1) : d;
  }

  /// Default tanggal terakhir event phase 1: sehari sebelum phase 2.
  /// null kalau sudah phase 2 atau tidak ada phase 2.
  DateTime? deadlineAkhirPhase1(DateTime hari) {
    final p = pada(hari);
    if (p == null || p.phase2 == null || p.phase(hari) == 2) return null;
    return _tambahHari(p.phase2!, -1);
  }
}

int _jumlahPatchAntara(MapEntry<String, DateTime> a, MapEntry<String, DateTime> b, int durasi) {
  var v = a.key;
  for (var k = 1; k <= 4; k++) {
    v = versiBerikutnya(v);
    if (v == b.key) return k;
  }
  return max(1, (b.value.difference(a.value).inDays / durasi).round());
}
