import 'package:flutter/material.dart';
import '../hidrasiku_app.dart';
import '../models/experiment_metrics.dart';
import '../ui/theme/app_theme.dart';
import 'hydration_vessel_gauge.dart';
import 'telemetry_widgets.dart';

/// Breakpoint adaptif sesuai panduan flutter-build-responsive-layout.
const double _kWideScreenBreakpoint = 760.0;

/// Objek memori RAM untuk membuktikan bahwa pada StatelessWidget,
/// mutasi data tetap terjadi di memori namun UI tidak pernah di-rebuild.
class HydrationMemoryBox {
  int waterInMemoryMl = 0;
}

class StatelessHydrationTab extends StatelessWidget {
  const StatelessHydrationTab({
    super.key,
    required this.memoryBox,
    required this.onNavigate,
    this.displayedWaterMl = 0,
  });

  final int displayedWaterMl;
  final HydrationMemoryBox memoryBox;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    ExperimentMetrics.instance.recordStatelessBuild(displayedWaterMl);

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
                          child: _buildDiagnosticsColumn(),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _buildInstrumentCard(context),
                        const SizedBox(height: 14),
                        _buildDiagnosticsColumn(),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInstrumentCard(BuildContext context) {
    final int filledCups = (displayedWaterMl / 250).floor();
    final double progressPct =
        ((displayedWaterMl / kTargetHarianMl) * 100).clamp(0, 100);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const ExperimentGuideCard(
              step: '1',
              title: 'Mulai di sini: coba Kondisi A',
              description:
                  'Tekan +250 ml lima kali. Catatan RAM (memori) bertambah, '
                  'tetapi angka besar di layar sengaja tetap 0 ml.',
            ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                StatusPill(
                  label: 'A • StatelessWidget',
                  backgroundColor: Color(0xFFF1F5F9),
                  foregroundColor: AppTheme.inkSecondary,
                  icon: Icons.lock_outline,
                ),
                StatusPill(
                  label: 'ANGKA LAYAR TETAP',
                  backgroundColor: Color(0xFFFEF3C7),
                  foregroundColor: Color(0xFFB45309),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Bandingkan dua nilai ini: “Data di Memori RAM” adalah catatan '
              'angka, sedangkan “Tampilan Layar UI” adalah angka yang terlihat.',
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
                AnimatedBuilder(
                  animation: ExperimentMetrics.instance,
                  builder: (BuildContext context, Widget? child) {
                    return HydrationVesselGauge(
                      displayedMl: displayedWaterMl,
                      targetMl: kTargetHarianMl,
                      accentColor: const Color(0xFF64748B),
                      ghostMemoryMl:
                          ExperimentMetrics.instance.statelessMemoryMl,
                      animate: false,
                    );
                  },
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'ANGKA DI LAYAR',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: AppTheme.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$displayedWaterMl / $kTargetHarianMl ml',
                        key: const Key('stateless_displayed_ml'),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.inkPrimary,
                          letterSpacing: -0.5,
                          fontFeatures: <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Target minum: ${progressPct.toStringAsFixed(0)}% ($filledCups/8 gelas)',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CupSegmentBar(
                        filledCups: filledCups,
                        accentColor: const Color(0xFF64748B),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Siklus build() UI: '
                        '${ExperimentMetrics.instance.statelessBuildCount}x',
                        key: const Key('stateless_build_count'),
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
                ElevatedButton.icon(
                  key: const Key('stateless_add_250'),
                  onPressed: () {
                    memoryBox.waterInMemoryMl += 250;
                    ExperimentMetrics.instance.recordStatelessTap(250);
                  },
                  icon: const Icon(Icons.local_drink_outlined, size: 17),
                  label: const Text('+250 ml (Gelas)'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    memoryBox.waterInMemoryMl += 500;
                    ExperimentMetrics.instance.recordStatelessTap(500);
                  },
                  icon: const Icon(Icons.water_drop_outlined, size: 17),
                  label: const Text('+500 ml (Botol)'),
                ),
                OutlinedButton.icon(
                  key: const Key('stateless_sim_5x'),
                  onPressed: () {
                    for (int i = 0; i < 5; i++) {
                      memoryBox.waterInMemoryMl += 250;
                      ExperimentMetrics.instance.recordStatelessTap(250);
                    }
                  },
                  icon: const Icon(Icons.bolt_rounded, size: 17),
                  label: const Text('Tambah 5 gelas'),
                ),
                OutlinedButton.icon(
                  key: const Key('stateless_reset'),
                  onPressed: () {
                    memoryBox.waterInMemoryMl = 0;
                    ExperimentMetrics.instance.resetStatelessMemory();
                  },
                  icon: const Icon(Icons.restart_alt, size: 17),
                  label: const Text('Reset'),
                ),
              ],
            ),
            AnimatedBuilder(
              animation: ExperimentMetrics.instance,
              builder: (BuildContext context, Widget? child) {
                final ExperimentMetrics m = ExperimentMetrics.instance;
                if (m.statelessTapCount == 0) {
                  return const SizedBox.shrink();
                }
                return Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: Color(0xFFB45309),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Catatan RAM: ${m.statelessMemoryMl} ml. Angka besar tetap 0 ml. Lihat Kondisi B untuk membandingkan.',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF92400E),
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        key: const Key('go_to_stateful_btn'),
                        onPressed: () {
                          onNavigate(1);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFB45309),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                        ),
                        child: const Text(
                          'Lihat Kondisi B →',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticsColumn() {
    return AnimatedBuilder(
      animation: ExperimentMetrics.instance,
      builder: (BuildContext context, Widget? child) {
        final ExperimentMetrics m = ExperimentMetrics.instance;
        final bool outOfSync = m.statelessMemoryMl != m.statelessUiDisplayedMl;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TelemetryTile(
                    label: 'Interaksi Klik',
                    value: '${m.statelessTapCount}x',
                    caption: 'Event onPressed diterima',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TelemetryTile(
                    label: 'Data di Memori RAM',
                    value: '${m.statelessMemoryMl} ml',
                    valueKey: const Key('stateless_memory_ml'),
                    caption: outOfSync
                        ? 'Garis oranye pada gelas'
                        : 'Sama dengan nilai awal',
                    highlightWarning: outOfSync,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: TelemetryTile(
                    label: 'Tampilan Layar UI',
                    value: '${m.statelessUiDisplayedMl} ml',
                    caption: 'Tidak berubah (statis)',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TelemetryTile(
                    label: 'Total build()',
                    value: '${m.statelessBuildCount}x',
                    caption: 'Tidak dipicu saat klik',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TerminalLogConsole(
              logs: m.logs,
              height: 170,
              title: 'debug_console — Kondisi A (Stateless)',
            ),
          ],
        );
      },
    );
  }
}
