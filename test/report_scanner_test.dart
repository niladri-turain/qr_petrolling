import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_petrolling/core/di/service_locator.dart';
import 'package:qr_petrolling/core/routes/route_generator.dart';
import 'package:qr_petrolling/presentation/pages/report/report_page.dart';
import 'package:qr_petrolling/presentation/pages/report/widgets/scan_timeline.dart';
import 'package:qr_petrolling/presentation/pages/scanner/scan_success_page.dart';
import 'package:qr_petrolling/presentation/pages/scanner/scanner_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await setupServiceLocator();
  });
  tearDown(() => sl.reset());

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: home,
      onGenerateRoute: RouteGenerator.onGenerateRoute,
    ));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('report shows stats, timeline and switches range', (tester) async {
    await pumpApp(tester, const ReportPage());

    expect(find.text('Patrol Report'), findsOneWidget);
    expect(find.text('1st Floor · Block A'), findsOneWidget);
    expect(find.byType(ScanTimelineTile), findsNWidgets(4));
    expect(find.text('On time'), findsNWidgets(2));
    expect(find.text('Pending'), findsNWidgets(3)); // stat label + 2 badges
    expect(find.text('Not scanned yet'), findsNWidgets(2));

    await tester.tap(find.text('Yesterday'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2nd Floor · Block B'), findsOneWidget);
    expect(find.text('Late'), findsOneWidget);
  });

  testWidgets('scanner shows checkpoint and simulated scan opens success', (tester) async {
    await pumpApp(tester, const ReportPage());

    // Centre scan button -> first pending checkpoint
    await tester.tap(find.byIcon(Icons.qr_code_scanner_rounded));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ScannerPage), findsOneWidget);
    expect(find.text('South Wall · 1st Floor, Block A'), findsOneWidget);

    await tester.tap(find.text('Demo: tap to simulate a scan'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ScanSuccessPage), findsOneWidget);
  });
}
