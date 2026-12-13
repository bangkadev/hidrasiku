import 'package:flutter/material.dart';
import 'models/experiment_metrics.dart';
import 'ui/theme/app_theme.dart';
import 'widgets/experiment_summary_tab.dart';
import 'widgets/stateful_hydration_tab.dart';
import 'widgets/stateless_hydration_tab.dart';

// ============================================================================
// KONFIGURASI EKSPERIMEN 2 (HOT RELOAD VS HOT RESTART)
// 1. Isi air di Tab "Kondisi B: Stateful" hingga 1000 ml.
// 2. Ubah kWarnaTemaUtama ke Colors.indigo -> tekan Hot Reload (r) -> state
//    1000 ml TETAP bertahan dan aksen instrumen berubah ke Indigo.
// 3. Ubah kWarnaTemaUtama ke Colors.deepOrange -> tekan Hot Restart (R) ->
//    main() dijalankan ulang dan state kembali ke 0 ml.
// ============================================================================
const String kJudulAplikasi = 'HidrasiKu';
const MaterialColor kWarnaTemaUtama = Colors.teal;
const int kTargetHarianMl = 2000;

class HidrasiKuApp extends StatelessWidget {
  const HidrasiKuApp({super.key, this.seedColorOverride});

  final Color? seedColorOverride;

  @override
  Widget build(BuildContext context) {
    final Color activeSeed = seedColorOverride ?? kWarnaTemaUtama;
    return MaterialApp(
      title: '$kJudulAplikasi — Kelompok 11',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(activeSeed),
      home: const HidrasiKuHomePage(),
    );
  }
}

class HidrasiKuHomePage extends StatelessWidget {
  const HidrasiKuHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Container(
            decoration: const BoxDecoration(
              color: AppTheme.surfaceWhite,
              border: Border(
                bottom: BorderSide(color: AppTheme.hairlineBorder, width: 1),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1060),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(9),
                              child: Image.asset(
                                'assets/images/hidrasiku_logo.png',
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 11),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    kJudulAplikasi,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.inkPrimary,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  Text(
                                    'Kelompok 11 • Eksperimen Stateless vs Stateful & Hot Reload',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppTheme.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedBuilder(
                              animation: ExperimentMetrics.instance,
                              builder: (BuildContext context, Widget? child) {
                                return Tooltip(
                                  message:
                                      'Waktu awal eksekusi main() — tetap saat Hot Reload, berubah saat Hot Restart',
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.canvasBg,
                                      borderRadius: BorderRadius.circular(7),
                                      border: Border.all(
                                        color: AppTheme.hairlineBorder,
                                      ),
                                    ),
                                    child: Text(
                                      'main() ${ExperimentMetrics.instance.formattedMainStartTime}',
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.inkSecondary,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const Spacer(),
                        TabBar(
                          isScrollable: false,
                          dividerColor: Colors.transparent,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicatorWeight: 2.5,
                          indicatorColor: scheme.primary,
                          labelColor: scheme.primary,
                          unselectedLabelColor: AppTheme.inkMuted,
                          labelPadding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          labelStyle: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                          unselectedLabelStyle: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                          tabs: const <Widget>[
                            Tab(height: 40, text: 'Kondisi A: Stateless'),
                            Tab(height: 40, text: 'Kondisi B: Stateful'),
                            Tab(height: 40, text: 'Tabel & Analisis'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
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
