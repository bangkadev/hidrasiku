import 'package:flutter/material.dart';
import '../hidrasiku_app.dart';
import '../models/experiment_metrics.dart';
import '../ui/theme/app_theme.dart';
import 'hydration_vessel_gauge.dart';
import 'telemetry_widgets.dart';

const double _kWideScreenBreakpoint = 760.0;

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

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth > _kWideScreenBreakpoint;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 1060 : 540),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 6,
                          child: _buildInstrumentCard(context),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 5,
                          child: _buildDiagnosticsColumn(context),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _buildInstrumentCard(context),
                        const SizedBox(height: 14),
                        _buildDiagnosticsColumn(context),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInstrumentCard(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int filledCups = (_currentMl / 250).floor();
    final double progressPct =
        ((_currentMl / kTargetHarianMl) * 100).clamp(0, 100);
    final bool targetReached = _currentMl >= kTargetHarianMl;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                StatusPill(
                  label: 'KONDISI B • STATEFULWIDGET',
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  icon: Icons.sync,
                ),
                StatusPill(
                  label:
                      targetReached ? 'TARGET TERCAPAI' : 'REAKTIF (setState)',
                  backgroundColor: targetReached
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFE0F2FE),
                  foregroundColor: targetReached
                      ? const Color(0xFF166534)
                      : const Color(0xFF0369A1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Objek State bertahan di memori. Pemanggilan setState() menandai '
              'StatefulElement sebagai dirty dan menjadwalkan build() ulang pada frame berikutnya.',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.inkSecondary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                HydrationVesselGauge(
                  displayedMl: _currentMl,
                  targetMl: kTargetHarianMl,
                  accentColor: scheme.primary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'VOLUME AKTIF (STATE & UI)',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_currentMl / $kTargetHarianMl ml',
                        key: const Key('stateful_displayed_ml'),
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                          letterSpacing: -0.5,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Capaian UI: ${progressPct.toStringAsFixed(0)}% ($filledCups/8 gelas @250ml)',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CupSegmentBar(
                        filledCups: filledCups,
                        accentColor: scheme.primary,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Siklus build() UI: '
                        '${ExperimentMetrics.instance.statefulBuildCount}x',
                        key: const Key('stateful_build_count'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.icon(
                  key: const Key('stateful_add_250'),
                  onPressed: () => _tambahAir(250),
                  icon: const Icon(Icons.local_drink_outlined, size: 17),
                  label: const Text('+250 ml (Gelas)'),
                ),
                ElevatedButton.icon(
                  key: const Key('stateful_add_500'),
                  onPressed: () => _tambahAir(500),
                  icon: const Icon(Icons.water_drop_outlined, size: 17),
                  label: const Text('+500 ml (Botol)'),
                ),
                OutlinedButton.icon(
                  key: const Key('stateful_reset'),
                  onPressed: _resetAir,
                  icon: const Icon(Icons.restart_alt, size: 17),
                  label: const Text('Reset (0 ml)'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticsColumn(BuildContext context) {
    final Color primary = Theme.of(context).colorScheme.primary;

    return ValueListenableBuilder<int>(
      valueListenable: _lastFrameMicrosNotifier,
      builder: (BuildContext context, int micros, Widget? child) {
        final ExperimentMetrics m = ExperimentMetrics.instance;
        final String msText = '${(micros / 1000).toStringAsFixed(2)} ms';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TelemetryTile(
                    label: 'Interaksi Klik',
                    value: '${m.statefulTapCount}x',
                    caption: 'Diproses via setState()',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TelemetryTile(
                    label: 'State & Layar UI',
                    value: '$_currentMl ml',
                    caption: 'Tersinkronisasi 100%',
                    accentColor: primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: TelemetryTile(
                    label: 'Total build()',
                    value: '${m.statefulBuildCount}x',
                    caption: '+1 eksekusi tiap setState',
                    accentColor: primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TelemetryTile(
                    label: 'Latensi Frame',
                    value: '$micros µs',
                    caption: micros == 0 ? 'Render awal' : 'Siklus $msText',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: ExperimentMetrics.instance,
              builder: (BuildContext context, Widget? child) {
                return TerminalLogConsole(
                  logs: ExperimentMetrics.instance.logs,
                  height: 170,
                  title: 'debug_console — Kondisi B (Stateful)',
                );
              },
            ),
          ],
        );
      },
    );
  }
}
