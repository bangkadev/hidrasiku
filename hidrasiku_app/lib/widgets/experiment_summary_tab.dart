import 'package:flutter/material.dart';
import '../hidrasiku_app.dart';
import '../models/experiment_metrics.dart';
import '../ui/theme/app_theme.dart';
import 'telemetry_widgets.dart';

const double _kWideScreenBreakpoint = 760.0;

class ExperimentSummaryTab extends StatelessWidget {
  const ExperimentSummaryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ExperimentMetrics.instance,
      builder: (BuildContext context, Widget? child) {
        final ExperimentMetrics m = ExperimentMetrics.instance;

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
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  flex: 6,
                                  child: _buildComparisonTableCard(context, m),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 5,
                                  child:
                                      _buildHotReloadInspectorCard(context, m),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TerminalLogConsole(
                              logs: m.logs,
                              height: 210,
                              title: 'debug_console — Riwayat Seluruh Skenario',
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _buildComparisonTableCard(context, m),
                            const SizedBox(height: 14),
                            _buildHotReloadInspectorCard(context, m),
                            const SizedBox(height: 14),
                            TerminalLogConsole(
                              logs: m.logs,
                              height: 190,
                              title: 'debug_console — Riwayat Seluruh Skenario',
                            ),
                          ],
                        ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildComparisonTableCard(BuildContext context, ExperimentMetrics m) {
    final Color primary = Theme.of(context).colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Perbandingan Hasil',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                ),
                StatusPill(
                  label: 'DATA LANGSUNG',
                  backgroundColor: Color(0xFFF1F5F9),
                  foregroundColor: AppTheme.inkSecondary,
                ),
              ],
            ),
            const SizedBox(height: 10),
            const ExperimentGuideCard(
              step: '3',
              title: 'Apa yang perlu dilihat?',
              description:
                  'Di Kondisi A, angka RAM berubah tetapi angka besar tetap. '
                  'Di Kondisi B, keduanya berubah bersama.',
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.hairlineBorder),
                borderRadius: BorderRadius.circular(10),
              ),
              clipBehavior: Clip.antiAlias,
              child: Table(
                border: const TableBorder(
                  horizontalInside: BorderSide(color: AppTheme.hairlineBorder),
                  verticalInside: BorderSide(color: AppTheme.hairlineBorder),
                ),
                columnWidths: const <int, TableColumnWidth>{
                  0: FlexColumnWidth(1.5),
                  1: FlexColumnWidth(1.15),
                  2: FlexColumnWidth(1.15),
                },
                children: <TableRow>[
                  const TableRow(
                    decoration: BoxDecoration(color: Color(0xFFF8FAFC)),
                    children: <Widget>[
                      _MatrixCell('PARAMETER UJI', isHeader: true),
                      _MatrixCell('KONDISI A\nStateless', isHeader: true),
                      _MatrixCell('KONDISI B\nStateful', isHeader: true),
                    ],
                  ),
                  TableRow(
                    children: <Widget>[
                      const _MatrixCell('Interaksi Klik'),
                      _MatrixCell('${m.statelessTapCount}x'),
                      _MatrixCell('${m.statefulTapCount}x'),
                    ],
                  ),
                  TableRow(
                    children: <Widget>[
                      const _MatrixCell('Data di Memori'),
                      _MatrixCell('${m.statelessMemoryMl} ml'),
                      _MatrixCell('${m.statefulMemoryMl} ml'),
                    ],
                  ),
                  TableRow(
                    children: <Widget>[
                      const _MatrixCell('Tampil di Layar UI'),
                      _MatrixCell(
                        '${m.statelessUiDisplayedMl} ml',
                        textColor: const Color(0xFFB45309),
                        isBold: true,
                      ),
                      _MatrixCell(
                        '${m.statefulUiDisplayedMl} ml',
                        textColor: primary,
                        isBold: true,
                      ),
                    ],
                  ),
                  TableRow(
                    children: <Widget>[
                      const _MatrixCell('Panggilan build()'),
                      _MatrixCell('${m.statelessBuildCount}x'),
                      _MatrixCell(
                        '${m.statefulBuildCount}x',
                        textColor: primary,
                        isBold: true,
                      ),
                    ],
                  ),
                  TableRow(
                    children: <Widget>[
                      const _MatrixCell('Status Sinkronisasi'),
                      const _MatrixCell('Statis / Beku'),
                      _MatrixCell('Sinkron (${m.lastRebuildMicros} µs)'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotReloadInspectorCard(
    BuildContext context,
    ExperimentMetrics m,
  ) {
    final Color primary = Theme.of(context).colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'Tambahan — Hot Reload & Restart',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.inkPrimary,
                    ),
                  ),
                ),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TelemetryTile(
                    label: 'Waktu mulai aplikasi',
                    value: m.formattedMainStartTime,
                    caption: 'Waktu aplikasi mulai',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TelemetryTile(
                    label: 'Air di halaman B',
                    value: '${m.statefulUiDisplayedMl} ml',
                    caption: 'Bertahan saat Hot Reload',
                    accentColor: primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.canvasBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.hairlineBorder),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'OPSIONAL: COBA DARI EDITOR KODE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppTheme.inkMuted,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '1. Di halaman B, tekan +250 ml empat kali.\n'
                    '2. Di lib/hidrasiku_app.dart, ubah warna ke indigo lalu '
                    'Hot Reload (r): warna berubah, data tetap.\n'
                    '3. Ubah warna ke deepOrange lalu Hot Restart (R): aplikasi '
                    'mulai ulang dan data kembali ke 0 ml.',
                    style: TextStyle(
                      fontSize: 11.8,
                      color: AppTheme.inkSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Nama aplikasi: $kJudulAplikasi',
              style: TextStyle(fontSize: 11, color: AppTheme.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatrixCell extends StatelessWidget {
  const _MatrixCell(
    this.text, {
    this.isHeader = false,
    this.isBold = false,
    this.textColor,
  });

  final String text;
  final bool isHeader;
  final bool isBold;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 9),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isHeader ? 10.5 : 12,
          letterSpacing: isHeader ? 0.4 : 0,
          fontWeight: (isHeader || isBold) ? FontWeight.w700 : FontWeight.w500,
          color:
              textColor ?? (isHeader ? AppTheme.inkMuted : AppTheme.inkPrimary),
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
