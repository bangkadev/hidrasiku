import 'package:flutter/material.dart';
import 'hidrasiku_app.dart';
import 'models/experiment_metrics.dart';

void main() {
  // Mencatat waktu awal main() dieksekusi.
  // Pada Hot Reload: main() TIDAK dipanggil ulang (waktu ini tetap).
  // Pada Hot Restart: main() dipanggil ulang (waktu ini ter-reset baru).
  ExperimentMetrics.instance.markMainExecuted();
  runApp(const HidrasiKuApp());
}
