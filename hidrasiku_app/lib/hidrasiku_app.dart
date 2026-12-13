import 'package:flutter/material.dart';
import 'widgets/experiment_summary_tab.dart';
import 'widgets/stateful_hydration_tab.dart';
import 'widgets/stateless_hydration_tab.dart';

// ============================================================================
// KONFIGURASI EKSPERIMEN 2 (HOT RELOAD VS HOT RESTART)
// Saat live demo Eksperimen 2:
// 1. Tambahkan air di Tab "Kondisi B (Stateful)" hingga 1000 ml.
// 2. Ubah kWarnaTemaUtama (misal dari Colors.teal menjadi Colors.indigo)
//    atau ubah kJudulAplikasi di bawah ini.
// 3. Lakukan Hot Reload -> warna berubah, angka 1000 ml TETAP bertahan.
// 4. Lakukan Hot Restart -> warna berubah, angka kembali RESET ke 0 ml.
// ============================================================================
const String kJudulAplikasi = 'HidrasiKu - Eksperimen Kelompok 11';
const MaterialColor kWarnaTemaUtama = Colors.teal;
const int kTargetHarianMl = 2000;

class HidrasiKuApp extends StatelessWidget {
  const HidrasiKuApp({super.key, this.seedColorOverride});

  final Color? seedColorOverride;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kJudulAplikasi,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColorOverride ?? kWarnaTemaUtama,
        ),
        useMaterial3: true,
      ),
      home: const HidrasiKuHomePage(),
    );
  }
}

class HidrasiKuHomePage extends StatelessWidget {
  const HidrasiKuHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                kJudulAplikasi,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              Text(
                'Studi Eksperimen: StatelessWidget vs StatefulWidget & Hot Reload',
                style: TextStyle(fontSize: 11),
              ),
            ],
          ),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(
                icon: Icon(Icons.lock_outline),
                text: 'Kondisi A: Stateless',
              ),
              Tab(
                icon: Icon(Icons.refresh),
                text: 'Kondisi B: Stateful',
              ),
              Tab(
                icon: Icon(Icons.analytics_outlined),
                text: 'Tabel & Analisis',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            StatelessHydrationTab(memoryBox: HydrationMemoryBox()),
            const StatefulHydrationTab(),
            const ExperimentSummaryTab(),
          ],
        ),
      ),
    );
  }
}
