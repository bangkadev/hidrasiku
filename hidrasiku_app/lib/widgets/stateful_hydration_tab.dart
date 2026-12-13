import 'package:flutter/material.dart';
import '../hidrasiku_app.dart';
import '../models/experiment_metrics.dart';

class StatefulHydrationTab extends StatefulWidget {
  const StatefulHydrationTab({super.key});

  @override
  State<StatefulHydrationTab> createState() => _StatefulHydrationTabState();
}

class _StatefulHydrationTabState extends State<StatefulHydrationTab>
    with AutomaticKeepAliveClientMixin {
  int _currentMl = 0;
  final ValueNotifier<int> _lastFrameMicrosNotifier = ValueNotifier<int>(0);

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _lastFrameMicrosNotifier.dispose();
    super.dispose();
  }

  void _tambahAir(int ml) {
    final Stopwatch stopwatch = Stopwatch()..start();

    // Memanggil setState() menandai Element ini sebagai "dirty" pada Flutter
    // framework, sehingga metode build() dijadwalkan untuk dieksekusi ulang.
    setState(() {
      _currentMl += ml;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      stopwatch.stop();
      final int elapsed = stopwatch.elapsedMicroseconds;
      _lastFrameMicrosNotifier.value = elapsed;
      ExperimentMetrics.instance.recordStatefulTap(
        addedMl: ml,
        newTotalMl: _currentMl,
        rebuildMicros: elapsed,
      );
    });
  }

  void _resetAir() {
    final Stopwatch stopwatch = Stopwatch()..start();
    setState(() {
      _currentMl = 0;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      stopwatch.stop();
      final int elapsed = stopwatch.elapsedMicroseconds;
      _lastFrameMicrosNotifier.value = elapsed;
      ExperimentMetrics.instance.recordStatefulReset(elapsed);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ExperimentMetrics.instance.recordStatefulBuild(_currentMl);

    final double progress = (_currentMl / kTargetHarianMl).clamp(0.0, 1.0);
    final bool targetTercapai = _currentMl >= kTargetHarianMl;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'KONDISI B (StatefulWidget + setState): Memiliki objek State yang '
              'bertahan di memori. Setiap pemanggilan setState() menandai widget '
              'sebagai dirty dan memicu build() ulang untuk memperbarui layar.',
              style: TextStyle(fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  Icon(
                    targetTercapai ? Icons.verified : Icons.water_drop,
                    size: 48,
                    color: scheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    targetTercapai
                        ? 'Target Hidrasi Harian Tercapai!'
                        : 'Tampilan UI StatefulWidget',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          targetTercapai ? FontWeight.bold : FontWeight.normal,
                      color: targetTercapai ? scheme.primary : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_currentMl / $kTargetHarianMl ml',
                    key: const Key('stateful_displayed_ml'),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Capaian di Layar: ${(progress * 100).toStringAsFixed(0)}% '
                    '(${(_currentMl / 250).floor()} gelas @250ml)',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jumlah pemanggilan build() widget ini: '
                    '${ExperimentMetrics.instance.statefulBuildCount}x',
                    key: const Key('stateful_build_count'),
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: <Widget>[
              FilledButton.icon(
                key: const Key('stateful_add_250'),
                onPressed: () => _tambahAir(250),
                icon: const Icon(Icons.local_drink),
                label: const Text('+250 ml (Gelas)'),
              ),
              ElevatedButton.icon(
                key: const Key('stateful_add_500'),
                onPressed: () => _tambahAir(500),
                icon: const Icon(Icons.sports_bar),
                label: const Text('+500 ml (Botol)'),
              ),
              OutlinedButton.icon(
                key: const Key('stateful_reset'),
                onPressed: _resetAir,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset (0 ml)'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder<int>(
            valueListenable: _lastFrameMicrosNotifier,
            builder: (BuildContext context, int micros, Widget? child) {
              final ExperimentMetrics m = ExperimentMetrics.instance;
              return Card(
                color: Colors.teal.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Row(
                        children: <Widget>[
                          Icon(Icons.speed, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Metrik Eksekusi StatefulWidget (Bukti Eksperimen)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      Text('• Jumlah klik tombol: ${m.statefulTapCount}x'),
                      Text(
                        '• Nilai _currentMl di State: $_currentMl ml (SINKRON dengan UI)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '• Pemanggilan StatefulWidget.build(): ${m.statefulBuildCount}x '
                        '(bertambah +1 setiap setState)',
                      ),
                      Text(
                        '• Waktu siklus setState -> render frame terakhir: $micros µs '
                        '(${(micros / 1000).toStringAsFixed(2)} ms)',
                      ),
                    ],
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
