import 'package:flutter/foundation.dart';

/// Menyimpan metrik eksperimen secara terpusat agar dapat ditampilkan
/// pada tabel perbandingan langsung di dalam aplikasi maupun Debug Console.
class ExperimentMetrics extends ChangeNotifier {
  ExperimentMetrics._();

  static final ExperimentMetrics instance = ExperimentMetrics._();

  DateTime mainStartTime = DateTime.now();

  // Metrik Kondisi A: StatelessWidget
  int statelessTapCount = 0;
  int statelessMemoryMl = 0;
  int statelessUiDisplayedMl = 0;
  int statelessBuildCount = 0;

  // Metrik Kondisi B: StatefulWidget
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
    addLog(
        'MAIN', 'Fungsi main() dijalankan pada ${_formatTime(mainStartTime)}');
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
          'Layar UI tetap: $statelessUiDisplayedMl ml | Total build(): $statelessBuildCount',
    );
    notifyListeners();
  }

  void resetStatelessMemory() {
    statelessTapCount = 0;
    statelessMemoryMl = 0;
    addLog(
      'KONDISI-A (Stateless)',
      'Memori di-reset ke 0 ml (tanpa rebuild UI StatelessWidget).',
    );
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
    final String deltaText = addedMl >= 0 ? '+$addedMl ml' : '$addedMl ml';
    addLog(
      'KONDISI-B (Stateful)',
      'Klik #$statefulTapCount ($deltaText) -> Memori: $statefulMemoryMl ml | '
          'Layar UI: $statefulUiDisplayedMl ml | Total build(): $statefulBuildCount | '
          'Durasi rebuild: $rebuildMicros µs',
    );
    notifyListeners();
  }

  void recordStatefulReset(int rebuildMicros) {
    statefulTapCount = 0;
    statefulMemoryMl = 0;
    statefulUiDisplayedMl = 0;
    lastRebuildMicros = rebuildMicros;
    addLog(
      'KONDISI-B (Stateful)',
      'State di-reset ke 0 ml melalui setState() | Total build(): $statefulBuildCount',
    );
    notifyListeners();
  }

  void addLog(String tag, String message) {
    final String timestamp = _formatTime(DateTime.now());
    final String entry = '[$timestamp] [$tag] $message';
    logs.insert(0, entry);
    if (logs.length > 40) {
      logs.removeLast();
    }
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
