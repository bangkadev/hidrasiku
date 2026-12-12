import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidrasiku_app/hidrasiku_app.dart';
import 'package:hidrasiku_app/models/experiment_metrics.dart';

void main() {
  setUp(() {
    ExperimentMetrics.instance.markMainExecuted();
  });

  testWidgets(
    'Eksperimen 1: Perbandingan perilaku UI StatelessWidget vs StatefulWidget',
    (WidgetTester tester) async {
      await tester.pumpWidget(const HidrasiKuApp());

      // --- SKENARIO A: StatelessWidget ---
      expect(find.byKey(const Key('stateless_displayed_ml')), findsOneWidget);
      expect(find.text('0 / 2000 ml'), findsOneWidget);

      // Tekan tombol +250 ml sebanyak 3 kali pada Tab StatelessWidget
      final Finder statelessAddBtn = find.byKey(const Key('stateless_add_250'));
      await tester.tap(statelessAddBtn);
      await tester.pump();
      await tester.tap(statelessAddBtn);
      await tester.pump();
      await tester.tap(statelessAddBtn);
      await tester.pump();

      // Bukti Hipotesis Kondisi A:
      // Memori bertambah menjadi 750 ml, tetapi tampilan UI tetap 0 / 2000 ml
      expect(ExperimentMetrics.instance.statelessMemoryMl, 750);
      expect(ExperimentMetrics.instance.statelessUiDisplayedMl, 0);
      expect(find.text('0 / 2000 ml'), findsOneWidget);

      // --- SKENARIO B: Pindah ke Tab StatefulWidget ---
      await tester.tap(find.text('Kondisi B: Stateful'));
      await tester.pumpAndSettle();

      final Finder statefulAddBtn = find.byKey(const Key('stateful_add_250'));
      await tester.tap(statefulAddBtn);
      await tester.pump();
      await tester.tap(statefulAddBtn);
      await tester.pump();
      await tester.tap(statefulAddBtn);
      await tester.pump();

      // Bukti Hipotesis Kondisi B:
      // Memori dan UI sama-sama berubah menjadi 750 / 2000 ml karena setState()
      expect(ExperimentMetrics.instance.statefulMemoryMl, 750);
      expect(ExperimentMetrics.instance.statefulUiDisplayedMl, 750);
      expect(find.text('750 / 2000 ml'), findsOneWidget);
    },
  );
}
