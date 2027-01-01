import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/planner_provider.dart';
import 'teks.dart';

export 'teks.dart';

extension TeksDariContext on BuildContext {
  /// Teks dalam bahasa yang dipilih. Aman dipakai di build maupun callback.
  ///
  /// Saat dipanggil di build, widget ikut "berlangganan" ke bahasa app,
  /// jadi layar yang sedang terbuka langsung berganti bahasa.
  Teks get tx {
    try {
      Localizations.maybeLocaleOf(this);
    } catch (_) {
      // Dipanggil di luar build (misal callback setelah layar ditutup): abaikan.
    }
    return Provider.of<PlannerProvider>(this, listen: false).tx;
  }
}
