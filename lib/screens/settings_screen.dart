import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/game_day.dart';
import '../logic/patch_schedule.dart';
import '../l10n/konteks.dart';
import '../logic/pengingat.dart';
import '../providers/planner_provider.dart';
import '../services/bubble_service.dart';
import '../services/notif_service.dart';
import '../services/sistem_service.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';
import 'panduan_baterai_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final s = prov.settings;

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        title: Text(tx.menuPengaturan, style: const TextStyle(color: kText, fontSize: 18)),
        iconTheme: const IconThemeData(color: kText),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            SectionHeader(tx.bahasa),
            _Kartu(children: [
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'auto', label: Text(tx.bahasaOtomatis)),
                  const ButtonSegment(value: 'id', label: Text('Indo')),
                  const ButtonSegment(value: 'en', label: Text('Eng')),
                ],
                selected: {s.bahasa},
                onSelectionChanged: (v) => prov.aturBahasa(v.first),
              ),
              if (s.bahasa == 'auto')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(tx.bahasaOtomatisSub, style: const TextStyle(color: kSub, fontSize: 13)),
                ),
            ]),
            SectionHeader(tx.energi),
            _Kartu(children: [
              EnergiPicker(
                nilai: s.energiPerHari,
                onChanged: (v) => prov.simpanSettings(energiPerHari: v),
              ),
            ]),
            SectionHeader(tx.jamResetHarian),
            const _Kartu(children: [ResetSetting()]),
            SectionHeader(tx.notifikasi),
            const _Kartu(children: [_NotifSetting()]),
            SectionHeader(tx.jadwalPatch),
            const _Kartu(children: [_JadwalPatchInfo()]),
            SectionHeader(tx.pembagianEnergi),
            _Kartu(children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: s.karakterDulu,
                title: Text(tx.karakterDidahulukan, style: const TextStyle(color: kText, fontSize: 16)),
                subtitle: Text(
                  s.karakterDulu
                      ? tx.karakterDuluSub
                      : tx.targetDuluSub,
                  style: const TextStyle(color: kSub, fontSize: 13),
                ),
                onChanged: (v) => prov.simpanSettings(karakterDulu: v),
              ),
            ]),
            SectionHeader(tx.zonaBahaya),
            _Kartu(children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restart_alt, color: kRed),
                title: Text(tx.resetSemua, style: const TextStyle(color: kRed, fontSize: 16)),
                subtitle: Text(tx.resetSemuaSub,
                    style: TextStyle(color: kSub, fontSize: 13)),
                onTap: () => _konfirmasiReset(context),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _konfirmasiReset(BuildContext context) {
    final tx = context.tx;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBG2,
        title: Text(tx.resetSemuaTanya, style: const TextStyle(color: kRed)),
        content: Text(
          tx.resetSemuaIsi,
          style: const TextStyle(color: kText),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tx.batal, style: const TextStyle(color: kSub))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kRed),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<PlannerProvider>().resetSemua();
              showUndoSnack(context, tx.snackResetSemua);
            },
            child: Text(tx.reset),
          ),
        ],
      ),
    );
  }
}

class _Kartu extends StatelessWidget {
  final List<Widget> children;
  const _Kartu({required this.children});

  @override
  Widget build(BuildContext context) => Card(
        color: kBG2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(padding: const EdgeInsets.all(16), child: Column(children: children)),
      );
}

/// Pilihan energi harian: "level max (240)" atau angka sendiri.
class EnergiPicker extends StatefulWidget {
  final int nilai;
  final ValueChanged<int> onChanged;
  const EnergiPicker({super.key, required this.nilai, required this.onChanged});

  @override
  State<EnergiPicker> createState() => _EnergiPickerState();
}

class _EnergiPickerState extends State<EnergiPicker> {
  late final TextEditingController _ctrl = TextEditingController(text: '${widget.nilai}');
  late bool _max = widget.nilai == 240;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tx.levelMax, style: const TextStyle(color: kText, fontSize: 16)),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(tx.ya240)),
            ButtonSegment(value: false, label: Text(tx.belum)),
          ],
          selected: {_max},
          onSelectionChanged: (v) {
            setState(() => _max = v.first);
            if (_max) {
              _ctrl.text = '240';
              widget.onChanged(240);
            }
          },
        ),
        if (!_max) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: kText, fontSize: 20),
            decoration: InputDecoration(
              labelText: tx.energiPerHari,
              helperText: tx.energiPerHariBantu,
              border: const OutlineInputBorder(),
            ),
            onChanged: (v) {
              final n = int.tryParse(v.trim());
              if (n != null && n > 0) widget.onChanged(n);
            },
          ),
        ],
      ],
    );
  }
}

/// Jam pergantian hari game, dengan tombol − / +.
class ResetHourPicker extends StatelessWidget {
  final int jam;
  final ValueChanged<int> onChanged;
  const ResetHourPicker({super.key, required this.jam, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx.jamResetHarian, style: const TextStyle(color: kText, fontSize: 16)),
              Text(tx.jamTugasBerganti,
                  style: const TextStyle(color: kSub, fontSize: 13)),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline, color: kText),
          onPressed: () => onChanged((jam + 23) % 24),
        ),
        Text('${jam.toString().padLeft(2, '0')}:00',
            style: const TextStyle(color: kText, fontSize: 20, fontWeight: FontWeight.w700)),
        IconButton(
          icon: const Icon(Icons.add_circle_outline, color: kText),
          onPressed: () => onChanged((jam + 1) % 24),
        ),
      ],
    );
  }
}

/// Jam reset: otomatis (ikut server Global) atau manual.
class ResetSetting extends StatelessWidget {
  const ResetSetting({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final s = prov.settings;
    final otomatis = s.resetOtomatis ?? false;
    final jamServer = jamResetDefault().toString().padLeft(2, '0');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: otomatis,
          title: Text(tx.ikutiServer, style: const TextStyle(color: kText, fontSize: 16)),
          subtitle: Text(
            tx.ikutiServerSub(jamServer),
            style: const TextStyle(color: kSub, fontSize: 13),
          ),
          onChanged: (v) => prov.simpanSettings(resetOtomatis: v),
        ),
        if (!otomatis) ...[
          const Divider(color: kBG3),
          ResetHourPicker(
            jam: s.resetHour,
            onChanged: (v) => prov.simpanSettings(resetOtomatis: false, resetHour: v),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(tx.tugasBergantiJam('${s.resetHour.toString().padLeft(2, '0')}:00'),
                style: const TextStyle(color: kText, fontSize: 14)),
          ),
      ],
    );
  }
}

class _JadwalPatchInfo extends StatefulWidget {
  const _JadwalPatchInfo();

  @override
  State<_JadwalPatchInfo> createState() => _JadwalPatchInfoState();
}

class _JadwalPatchInfoState extends State<_JadwalPatchInfo> {
  bool _memuat = false;

  static String _tgl(Teks tx, DateTime d) => '${d.day} ${tx.namaBulanPendek[d.month - 1]} ${d.year}';

  Future<void> _perbarui() async {
    setState(() => _memuat = true);
    final ok = await context.read<PlannerProvider>().perbaruiJadwal();
    if (!mounted) return;
    setState(() => _memuat = false);
    showInfoSnack(context, ok ? context.tx.jadwalDiperbarui : context.tx.jadwalGagal);
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final today = prov.gameToday;
    final sekarang = prov.patchSaatIni;
    final berikut = prov.jadwal.daftar.where((p) => p.mulai.isAfter(DateTime.utc(today.year, today.month, today.day))).take(2);
    final waktu = prov.jadwalDiperbarui;

    Widget baris(PatchInfo p, {bool aktif = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(p.versi,
                    style: TextStyle(color: aktif ? kAccent : kText, fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              Expanded(
                child: Text(
                  '${_tgl(tx, p.mulai)} – ${_tgl(tx, p.akhir)}'
                  '${p.phase2 != null ? '\nPhase 2: ${_tgl(tx, p.phase2!)}' : ''}',
                  style: const TextStyle(color: kText, fontSize: 13),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: (p.perkiraan ? kYellow : kGreen).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(p.perkiraan ? tx.perkiraan : tx.resmi,
                    style: TextStyle(color: p.perkiraan ? kYellow : kGreen, fontSize: 11)),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tx.jadwalPenjelasan,
          style: const TextStyle(color: kSub, fontSize: 13),
        ),
        const SizedBox(height: 12),
        if (sekarang != null) baris(sekarang, aktif: true),
        for (final p in berikut) baris(p),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                waktu == null
                    ? tx.jadwalBawaan
                    : tx.jadwalWaktu('${waktu.day}/${waktu.month} ${waktu.hour.toString().padLeft(2, '0')}:${waktu.minute.toString().padLeft(2, '0')}'),
                style: const TextStyle(color: kSub, fontSize: 12),
              ),
            ),
            TextButton.icon(
              onPressed: _memuat ? null : _perbarui,
              icon: _memuat
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.refresh, size: 18),
              label: Text(tx.perbaruiSekarang),
            ),
          ],
        ),
      ],
    );
  }
}

/// Pengingat reset & event, serta jalan pintas ke panduan baterai.
class _NotifSetting extends StatefulWidget {
  const _NotifSetting();

  @override
  State<_NotifSetting> createState() => _NotifSettingState();
}

class _NotifSettingState extends State<_NotifSetting> {
  bool? _aman;

  @override
  void initState() {
    super.initState();
    _cekBaterai();
  }

  Future<void> _cekBaterai() async {
    final aman = await Sistem.bebasBaterai();
    if (mounted) setState(() => _aman = aman);
  }

  /// Nyalakan pengingat: minta izin notifikasi dulu.
  Future<void> _atur({bool? reset, bool? event}) async {
    final prov = context.read<PlannerProvider>();
    final nyala = (reset ?? false) || (event ?? false);
    if (nyala) {
      final izin = await NotifService.instance.mintaIzin();
      if (!mounted) return;
      if (!izin) {
        showInfoSnack(context, context.tx.izinNotifDitolak);
        return;
      }
    }
    await prov.simpanSettings(pengingatReset: reset, pengingatEvent: event);
  }

  Future<void> _aturMode(String mode) async {
    final prov = context.read<PlannerProvider>();
    await prov.simpanSettings(modePemandu: mode);
    if (mode == 'bubble' && !await BubbleService.izinAda() && mounted) {
      showInfoSnack(context, context.tx.izinBubbleNanti);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final s = context.watch<PlannerProvider>().settings;
    if (!NotifService.instance.didukung) {
      return Text(tx.notifHanyaAndroid, style: const TextStyle(color: kSub, fontSize: 13));
    }
    final jam = (s.resetHour - jamSebelumReset + 24) % 24;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tx.modePemanduLabel, style: const TextStyle(color: kText, fontSize: 16)),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'bubble', label: Text(tx.modeBubble), icon: const Icon(Icons.bubble_chart_outlined)),
            ButtonSegment(value: 'notif', label: Text(tx.notifikasi), icon: const Icon(Icons.notifications_none)),
          ],
          selected: {s.modePemandu},
          onSelectionChanged: (v) => _aturMode(v.first),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            s.modePemandu == 'bubble' ? tx.modeBubbleSub : tx.modeNotifSub,
            style: const TextStyle(color: kSub, fontSize: 13),
          ),
        ),
        if (s.modePemandu == 'bubble') ...[
          const SizedBox(height: 14),
          Text(tx.isiBubbleLabel, style: const TextStyle(color: kText, fontSize: 16)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'daftar', label: Text(tx.isiDaftar), icon: const Icon(Icons.list)),
              ButtonSegment(value: 'satu', label: Text(tx.isiSatu), icon: const Icon(Icons.filter_1)),
            ],
            selected: {s.isiBubble},
            onSelectionChanged: (v) => context.read<PlannerProvider>().simpanSettings(isiBubble: v.first),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              s.isiBubble == 'satu' ? tx.isiSatuSub : tx.isiDaftarSub,
              style: const TextStyle(color: kSub, fontSize: 13),
            ),
          ),
        ],
        const Divider(color: kBG3),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: s.pengingatReset,
          title: Text(tx.pengingatResetLabel, style: const TextStyle(color: kText, fontSize: 16)),
          subtitle: Text(tx.pengingatResetSub('${jam.toString().padLeft(2, '0')}:00'),
              style: const TextStyle(color: kSub, fontSize: 13)),
          onChanged: (v) => _atur(reset: v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: s.pengingatEvent,
          title: Text(tx.pengingatEventLabel, style: const TextStyle(color: kText, fontSize: 16)),
          subtitle: Text(tx.pengingatEventSub, style: const TextStyle(color: kSub, fontSize: 13)),
          onChanged: (v) => _atur(event: v),
        ),
        const Divider(color: kBG3),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            _aman == true ? Icons.battery_full : Icons.battery_alert,
            color: _aman == true ? kGreen : kYellow,
          ),
          title: Text(tx.panduanBaterai, style: const TextStyle(color: kText, fontSize: 16)),
          subtitle: Text(
            _aman == true ? tx.bateraiAman : tx.bateraiBelumAman,
            style: TextStyle(color: _aman == true ? kSub : kYellow, fontSize: 13),
          ),
          trailing: const Icon(Icons.chevron_right, color: kSub),
          onTap: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const PanduanBateraiScreen()));
            _cekBaterai();
          },
        ),
      ],
    );
  }
}
