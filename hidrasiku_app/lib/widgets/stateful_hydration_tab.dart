import 'package:flutter/material.dart';
import '../hidrasiku_app.dart';
import '../models/experiment_metrics.dart';
import '../ui/theme/app_theme.dart';
import 'hydration_vessel_gauge.dart';
import 'telemetry_widgets.dart';

const double _kWideScreenBreakpoint = 760.0;

class StatefulHydrationTab extends StatefulWidget {
  const StatefulHydrationTab({
    super.key,
    required this.onNavigate,
  });

  final ValueChanged<int> onNavigate;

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

  void _kurangiAir(int ml) {
    if (_currentMl <= 0) return;
    final Stopwatch stopwatch = Stopwatch()..start();
    final int nextVal = (_currentMl - ml).clamp(0, 100000);

    setState(() {
      _currentMl = nextVal;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      stopwatch.stop();
      final int elapsed = stopwatch.elapsedMicroseconds;
      _lastFrameMicrosNotifier.value = elapsed;
      ExperimentMetrics.instance.recordStatefulTap(
        addedMl: -ml,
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
            const ExperimentGuideCard(
              step: '2',
              title: 'Ulangi di Kondisi B',
              description:
                  'Tekan +250 ml lima kali. Kali ini angka besar di layar '
                  'ikut berubah bersama catatan RAM (memori).',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                StatusPill(
                  label: 'B • StatefulWidget',
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  icon: Icons.sync,
                ),
                StatusPill(
                  label: targetReached ? 'TARGET TERCAPAI' : 'UI IKUT BERUBAH',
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
              'Di halaman ini, angka di memori dan angka yang terlihat '
              'diperbarui bersama setiap kali tombol ditekan.',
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
                        'JUMLAH DI MEMORI & LAYAR',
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
                        'Target minum: ${progressPct.toStringAsFixed(0)}% ($filledCups/8 gelas @250ml)',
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
                  key: const Key('stateful_sub_250'),
                  onPressed: _currentMl >= 250 ? () => _kurangiAir(250) : null,
                  icon: const Icon(Icons.remove, size: 17),
                  label: const Text('-250 ml'),
                ),
                OutlinedButton.icon(
                  key: const Key('stateful_reset'),
                  onPressed: _currentMl > 0 ? _resetAir : null,
                  icon: const Icon(Icons.restart_alt, size: 17),
                  label: const Text('Reset'),
                ),
              ],
            ),
            if (_currentMl >= 1000)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withAlpha(110),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: scheme.primary.withAlpha(60)),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Bagus, kamu sudah mencoba kedua cara. Sekarang lihat '
                        'perbedaannya di halaman Hasil.',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.inkPrimary,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      key: const Key('go_to_summary_btn'),
                      onPressed: () {
                        widget.onNavigate(2);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        'Lihat hasil →',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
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
