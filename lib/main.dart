import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/konteks.dart';
import 'providers/planner_provider.dart';
import 'overlay/bubble_app.dart';
import 'services/bubble_service.dart';
import 'services/notif_service.dart';
import 'screens/kelola_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'widgets/home_screen_colors.dart';
import 'widgets/navigasi.dart';
import 'widgets/pemandu_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) {
        final prov = PlannerProvider();
        prov.init().then((_) => NotifService.instance.pasang(prov));
        return prov;
      },
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final kode = context.select<PlannerProvider, String>((p) => p.loading ? 'id' : p.kodeBahasa);
    return MaterialApp(
      title: 'Reverse 1999 Planner',
      debugShowCheckedModeBanner: false,
      locale: Locale(kode),
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBG,
        colorScheme: const ColorScheme.dark(
          primary: kAccent,
          secondary: kGreen,
          surface: kBG2,
          error: kRed,
        ),
        textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 15)),
        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(color: kSub),
          helperStyle: TextStyle(color: kSub),
        ),
      ),
      home: const Root(),
    );
  }
}

/// Memilih layar awal & memeriksa pergantian hari setiap app dibuka lagi.
class Root extends StatefulWidget {
  const Root({super.key});

  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> with WidgetsBindingObserver {
  /// Kapan app terakhir ditinggal (untuk tanya "Sudah dikerjakan semua?").
  DateTime? _pergi;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    context.read<PlannerProvider>().bahasaHpBerubah();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pergi = DateTime.now();
      BubbleService.appDiDepan(false);
    } else if (state == AppLifecycleState.resumed) {
      BubbleService.appDiDepan(true);
      _kembali();
    }
  }

  Future<void> _kembali() async {
    final prov = context.read<PlannerProvider>();
    if (prov.loading) return;
    final pergi = _pergi;
    _pergi = null;
    // Data bisa berubah lewat tombol notifikasi saat app di belakang.
    await prov.muatUlang();
    if (!mounted || pergi == null) return;
    if (DateTime.now().difference(pergi) >= const Duration(seconds: 30)) {
      await tanyaSetelahMain(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PlannerProvider>();
    if (prov.loading) {
      return const Scaffold(
        backgroundColor: kBG,
        body: Center(child: CircularProgressIndicator(color: kAccent)),
      );
    }
    if (!prov.settings.onboardingSelesai) return const OnboardingScreen();
    return const MainNavigation();
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  /// Tab Planner (WebView) baru dibuat saat pertama kali dibuka, supaya app
  /// tidak memuat web / memakai kuota kalau tidak sedang dipakai.
  bool _plannerDibuka = false;

  void _pilih(int i) {
    setState(() {
      _index = i;
      if (i == tabPlanner) _plannerDibuka = true;
    });
  }

  void _dimintaPindah() {
    final i = mintaPindahTab.value;
    if (i == null) return;
    mintaPindahTab.value = null;
    // tutup layar yang terbuka di atas tab, lalu pindah
    Navigator.of(context).popUntil((r) => r.isFirst);
    _pilih(i);
  }

  @override
  void initState() {
    super.initState();
    mintaPindahTab.addListener(_dimintaPindah);
  }

  @override
  void dispose() {
    mintaPindahTab.removeListener(_dimintaPindah);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final belum = context.select<PlannerProvider, int>((p) => p.plan.belum.length);
    context.select<PlannerProvider, String>((p) => p.kodeBahasa); // bangun ulang saat bahasa diganti
    final tx = context.tx;
    return Scaffold(
      backgroundColor: kBG,
      body: IndexedStack(
        index: _index,
        children: [
          const TodayScreen(),
          _plannerDibuka ? PlannerScreen(onKarakterDisimpan: () => _pilih(0)) : const SizedBox.shrink(),
          const ProgressScreen(),
          const KelolaScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _pilih,
        backgroundColor: kBG2,
        indicatorColor: kAccent.withValues(alpha: 0.25),
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: belum > 0,
              label: Text('$belum'),
              child: const Icon(Icons.today_outlined),
            ),
            selectedIcon: const Icon(Icons.today),
            label: tx.navHariIni,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calculate_outlined),
            selectedIcon: const Icon(Icons.calculate),
            label: tx.navPlanner,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: tx.navProgress,
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune_outlined),
            selectedIcon: const Icon(Icons.tune),
            label: tx.navKelola,
          ),
        ],
      ),
    );
  }
}

/// Titik masuk bubble melayang (dipanggil flutter_overlay_window, engine terpisah).
@pragma('vm:entry-point')
void overlayMain() => jalankanBubble();
