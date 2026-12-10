import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_petrolling/core/di/service_locator.dart';
import 'package:qr_petrolling/core/routes/route_generator.dart';
import 'package:qr_petrolling/data/models/checkpoint_model.dart';
import 'package:qr_petrolling/presentation/pages/report/report_page.dart';
import 'package:qr_petrolling/presentation/pages/report/widgets/scan_timeline.dart';
import 'package:qr_petrolling/presentation/pages/scanner/scan_success_page.dart';
import 'package:qr_petrolling/presentation/pages/scanner/scanner_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    ScannerPage.useCamera = false;
    SharedPreferences.setMockInitialValues({});
    await setupServiceLocator();
  });
  tearDown(() => sl.reset());

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: home, onGenerateRoute: RouteGenerator.onGenerateRoute),
    );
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

  testWidgets('scanner posts guard/scans with a fresh requestId each time', (tester) async {
    final server = _ScanServer();
    sl<Dio>().httpClientAdapter = server;
    await pumpApp(
      tester,
      ScannerPage(
        checkpoint: CheckpointModel(id: 1, name: 'South Wall', qrCode: 'SW-01'),
        location: '1st Floor · Block A',
        visitId: 'visit-1',
      ),
    );
    expect(find.text('South Wall · 1st Floor, Block A'), findsOneWidget);

    Future<void> enter(String token) async {
      await tester.tap(find.text('Debug: enter QR token'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.enterText(find.byType(TextField), token);
      await tester.tap(find.text('Submit'));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    // Wrong QR: server error is shown, scanner stays open
    await enter('wrong-token');
    expect(find.text('This QR code does not belong to this checkpoint.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));

    // Right QR: success page
    await enter('good-token');
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ScanSuccessPage), findsOneWidget);

    expect(server.bodies.length, 2);
    final uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
    for (final b in server.bodies) {
      expect(b['visitId'], 'visit-1');
      expect(uuid.hasMatch(b['requestId'] as String), isTrue);
    }
    expect(server.bodies.map((b) => b['qrToken']), ['wrong-token', 'good-token']);
    expect(server.bodies[0]['requestId'], isNot(server.bodies[1]['requestId']));
  });
}

class _ScanServer implements HttpClientAdapter {
  final bodies = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? _, Future<void>? _) async {
    final body = o.data as Map<String, dynamic>;
    bodies.add(body);
    final ok = o.method == 'POST' && o.path == 'guard/scans' && body['qrToken'] == 'good-token';
    final json = ok
        ? {
            'data': {
              'scan': {'id': 's1', 'outcome': 'completed_on_time'},
            },
          }
        : {
            'error': {
              'code': 'QR_MISMATCH',
              'message': 'This QR code does not belong to this checkpoint.',
            },
          };
    return ResponseBody.fromString(
      jsonEncode(json),
      ok ? 200 : 422,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
