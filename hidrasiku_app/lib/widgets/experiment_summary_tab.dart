import 'package:flutter/material.dart';
import '../hidrasiku_app.dart';
import '../models/experiment_metrics.dart';

class ExperimentSummaryTab extends StatelessWidget {
  const ExperimentSummaryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ExperimentMetrics.instance,
      builder: (BuildContext context, Widget? child) {
        final ExperimentMetrics m = ExperimentMetrics.instance;
        final ColorScheme scheme = Theme.of(context).colorScheme;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '1. Tabel Perbandingan Eksperimen 1 (Stateless vs Stateful)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Table(
                    border: TableBorder.symmetric(
                      inside: BorderSide(color: Colors.grey.shade300),
                    ),
                    columnWidths: const <int, TableColumnWidth>{
                      0: FlexColumnWidth(1.5),
                      1: FlexColumnWidth(1.2),
                      2: FlexColumnWidth(1.2),
                    },
                    children: <TableRow>[
                      TableRow(
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                        ),
                        children: const <Widget>[
                          _TableCell('Parameter Uji', isHeader: true),
                          _TableCell('Kondisi A\n(Stateless)', isHeader: true),
                          _TableCell('Kondisi B\n(Stateful)', isHeader: true),
                        ],
                      ),
                      TableRow(
                        children: <Widget>[
                          const _TableCell('Jumlah Klik Tombol'),
                          _TableCell('${m.statelessTapCount}x'),
                          _TableCell('${m.statefulTapCount}x'),
                        ],
                      ),
                      TableRow(
                        children: <Widget>[
                          const _TableCell('Nilai Data di Memori'),
                          _TableCell('${m.statelessMemoryMl} ml'),
                          _TableCell('${m.statefulMemoryMl} ml'),
                        ],
                      ),
                      TableRow(
                        children: <Widget>[
                          const _TableCell('Nilai Tampil di UI'),
                          _TableCell('${m.statelessUiDisplayedMl} ml'),
                          _TableCell('${m.statefulUiDisplayedMl} ml'),
                        ],
                      ),
                      TableRow(
                        children: <Widget>[
                          const _TableCell('Total Panggilan build()'),
                          _TableCell('${m.statelessBuildCount}x'),
                          _TableCell('${m.statefulBuildCount}x'),
                        ],
                      ),
                      TableRow(
                        children: <Widget>[
                          const _TableCell('Sinkronisasi UI'),
                          const _TableCell('Tidak Berubah'),
                          _TableCell(
                            'Sinkron (${m.lastRebuildMicros} µs)',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '2. Panel Pengujian Eksperimen 2 (Hot Reload vs Hot Restart)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text('• Judul Aktif: $kJudulAplikasi'),
                      Text(
                        '• Waktu Eksekusi main(): ${m.formattedMainStartTime}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '• State Aktif Tab Stateful: ${m.statefulUiDisplayedMl} ml',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                      ),
                      const Divider(),
                      const Text(
                        'Cara Uji:\n'
                        '1. Isi air di Tab Kondisi B (Stateful) hingga 1000 ml.\n'
                        '2. Ubah kWarnaTemaUtama di lib/hidrasiku_app.dart.\n'
                        '3. Tekan Hot Reload (r): warna berubah, Waktu main() & State 1000 ml TETAP.\n'
                        '4. Tekan Hot Restart (R): Waktu main() diperbarui & State kembali ke 0 ml.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '3. Riwayat Log Eksperimen (Tercatat juga di Debug Console)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 200,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: m.logs.isEmpty
                    ? const Text(
                        'Belum ada log interaksi.',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      )
                    : ListView.builder(
                        itemCount: m.logs.length,
                        itemBuilder: (BuildContext context, int index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              m.logs[index],
                              style: const TextStyle(
                                color: Colors.greenAccent,
                                fontFamily: 'monospace',
                                fontSize: 11,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TableCell extends StatelessWidget {
  const _TableCell(this.text, {this.isHeader = false});

  final String text;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
