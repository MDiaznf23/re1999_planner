import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/event_ops.dart';
import '../logic/game_day.dart';
import '../logic/today_planner.dart';
import '../l10n/konteks.dart';
import '../providers/planner_provider.dart';
import '../widgets/home_screen_colors.dart';
import '../widgets/ui.dart';

enum _PilihanAkhir { akhirPatch, phase1, lain }

/// Tambah / ubah event limited dalam satu layar.
class EventFormScreen extends StatefulWidget {
  /// null = event baru (kosong).
  final EventForm? awal;
  const EventFormScreen({super.key, this.awal});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _KoinCtrl {
  final String? resourceId;
  final TextEditingController nama;
  final TextEditingController target;
  _KoinCtrl(KoinForm k)
      : resourceId = k.resourceId,
        nama = TextEditingController(text: k.nama),
        target = TextEditingController(text: k.target > 0 ? '${k.target}' : '');
  void dispose() {
    nama.dispose();
    target.dispose();
  }
}

class _StageCtrl {
  final String? activityId;
  final TextEditingController nama;
  final TextEditingController energi;
  final TextEditingController maxRun;

  /// satu controller per koin (urutan sama dengan daftar koin)
  final List<TextEditingController> hasil;
  _StageCtrl(StageForm st, int jumlahKoin)
      : activityId = st.activityId,
        nama = TextEditingController(text: st.nama),
        energi = TextEditingController(text: '${st.energi}'),
        maxRun = TextEditingController(text: st.maxRun?.toString() ?? ''),
        hasil = [
          for (var i = 0; i < jumlahKoin; i++)
            TextEditingController(text: (st.hasil[i] ?? 0) > 0 ? '${st.hasil[i]}' : ''),
        ];
  void dispose() {
    nama.dispose();
    energi.dispose();
    maxRun.dispose();
    for (final c in hasil) {
      c.dispose();
    }
  }
}

class _EventFormScreenState extends State<EventFormScreen> {
  late String? _kunci;
  TextEditingController _nama = TextEditingController();
  late String _deadline;
  late bool _allIn;
  late _PilihanAkhir _pilihan;
  final List<_KoinCtrl> _koin = [];
  final List<_StageCtrl> _stage = [];

  @override
  void initState() {
    super.initState();
    final prov = context.read<PlannerProvider>();
    _isi(widget.awal ?? EventForm.kosong(prov.deadlineDefault()));
  }

  /// Controller yang dibuang baru di-dispose setelah frame berikutnya, supaya
  /// TextField yang masih memakainya selesai dilepas dulu.
  void _buangNanti(VoidCallback buang) {
    WidgetsBinding.instance.addPostFrameCallback((_) => buang());
  }

  void _isi(EventForm f) {
    final koinLama = List.of(_koin);
    final stageLama = List.of(_stage);
    final namaLama = _nama;
    _buangNanti(() {
      for (final k in koinLama) {
        k.dispose();
      }
      for (final s in stageLama) {
        s.dispose();
      }
      namaLama.dispose();
    });
    _koin
      ..clear()
      ..addAll(f.koin.map(_KoinCtrl.new));
    _stage
      ..clear()
      ..addAll(f.stage.map((st) => _StageCtrl(st, f.koin.length)));
    _kunci = f.kunci;
    _nama = TextEditingController(text: f.nama);
    _deadline = f.deadline;
    _allIn = f.allIn;
    _pilihan = _tebakPilihan(f.deadline);
  }

  _PilihanAkhir _tebakPilihan(String deadline) {
    final prov = context.read<PlannerProvider>();
    final akhir = prov.jadwal.deadlineAkhirPatch(prov.gameToday);
    final p1 = prov.jadwal.deadlineAkhirPhase1(prov.gameToday);
    if (akhir != null && formatGameDate(akhir) == deadline) return _PilihanAkhir.akhirPatch;
    if (p1 != null && formatGameDate(p1) == deadline) return _PilihanAkhir.phase1;
    return _PilihanAkhir.lain;
  }

  @override
  void dispose() {
    _nama.dispose();
    for (final k in _koin) {
      k.dispose();
    }
    for (final s in _stage) {
      s.dispose();
    }
    super.dispose();
  }

  EventForm _keForm() => EventForm(
        kunci: _kunci,
        nama: _nama.text,
        deadline: _deadline,
        allIn: _allIn,
        koin: [
          for (final k in _koin)
            KoinForm(resourceId: k.resourceId, nama: k.nama.text, target: int.tryParse(k.target.text.trim()) ?? 0),
        ],
        stage: [
          for (final s in _stage)
            StageForm(
              activityId: s.activityId,
              nama: s.nama.text,
              energi: int.tryParse(s.energi.text.trim()) ?? 0,
              maxRun: int.tryParse(s.maxRun.text.trim()),
              hasil: {
                for (var i = 0; i < s.hasil.length; i++)
                  if ((int.tryParse(s.hasil[i].text.trim()) ?? 0) > 0) i: int.parse(s.hasil[i].text.trim()),
              },
            ),
        ],
      );

  void _simpan() {
    final f = _keForm();
    final tx = context.tx;
    final salah = f.periksa(tx);
    if (salah != null) {
      showInfoSnack(context, salah);
      return;
    }
    context.read<PlannerProvider>().simpanEventForm(f);
    Navigator.pop(context);
    showUndoSnack(context, _kunci == null ? tx.snackDitambahkan(f.nama.trim()) : tx.snackDisimpan(f.nama.trim()));
  }

  void _tambahKoin() {
    setState(() {
      _koin.add(_KoinCtrl(KoinForm(nama: '', target: 0)));
      for (final s in _stage) {
        s.hasil.add(TextEditingController());
      }
    });
  }

  void _hapusKoin(int i) {
    setState(() {
      final k = _koin.removeAt(i);
      final hasil = [for (final s in _stage) s.hasil.removeAt(i)];
      _buangNanti(() {
        k.dispose();
        for (final c in hasil) {
          c.dispose();
        }
      });
    });
  }

  Future<void> _salinDariSebelumnya() async {
    final prov = context.read<PlannerProvider>();
    final tx = context.tx;
    final events = prov.semuaEvent;
    final pilih = await showModalBottomSheet<RingkasanEvent>(
      context: context,
      backgroundColor: kBG2,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(tx.salinDariSebelumnya,
                  style: const TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.w600)),
            ),
            for (final e in events)
              ListTile(
                leading: Icon(e.aktif ? Icons.event : Icons.history, color: kSub),
                title: Text(e.nama, style: const TextStyle(color: kText, fontSize: 16)),
                subtitle: Text(
                  tx.ringkasEvent(e.koin.length, e.stage.length, tanggalTampil(e.deadline)),
                  style: const TextStyle(color: kSub, fontSize: 13),
                ),
                onTap: () => Navigator.pop(ctx, e),
              ),
          ],
        ),
      ),
    );
    if (pilih == null || !mounted) return;
    final f = salinEvent(pilih, prov.deadlineDefault());
    setState(() => _isi(f));
  }

  Future<void> _pilihTanggal() async {
    final prov = context.read<PlannerProvider>();
    final awal = DateTime.tryParse(_deadline) ?? prov.gameToday;
    final d = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(2023),
      lastDate: DateTime(2035),
      helpText: context.tx.hariTerakhirEvent,
    );
    if (d != null) {
      setState(() {
        _deadline = formatGameDate(d);
        _pilihan = _PilihanAkhir.lain;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.tx;
    final prov = context.watch<PlannerProvider>();
    final today = prov.gameToday;
    final patch = prov.patchSaatIni;
    final akhirPatch = prov.jadwal.deadlineAkhirPatch(today);
    final akhirP1 = prov.jadwal.deadlineAkhirPhase1(today);
    final adaEventLain = prov.semuaEvent.where((e) => e.kunci != _kunci).isNotEmpty;
    final sisa = sisaHariDeadline(_deadline, today);

    return Scaffold(
      backgroundColor: kBG,
      appBar: AppBar(
        backgroundColor: kBG3,
        iconTheme: const IconThemeData(color: kText),
        title: Text(_kunci == null ? tx.eventBaru : tx.ubahEvent, style: const TextStyle(color: kText, fontSize: 18)),
        actions: [
          if (_kunci != null)
            IconButton(
              tooltip: tx.hapusEvent,
              icon: const Icon(Icons.delete_outline, color: kRed),
              onPressed: () {
                final nama = _nama.text.trim();
                context.read<PlannerProvider>().hapusEventDenganKunci(_kunci!);
                Navigator.pop(context);
                showUndoSnack(context, tx.snackDihapus(nama));
              },
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            if (_kunci == null && adaEventLain)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: kAccent,
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: kAccent),
                ),
                onPressed: _salinDariSebelumnya,
                icon: const Icon(Icons.content_copy),
                label: Text(tx.salinDariSebelumnya, style: const TextStyle(fontSize: 15)),
              ),

            // ── Nama & tanggal ──
            SectionHeader(tx.event),
            _Kartu(children: [
              TextField(
                controller: _nama,
                style: const TextStyle(color: kText, fontSize: 17),
                decoration: InputDecoration(labelText: tx.namaEvent, hintText: tx.contohNamaEvent),
              ),
              const SizedBox(height: 16),
              Text(tx.berakhir, style: const TextStyle(color: kSub, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (akhirPatch != null)
                    ChoiceChip(
                      label: Text(tx.akhirPatch(patch?.versi ?? '').trim()),
                      selected: _pilihan == _PilihanAkhir.akhirPatch,
                      onSelected: (_) => setState(() {
                        _pilihan = _PilihanAkhir.akhirPatch;
                        _deadline = formatGameDate(akhirPatch);
                      }),
                    ),
                  if (akhirP1 != null)
                    ChoiceChip(
                      label: Text(tx.akhirPhase1),
                      selected: _pilihan == _PilihanAkhir.phase1,
                      onSelected: (_) => setState(() {
                        _pilihan = _PilihanAkhir.phase1;
                        _deadline = formatGameDate(akhirP1);
                      }),
                    ),
                  ChoiceChip(
                    label: Text(tx.tanggalLain),
                    selected: _pilihan == _PilihanAkhir.lain,
                    onSelected: (_) => _pilihTanggal(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tx.hariTerakhirTanggal(tanggalTampil(_deadline)) +
                    (sisa > 0 ? tx.kurungHariLagi(sisa) : tx.kurungSudahLewat) +
                    (patch != null && patch.perkiraan && _pilihan != _PilihanAkhir.lain ? tx.titikPerkiraan : ''),
                style: TextStyle(color: sisa > 0 ? kText : kRed, fontSize: 14),
              ),
              if (_pilihan == _PilihanAkhir.akhirPatch)
                Text(
                  tx.dibuatSebelumAkhir(prov.jadwal.eventTutupHariSebelumAkhir),
                  style: const TextStyle(color: kSub, fontSize: 12),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _allIn,
                title: Text(tx.allInKejar, style: const TextStyle(color: kText, fontSize: 15)),
                subtitle: Text(tx.allInMati, style: const TextStyle(color: kSub, fontSize: 12)),
                onChanged: (v) => setState(() => _allIn = v),
              ),
            ]),

            // ── Koin ──
            SectionHeader(tx.koinDikumpulkan),
            _Kartu(children: [
              for (var i = 0; i < _koin.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _koin[i].nama,
                          style: const TextStyle(color: kText, fontSize: 15),
                          decoration: InputDecoration(labelText: tx.namaKoin),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _koin[i].target,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: kText, fontSize: 15),
                          decoration: InputDecoration(labelText: tx.target),
                        ),
                      ),
                      if (_koin.length > 1)
                        IconButton(
                          icon: const Icon(Icons.close, color: kSub),
                          onPressed: () => _hapusKoin(i),
                        ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _tambahKoin,
                  icon: const Icon(Icons.add),
                  label: Text(tx.jenisKoinLain),
                ),
              ),
            ]),

            // ── Stage ──
            SectionHeader(tx.stageDifarm),
            for (var s = 0; s < _stage.length; s++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _Kartu(children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _stage[s].nama,
                          style: const TextStyle(color: kText, fontSize: 15),
                          decoration: InputDecoration(labelText: tx.namaStage, hintText: tx.contohNamaStage),
                        ),
                      ),
                      if (_stage.length > 1)
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: kRed),
                          onPressed: () => setState(() {
                            final buang = _stage.removeAt(s);
                            _buangNanti(buang.dispose);
                          }),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _stage[s].energi,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: kText, fontSize: 15),
                          decoration: InputDecoration(labelText: tx.energiPerRun, helperText: tx.nolGratis),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _stage[s].maxRun,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: kText, fontSize: 15),
                          decoration: InputDecoration(labelText: tx.maksRunHari, helperText: tx.kosongBebas),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var k = 0; k < _koin.length; k++)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _koin[k].nama.text.trim().isEmpty ? tx.koinKePerRun(k + 1) : tx.namaPerRun(_koin[k].nama.text.trim()),
                            style: const TextStyle(color: kText, fontSize: 14),
                          ),
                        ),
                        SizedBox(
                          width: 110,
                          child: TextField(
                            controller: _stage[s].hasil[k],
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: kText, fontSize: 15),
                            decoration: const InputDecoration(isDense: true, hintText: '0'),
                          ),
                        ),
                      ],
                    ),
                ]),
              ),
            TextButton.icon(
              onPressed: () => setState(() => _stage.add(_StageCtrl(StageForm(nama: '', energi: 20), _koin.length))),
              icon: const Icon(Icons.add),
              label: Text(tx.stageLain),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: kAccent,
              foregroundColor: kBG,
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: _simpan,
            child: Text(tx.simpanEvent, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
        ),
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      );
}
