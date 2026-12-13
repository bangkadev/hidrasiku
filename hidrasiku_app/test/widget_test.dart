import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidrasiku_app/hidrasiku_app.dart';
import 'package:hidrasiku_app/models/experiment_metrics.dart';

void main() {
  setUp(() {
    ExperimentMetrics.instance.markMainExecuted();
  });

  testWidgets(
    'Eksperimen 1 & alur UX terpandu: StatelessWidget -> StatefulWidget -> Tabel',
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

      // Bukti Hipotesis Kondisi A: Memori = 750 ml, Layar UI tetap 0 / 2000 ml
      expect(ExperimentMetrics.instance.statelessMemoryMl, 750);
      expect(ExperimentMetrics.instance.statelessUiDisplayedMl, 0);
      expect(find.text('0 / 2000 ml'), findsOneWidget);

      // Verifikasi banner UX terpandu muncul & tombol pintas "Coba Stateful →" bekerja
      final Finder goToStatefulBtn =
          find.byKey(const Key('go_to_stateful_btn'));
      expect(goToStatefulBtn, findsOneWidget);
      await tester.ensureVisible(goToStatefulBtn);
      await tester.tap(goToStatefulBtn);
      await tester.pumpAndSettle();

      // --- SKENARIO B: StatefulWidget ---
      final Finder statefulAddBtn = find.byKey(const Key('stateful_add_250'));
      for (int i = 0; i < 4; i++) {
        await tester.tap(statefulAddBtn);
        await tester.pump();
      }

      // Bukti Hipotesis Kondisi B: Memori & UI sinkron di 1000 / 2000 ml
      expect(ExperimentMetrics.instance.statefulMemoryMl, 1000);
      expect(ExperimentMetrics.instance.statefulUiDisplayedMl, 1000);
      expect(find.text('1000 / 2000 ml'), findsOneWidget);

      // Verifikasi tombol koreksi -250 ml bekerja
      final Finder subBtn = find.byKey(const Key('stateful_sub_250'));
      await tester.ensureVisible(subBtn);
      await tester.pumpAndSettle();
      await tester.tap(subBtn);
      await tester.pump();
      expect(find.text('750 / 2000 ml'), findsOneWidget);
    },
  );
}
