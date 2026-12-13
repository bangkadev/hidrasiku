import 'package:flutter/material.dart';
import '../hidrasiku_app.dart';
import '../models/experiment_metrics.dart';

/// Wadah objek di memori untuk membuktikan bahwa pada StatelessWidget,
/// nilai data di RAM sebenarnya berubah saat tombol ditekan, namun
/// karena tidak ada mekanisme State/setState(), UI tidak pernah di-rebuild.
class HydrationMemoryBox {
  int waterInMemoryMl = 0;
}

class StatelessHydrationTab extends StatelessWidget {
  const StatelessHydrationTab({
    super.key,
    required this.memoryBox,
    this.displayedWaterMl = 0,
  });

  /// Properti pada StatelessWidget bersifat immutable (final).
  final int displayedWaterMl;
  final HydrationMemoryBox memoryBox;

  @override
  Widget build(BuildContext context) {
    ExperimentMetrics.instance.recordStatelessBuild(displayedWaterMl);
    final double progress =
        (displayedWaterMl / kTargetHarianMl).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildBannerInfo(context),
          const SizedBox(height: 16),
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: <Widget>[
                  const Icon(
                    Icons.water_drop_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tampilan UI StatelessWidget',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$displayedWaterMl / $kTargetHarianMl ml',
                    key: const Key('stateless_displayed_ml'),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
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
                    'Capaian di Layar: ${(progress * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jumlah pemanggilan build() widget ini: '
                    '${ExperimentMetrics.instance.statelessBuildCount}x',
                    key: const Key('stateless_build_count'),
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
              ElevatedButton.icon(
                key: const Key('stateless_add_250'),
                onPressed: () {
                  // Mengubah data di memori TANPA setState() (karena StatelessWidget
                  // memang tidak memiliki objek State maupun metode setState).
                  memoryBox.waterInMemoryMl += 250;
                  ExperimentMetrics.instance.recordStatelessTap(250);
                },
                icon: const Icon(Icons.local_drink_outlined),
                label: const Text('+250 ml (Gelas)'),
              ),
              ElevatedButton.icon(
                key: const Key('stateless_add_500'),
                onPressed: () {
                  memoryBox.waterInMemoryMl += 500;
                  ExperimentMetrics.instance.recordStatelessTap(500);
                },
                icon: const Icon(Icons.sports_bar_outlined),
                label: const Text('+500 ml (Botol)'),
              ),
              OutlinedButton.icon(
                key: const Key('stateless_reset'),
                onPressed: () {
                  memoryBox.waterInMemoryMl = 0;
                  ExperimentMetrics.instance.resetStatelessMemory();
                },
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset Memori'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Panel pengamat memori terpisah menggunakan ListenableBuilder agar
          // penguji dapat membuktikan di layar & konsol bahwa variabel di RAM
          // berubah, sedangkan Card StatelessWidget di atas TIDAK ter-rebuild.
          AnimatedBuilder(
            animation: ExperimentMetrics.instance,
            builder: (BuildContext context, Widget? child) {
              final ExperimentMetrics m = ExperimentMetrics.instance;
              return Card(
                color: Colors.amber.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Row(
                        children: <Widget>[
                          Icon(Icons.science_outlined, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Monitor Memori & Konsol (Bukti Eksperimen)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      Text('• Jumlah klik tombol: ${m.statelessTapCount}x'),
                      Text(
                        '• Nilai variabel di Memori (RAM): ${m.statelessMemoryMl} ml',
                        key: const Key('stateless_memory_ml'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '• Nilai yang tampil di Card UI atas: ${m.statelessUiDisplayedMl} ml (TETAP)',
                      ),
                      Text(
                        '• Pemanggilan StatelessWidget.build(): ${m.statelessBuildCount}x (TIDAK BERTAMBAH saat diklik)',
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

  Widget _buildBannerInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        'KONDISI A (StatelessWidget): Widget bersifat immutable (tidak memiliki '
        'mutable State). Tekan tombol +250 ml sebanyak 5 kali dan amati '
        'perbedaan antara tampilan Card UI utama vs nilai di Monitor Memori/Debug Console.',
        style: TextStyle(fontSize: 12.5),
      ),
    );
  }
}
