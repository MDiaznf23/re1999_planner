import 'package:flutter/foundation.dart';

/// Indeks tab utama.
const tabHariIni = 0;
const tabPlanner = 1;
const tabProgress = 2;
const tabKelola = 3;

/// Minta pindah tab dari layar mana saja (misal "Tambah target → Karakter" membuka Planner).
final mintaPindahTab = ValueNotifier<int?>(null);
