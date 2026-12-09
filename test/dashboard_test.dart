import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_petrolling/core/di/service_locator.dart';
import 'package:qr_petrolling/core/routes/route_generator.dart';
import 'package:qr_petrolling/presentation/pages/dashboard/dashboard_page.dart';
import 'package:qr_petrolling/presentation/pages/scanner/scanner_page.dart';
import 'package:qr_petrolling/presentation/widgets/checkpoint_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('dashboard shows task, progress and checkpoint cards', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await setupServiceLocator();

    await tester.pumpWidget(const MaterialApp(
      home: DashboardPage(),
      onGenerateRoute: RouteGenerator.onGenerateRoute,
    ));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('1st Floor · Block A'), findsOneWidget);
    expect(find.text('One Time Visitor'), findsOneWidget);
    expect(find.text('2 / 4'), findsOneWidget);
    expect(find.byType(CheckpointCard), findsNWidgets(4));
    expect(find.text('Scanned · 8:04 PM'), findsOneWidget);
    expect(find.text('Pending · tap to scan'), findsNWidgets(2));

    // Pending card opens the scanner for that checkpoint
    await tester.tap(find.text('South Wall'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ScannerPage), findsOneWidget);
    expect(find.text('South Wall · 1st Floor, Block A'), findsOneWidget); // scanner pill

    await sl.reset();
  });
}
