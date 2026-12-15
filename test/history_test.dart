import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qr_petrolling/core/di/service_locator.dart';
import 'package:qr_petrolling/core/routes/route_generator.dart';
import 'package:qr_petrolling/presentation/pages/history/history_page.dart';
import 'package:qr_petrolling/presentation/pages/history/widgets/history_tile.dart';
import 'package:qr_petrolling/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _scan(
  String id,
  String name,
  String result,
  DateTime at, {
  String? status,
  String? error,
}) => {
  'scanId': id,
  'requestId': 'r-$id',
  'receivedAt': at.toUtc().toIso8601String(),
  'result': result,
  'errorCode': error,
  'completionStatus': status,
  'visitId': 'v-$id',
  'roundName': 'Afternoon Shift patrol',
  'dutyId': 'd1',
  'checkpoint': {'code': 'A-0-0$id', 'name': name, 'location': 'Building A → Ground Floor'},
};

class _HistoryServer implements HttpClientAdapter {
  final List<Map<String, dynamic>> scans;
  final requests = <RequestOptions>[];

  _HistoryServer(this.scans);

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? _, Future<void>? _) async {
    requests.add(o);
    return ResponseBody.fromString(
      jsonEncode({
        'data': scans,
        'meta': {'page': 1, 'pageSize': 20, 'total': scans.length},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<_HistoryServer> _pump(WidgetTester tester, List<Map<String, dynamic>> scans) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  await setupServiceLocator();
  final server = _HistoryServer(scans);
  sl<Dio>().httpClientAdapter = server;
  await tester.pumpWidget(
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => sl<AuthProvider>(),
      child: const MaterialApp(
        home: HistoryPage(),
        onGenerateRoute: RouteGenerator.onGenerateRoute,
      ),
    ),
  );
  await tester.pump();
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await tester.pump(const Duration(seconds: 1));
  return server;
}

void main() {
  tearDown(() => sl.reset());

  testWidgets('history lists scans by day with name, location, time and result', (tester) async {
    final now = DateTime.now();
    final server = await _pump(tester, [
      _scan('3', 'Development Room', 'accepted', now, status: 'on_time'),
      _scan(
        '1',
        'Digital Room',
        'accepted',
        now.subtract(const Duration(minutes: 10)),
        status: 'late',
      ),
      _scan(
        '2',
        'Near Lift',
        'rejected',
        now.subtract(const Duration(days: 1)),
        error: 'QR_UNKNOWN',
      ),
    ]);

    final req = server.requests.single;
    expect(req.path, 'guard/history');
    expect(req.queryParameters, {'page': 1, 'pageSize': 20});

    expect(find.text('Scan History'), findsOneWidget);
    expect(find.text('2 accepted'), findsOneWidget);
    expect(find.text('1 missed'), findsOneWidget);
    expect(find.byType(HistoryTile), findsNWidgets(3));
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('YESTERDAY'), findsOneWidget);
    expect(find.text('Development Room'), findsOneWidget);
    expect(find.text('Building A → Ground Floor'), findsNWidgets(3));
    Finder inTiles(String t) =>
        find.descendant(of: find.byType(HistoryTile), matching: find.text(t));
    expect(inTiles('On time'), findsOneWidget);
    expect(inTiles('Late'), findsOneWidget);
    expect(inTiles('Missed'), findsOneWidget);
    expect(find.text('History'), findsOneWidget); // bottom tab

    // Filter dropdown: All, On time, Late, Missed (in that order)
    final dropdown = find.byKey(const Key('history-filter'));
    expect(find.text('3 scans'), findsOneWidget);
    Future<void> pick(String label) async {
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    final menuOrder = [
      'All',
      'On time',
      'Late',
      'Missed',
    ].map((t) => tester.getTopLeft(find.text(t).last).dy).toList();
    expect(menuOrder, [...menuOrder]..sort());
    await tester.tap(find.text('Missed').last);
    await tester.pumpAndSettle();
    expect(find.byType(HistoryTile), findsOneWidget);
    expect(inTiles('Missed'), findsOneWidget);
    expect(find.text('1 scan'), findsOneWidget);

    await pick('On time');
    expect(find.byType(HistoryTile), findsOneWidget);
    expect(inTiles('On time'), findsOneWidget);

    await pick('Late');
    expect(find.byType(HistoryTile), findsOneWidget);
    expect(inTiles('Late'), findsOneWidget);

    await pick('All');
    expect(find.byType(HistoryTile), findsNWidgets(3));
  });

  testWidgets('empty history shows "No scan history found"', (tester) async {
    await _pump(tester, []);
    expect(find.text('No scan history found'), findsOneWidget);
    expect(find.byType(HistoryTile), findsNothing);
  });
}
