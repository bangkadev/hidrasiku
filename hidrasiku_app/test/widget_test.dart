import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidrasiku_app/hidrasiku_app.dart';
import 'package:hidrasiku_app/services/hydration_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Mencatat jumlah minum dari tombol gelas dan botol',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HidrasiKuApp());
    await tester.pumpAndSettle();

    expect(find.text('Catat minum hari ini'), findsOneWidget);
    expect(find.text('0 ml'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add_250')));
    await tester.pumpAndSettle();
    expect(find.text('250 ml'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add_500')));
    await tester.pumpAndSettle();
    expect(find.text('750 ml'), findsOneWidget);
  });

  testWidgets('Progres hari ini tetap tersimpan setelah aplikasi dibuka ulang',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HidrasiKuApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_500')));
    await tester.pumpAndSettle();
    expect(find.text('500 ml'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const HidrasiKuApp());
    await tester.pumpAndSettle();

    expect(find.text('500 ml'), findsOneWidget);
  });

  testWidgets('Reset meminta konfirmasi lalu menghapus catatan hari ini',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HidrasiKuApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add_250')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('reset_today')));
    await tester.tap(find.byKey(const Key('reset_today')));
    await tester.pumpAndSettle();
    expect(find.text('Hapus catatan hari ini?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirm_reset')));
    await tester.pumpAndSettle();
    expect(find.text('0 ml'), findsOneWidget);
  });

  test('Catatan otomatis kembali nol pada hari yang berbeda', () async {
    final HydrationStorage storage = HydrationStorage();
    final DateTime firstDay = DateTime(2026, 12, 13);
    final DateTime nextDay = DateTime(2026, 12, 14);

    expect(await storage.saveToday(750, firstDay), isTrue);
    expect(await storage.loadToday(nextDay), 0);
  });
}
