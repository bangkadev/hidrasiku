// ============================================================================
// VERSI SINGLE-FILE SIAP TEMPEL KE DARTPAD (https://dartpad.dev) ATAU FLUTLAB
// Aplikasi: HidrasiKu - Studi Praktikal Eksperimen Kelompok 11
// Topik   : Membangun Aplikasi Pertama dengan Flutter
// ============================================================================

import 'package:flutter/material.dart';

const String kJudulAplikasi = 'HidrasiKu - Eksperimen Kelompok 11';
const MaterialColor kWarnaTemaUtama = Colors.teal;
const int kTargetHarianMl = 2000;

void main() {
  ExperimentMetrics.instance.markMainExecuted();
  runApp(const HidrasiKuApp());
}

class ExperimentMetrics extends ChangeNotifier {
  ExperimentMetrics._();
  static final ExperimentMetrics instance = ExperimentMetrics._();

  DateTime mainStartTime = DateTime.now();

  int statelessTapCount = 0;
  int statelessMemoryMl = 0;
  int statelessUiDisplayedMl = 0;
  int statelessBuildCount = 0;

  int statefulTapCount = 0;
  int statefulMemoryMl = 0;
  int statefulUiDisplayedMl = 0;
  int statefulBuildCount = 0;
  int lastRebuildMicros = 0;

  final List<String> logs = <String>[];

  void markMainExecuted() {
    mainStartTime = DateTime.now();
    statelessTapCount = 0;
    statelessMemoryMl = 0;
    statelessUiDisplayedMl = 0;
    statelessBuildCount = 0;
    statefulTapCount = 0;
    statefulMemoryMl = 0;
    statefulUiDisplayedMl = 0;
    statefulBuildCount = 0;
    lastRebuildMicros = 0;
    logs.clear();
    addLog('MAIN', 'Fungsi main() dijalankan pada ${_formatTime(mainStartTime)}');
  }

  void recordStatelessBuild(int displayedMl) {
    statelessBuildCount++;
    statelessUiDisplayedMl = displayedMl;
  }

  void recordStatelessTap(int addedMl) {
    statelessTapCount++;
    statelessMemoryMl += addedMl;
    addLog(
      'KONDISI-A (Stateless)',
      'Klik #$statelessTapCount (+$addedMl ml) -> Memori: $statelessMemoryMl ml | '
          'UI tetap: $statelessUiDisplayedMl ml | build(): $statelessBuildCount',
    );
    notifyListeners();
  }

  void resetStatelessMemory() {
    statelessTapCount = 0;
    statelessMemoryMl = 0;
    addLog('KONDISI-A (Stateless)', 'Memori di-reset ke 0 ml.');
    notifyListeners();
  }

  void recordStatefulBuild(int displayedMl) {
    statefulBuildCount++;
    statefulUiDisplayedMl = displayedMl;
  }

  void recordStatefulTap({
    required int addedMl,
    required int newTotalMl,
    required int rebuildMicros,
  }) {
    statefulTapCount++;
    statefulMemoryMl = newTotalMl;
    statefulUiDisplayedMl = newTotalMl;
    lastRebuildMicros = rebuildMicros;
    addLog(
      'KONDISI-B (Stateful)',
      'Klik #$statefulTapCount (+$addedMl ml) -> Memori & UI: $newTotalMl ml | '
          'build(): $statefulBuildCount | Durasi: $rebuildMicros µs',
    );
    notifyListeners();
  }

  void recordStatefulReset(int rebuildMicros) {
    statefulTapCount = 0;
    statefulMemoryMl = 0;
    statefulUiDisplayedMl = 0;
    lastRebuildMicros = rebuildMicros;
    addLog('KONDISI-B (Stateful)', 'State di-reset ke 0 ml via setState().');
    notifyListeners();
  }

  void addLog(String tag, String message) {
    final String entry = '[${_formatTime(DateTime.now())}] [$tag] $message';
    logs.insert(0, entry);
    if (logs.length > 40) logs.removeLast();
    debugPrint(entry);
  }

  String get formattedMainStartTime => _formatTime(mainStartTime);

  static String _formatTime(DateTime dt) {
    final String h = dt.hour.toString().padLeft(2, '0');
    final String m = dt.minute.toString().padLeft(2, '0');
    final String s = dt.second.toString().padLeft(2, '0');
    final String ms = dt.millisecond.toString().padLeft(3, '0');
    return '$h:$m:$s.$ms';
  }
}

class HydrationMemoryBox {
  int waterInMemoryMl = 0;
}

class HidrasiKuApp extends StatelessWidget {
  const HidrasiKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kJudulAplikasi,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kWarnaTemaUtama),
        useMaterial3: true,
      ),
      home: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text(kJudulAplikasi),
            bottom: const TabBar(
              tabs: <Widget>[
                Tab(icon: Icon(Icons.lock_outline), text: 'Kondisi A: Stateless'),
                Tab(icon: Icon(Icons.refresh), text: 'Kondisi B: Stateful'),
                Tab(icon: Icon(Icons.analytics_outlined), text: 'Tabel & Analisis'),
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
      ),
    );
  }
}

class StatelessHydrationTab extends StatelessWidget {
  const StatelessHydrationTab({
    super.key,
    required this.memoryBox,
    this.displayedWaterMl = 0,
  });

  final int displayedWaterMl;
  final HydrationMemoryBox memoryBox;

  @override
  Widget build(BuildContext context) {
    ExperimentMetrics.instance.recordStatelessBuild(displayedWaterMl);
    final double progress = (displayedWaterMl / kTargetHarianMl).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  const Text('Tampilan UI StatelessWidget'),
                  const SizedBox(height: 6),
                  Text(
                    '$displayedWaterMl / $kTargetHarianMl ml',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: progress, minHeight: 10),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.center,
            children: <Widget>[
              ElevatedButton(
                onPressed: () {
                  memoryBox.waterInMemoryMl += 250;
                  ExperimentMetrics.instance.recordStatelessTap(250);
                },
                child: const Text('+250 ml'),
              ),
              OutlinedButton(
                onPressed: () {
                  memoryBox.waterInMemoryMl = 0;
                  ExperimentMetrics.instance.resetStatelessMemory();
                },
                child: const Text('Reset Memori'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: ExperimentMetrics.instance,
            builder: (BuildContext context, Widget? child) {
              final ExperimentMetrics m = ExperimentMetrics.instance;
              return Card(
                color: Colors.amber.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Monitor Memori:\n'
                    '• Klik: ${m.statelessTapCount}x\n'
                    '• Memori RAM: ${m.statelessMemoryMl} ml\n'
                    '• Tampilan UI: ${m.statelessUiDisplayedMl} ml\n'
                    '• Panggilan build(): ${m.statelessBuildCount}x',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class StatefulHydrationTab extends StatefulWidget {
  const StatefulHydrationTab({super.key});

  @override
  State<StatefulHydrationTab> createState() => _StatefulHydrationTabState();
}

class _StatefulHydrationTabState extends State<StatefulHydrationTab>
    with AutomaticKeepAliveClientMixin {
  int _currentMl = 0;
  final ValueNotifier<int> _lastMicros = ValueNotifier<int>(0);

  @override
  bool get wantKeepAlive => true;

  void _tambah(int ml) {
    final Stopwatch sw = Stopwatch()..start();
    setState(() => _currentMl += ml);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      sw.stop();
      _lastMicros.value = sw.elapsedMicroseconds;
      ExperimentMetrics.instance.recordStatefulTap(
        addedMl: ml,
        newTotalMl: _currentMl,
        rebuildMicros: sw.elapsedMicroseconds,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ExperimentMetrics.instance.recordStatefulBuild(_currentMl);
    final double progress = (_currentMl / kTargetHarianMl).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  const Text('Tampilan UI StatefulWidget'),
                  const SizedBox(height: 6),
                  Text(
                    '$_currentMl / $kTargetHarianMl ml',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: progress, minHeight: 10),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            alignment: WrapAlignment.center,
            children: <Widget>[
              FilledButton(
                onPressed: () => _tambah(250),
                child: const Text('+250 ml'),
              ),
              OutlinedButton(
                onPressed: () {
                  final Stopwatch sw = Stopwatch()..start();
                  setState(() => _currentMl = 0);
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    sw.stop();
                    _lastMicros.value = sw.elapsedMicroseconds;
                    ExperimentMetrics.instance
                        .recordStatefulReset(sw.elapsedMicroseconds);
                  });
                },
                child: const Text('Reset (0 ml)'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<int>(
            valueListenable: _lastMicros,
            builder: (BuildContext context, int micros, Widget? child) {
              final ExperimentMetrics m = ExperimentMetrics.instance;
              return Card(
                color: Colors.teal.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Metrik StatefulWidget:\n'
                    '• Klik: ${m.statefulTapCount}x\n'
                    '• State & UI: $_currentMl ml\n'
                    '• Panggilan build(): ${m.statefulBuildCount}x\n'
                    '• Durasi rebuild terakhir: $micros µs',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ExperimentSummaryTab extends StatelessWidget {
  const ExperimentSummaryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ExperimentMetrics.instance,
      builder: (BuildContext context, Widget? child) {
        final ExperimentMetrics m = ExperimentMetrics.instance;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Perbandingan Ringkas:\n'
                  '• Stateless -> Memori: ${m.statelessMemoryMl} ml | UI: ${m.statelessUiDisplayedMl} ml | build(): ${m.statelessBuildCount}x\n'
                  '• Stateful  -> Memori: ${m.statefulMemoryMl} ml | UI: ${m.statefulUiDisplayedMl} ml | build(): ${m.statefulBuildCount}x\n'
                  '• Waktu main(): ${m.formattedMainStartTime}',
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...m.logs.map((String e) => Text(e, style: const TextStyle(fontSize: 11))),
          ],
        );
      },
    );
  }
}
