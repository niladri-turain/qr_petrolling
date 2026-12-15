import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qr_petrolling/core/di/service_locator.dart';
import 'package:qr_petrolling/core/routes/route_generator.dart';
import 'package:qr_petrolling/data/models/duty_model.dart';
import 'package:qr_petrolling/data/models/today_model.dart';
import 'package:qr_petrolling/presentation/pages/dashboard/dashboard_page.dart';
import 'package:qr_petrolling/core/utils/date_formatter.dart';
import 'package:qr_petrolling/presentation/pages/dashboard/widgets/current_visit_card.dart';
import 'package:qr_petrolling/presentation/pages/scanner/scanner_page.dart';
import 'package:qr_petrolling/presentation/widgets/countdown_text.dart';
import 'package:qr_petrolling/providers/auth_provider.dart';
import 'package:qr_petrolling/providers/dashboard_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _iso(DateTime t) => t.toUtc().toIso8601String();

/// guard/today shaped like the real server, built around [now].
Map<String, dynamic> todayJson(DateTime now, {bool withNow = true, int? endInSeconds}) {
  Map<String, dynamic> cp(String code, String name) => {
    'id': 'c-$code',
    'code': code,
    'name': name,
    'location': 'Building B → Floor 1',
  };
  final start = endInSeconds == null
      ? now.subtract(const Duration(minutes: 5))
      : now.add(Duration(seconds: endInSeconds)).subtract(const Duration(minutes: 15));
  return {
    'data': {
      'duty': {
        'id': 'd1',
        'dutyDate': '2026-12-10',
        'shiftName': 'Afternoon Shift',
        'startsAt': _iso(now.subtract(const Duration(hours: 2))),
        'endsAt': _iso(now.add(const Duration(hours: 4))),
        'dutyStatus': 'on_duty',
      },
      'job': {
        'id': 'j1',
        'mode': 'random',
        'surpriseMode': true,
        'gapMinutes': 15,
        'graceMinutes': 2,
        'scansToday': 24,
      },
      'progress': {
        'total': 24,
        'scanned': 1,
        'onTime': 1,
        'late': 0,
        'missed': 8,
        'remaining': 15,
        'excused': 0,
      },
      'now': withNow
          ? {
              'visitId': 'v-now',
              'checkpoint': cp('BB-1-01', 'Demo ckp 2'),
              'windowStart': _iso(start),
              'windowEnd': _iso(start.add(const Duration(minutes: 15))),
              'acceptUntil': _iso(start.add(const Duration(minutes: 17))),
              'late': false,
              'secondsLeft': 600,
              'alsoOpen': 0,
            }
          : null,
      'next': {
        'visitId': 'v-next',
        'opensAt': _iso(start.add(const Duration(minutes: 15))),
        'hidden': true,
        'checkpoint': null,
      },
      'reminder': {
        'at': _iso(start.add(const Duration(minutes: 15))),
        'title': 'Next checkpoint',
        'body': 'Your next checkpoint opens soon.',
      },
      'recent': [
        {
          'visitId': 'v-r1',
          'checkpoint': cp('A-0-03', 'Development Room'),
          'windowStart': _iso(start.subtract(const Duration(minutes: 15))),
          'outcome': 'missed',
          'completedAt': null,
        },
        {
          'visitId': 'v-r2',
          'checkpoint': cp('A-1-02', 'Server Room'),
          'windowStart': _iso(start.subtract(const Duration(minutes: 30))),
          'outcome': 'completed_on_time',
          'completedAt': _iso(start.subtract(const Duration(minutes: 25))),
        },
      ],
    },
    'meta': {'serverTime': _iso(now), 'timezone': 'Asia/Kolkata'},
  };
}

class _TodayServer implements HttpClientAdapter {
  final Map<String, dynamic> body;
  final paths = <String>[];

  _TodayServer(this.body);

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? _, Future<void>? _) async {
    paths.add(o.path);
    final scan = o.path == 'guard/scans';
    return ResponseBody.fromString(
      jsonEncode(
        scan
            ? {
                'data': {
                  'scan': {'id': 's1', 'outcome': 'completed_on_time'},
                },
              }
            : body,
      ),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<_TodayServer> _pumpDashboard(WidgetTester tester, Map<String, dynamic> body) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  ScannerPage.useCamera = false;
  SharedPreferences.setMockInitialValues({});
  await setupServiceLocator();
  final server = _TodayServer(body);
  sl<Dio>().httpClientAdapter = server;

  await tester.pumpWidget(
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => sl<AuthProvider>(),
      child: const MaterialApp(
        home: DashboardPage(),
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
  test('guard/today parses now, next, progress and recent', () {
    final now = DateTime.now();
    final t = TodayModel.fromJson(todayJson(now));
    expect(t.duty?.shiftName, 'Afternoon Shift');
    expect(t.progress.totalVisits, 24);
    expect(t.progress.missed, 8);
    expect(t.progress.open, 15);
    expect(t.job?.surpriseMode, isTrue);
    expect(t.now?.checkpointCode, 'BB-1-01');
    expect(t.now?.stateAt(now), VisitState.open);
    expect(t.next?.hidden, isTrue);
    expect(t.next?.stateAt(now), VisitState.locked);
    expect(t.recent.map((v) => v.stateAt(now)), [VisitState.missed, VisitState.completed]);
  });

  test('scan reminders: every 30 s in the last 2 minutes, until scanned', () async {
    SharedPreferences.setMockInitialValues({});
    await setupServiceLocator();
    final p = DashboardProvider(sl(), sl());
    final fired = <int>[];
    final grace = <bool>[];
    p.onScanAlert = (v, left, g) {
      fired.add(left.inSeconds);
      grace.add(g);
    };

    void openVisit(int secondsToEnd) {
      final t = DateTime.now();
      p.now = t;
      p.today = TodayModel(
        now: VisitModel(
          id: 'v1',
          checkpointName: 'Near Lift',
          windowStart: t.subtract(const Duration(minutes: 10)),
          windowEnd: t.add(Duration(seconds: secondsToEnd)),
          acceptUntil: t.add(Duration(seconds: secondsToEnd + 120)),
          outcome: 'due',
        ),
      );
    }

    openVisit(150); // more than 2 min left: quiet
    p.checkScanAlert();
    expect(fired, isEmpty);

    openVisit(110); // 2:00 slot, only once
    p.checkScanAlert();
    p.checkScanAlert();
    expect(fired.length, 1);

    openVisit(80); // 1:30 slot
    p.checkScanAlert();
    expect(fired.length, 2);

    openVisit(20); // 0:30 slot
    p.checkScanAlert();
    expect(fired.length, 3);

    // Grace period (window over, scans accepted 2 more min): keeps beeping
    openVisit(-5); // grace slot 0
    p.checkScanAlert();
    p.checkScanAlert();
    expect(fired.length, 4);
    openVisit(-40); // grace slot 1
    p.checkScanAlert();
    expect(fired.length, 5);
    expect(grace, [false, false, false, true, true]);

    openVisit(-130); // grace over (acceptUntil passed): quiet
    p.checkScanAlert();
    expect(fired.length, 5);

    p.markScanned('v1', DateTime.now()); // scanned: no more reminders
    openVisit(50);
    p.checkScanAlert();
    expect(fired.length, 5);

    p.dispose();
    await sl.reset();
  });

  test('countdown format', () {
    expect(CountdownText.format(const Duration(minutes: 4, seconds: 12)), '04:12');
    expect(CountdownText.format(const Duration(seconds: 59)), '00:59');
    expect(CountdownText.format(const Duration(hours: 1, minutes: 5, seconds: 9)), '1:05:09');
    expect(CountdownText.format(const Duration(seconds: -3)), '00:00');
  });

  test('visit state follows the clock', () {
    final now = DateTime(2026, 12, 10, 16, 5);
    VisitModel v(int startMin, String outcome, {bool hidden = false}) => VisitModel(
      id: 'x',
      hidden: hidden,
      windowStart: now.add(Duration(minutes: startMin)),
      windowEnd: now.add(Duration(minutes: startMin + 15)),
      acceptUntil: now.add(Duration(minutes: startMin + 17)),
      outcome: outcome,
    );
    expect(v(-5, 'due').stateAt(now), VisitState.open);
    expect(v(10, 'upcoming', hidden: true).stateAt(now), VisitState.locked);
    expect(v(-1, 'upcoming', hidden: true).stateAt(now), VisitState.locked);
    expect(v(-30, 'due').stateAt(now), VisitState.missed); // grace passed
    expect(v(-30, 'completed_late').stateAt(now), VisitState.completed);
  });

  testWidgets('dashboard grid shows current and upcoming only', (tester) async {
    final body = todayJson(DateTime.now());
    final server = await _pumpDashboard(tester, body);

    expect(server.paths, ['guard/today']);
    expect(find.text('Afternoon Shift'), findsOneWidget);
    expect(find.text('On duty'), findsOneWidget);
    expect(find.text('Checkpoints scanned'), findsNothing);
    expect(find.textContaining('Surprise route'), findsNothing);

    // grid: current + upcoming only
    expect(find.byType(CurrentVisitCard), findsOneWidget);
    expect(find.byType(UpcomingVisitCard), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget); // bottom bar: Home, Report, Profile
    expect(find.text('Demo ckp 2'), findsOneWidget);
    final t = TodayModel.fromJson(body);
    // start–end time of the open window
    expect(
      find.text(DateFormatter.compactRange(t.now!.windowStart!, t.now!.windowEnd!)),
      findsOneWidget,
    );
    expect(find.text('Remaining'), findsNothing);

    // Live timer only on the locked card; the current card has no "Ends in"
    expect(find.textContaining('Ends in ', findRichText: true), findsNothing);
    expect(find.textContaining('Unlocks in ', findRichText: true), findsOneWidget);
    expect(find.byType(AnimatedLock), findsOneWidget);
    expect(find.text('Locked checkpoint'), findsOneWidget);

    // recent list is gone
    expect(find.text('Recent'), findsNothing);
    expect(find.text('Development Room'), findsNothing);

    await tester.tap(find.text('Scan now'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ScannerPage), findsOneWidget);
    expect(find.text('Demo ckp 2 · Building B → Floor 1'), findsOneWidget);

    // A successful scan comes back and marks the card with a check
    await tester.tap(find.text('Debug: enter QR token'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(TextField), 'qr-token-from-wall');
    await tester.tap(find.text('Submit'));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(seconds: 1));
    expect(server.paths, contains('guard/scans'));
    // Verified screen shows, then returns to Home by itself
    expect(find.text('Checkpoint verified'), findsOneWidget);
    expect(
      find.text('Demo ckp 2 has been marked as scanned and added to your patrol report.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Checkpoint verified'), findsNothing);
    expect(find.textContaining('Scanned · '), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Scan now'), findsNothing);

    await sl.reset();
  });

  testWidgets('scan reminder toast counts down and goes away once scanned', (tester) async {
    await _pumpDashboard(tester, todayJson(DateTime.now(), endInSeconds: 45));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));

    final toast = find.textContaining('Scan Demo ckp 2 now! Closes in 00:4', findRichText: true);
    expect(toast, findsOneWidget);
    expect(find.text('Scan now'), findsNWidgets(2)); // card + toast button

    // Scanned (or the next checkpoint took over): the toast closes
    tester
        .element(find.byType(CheckpointGrid))
        .read<DashboardProvider>()
        .markScanned('v-now', DateTime.now());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(toast, findsNothing);

    await sl.reset();
  });

  testWidgets('no open window shows the locked next checkpoint', (tester) async {
    await _pumpDashboard(tester, todayJson(DateTime.now(), withNow: false));

    expect(find.text('No checkpoint open right now'), findsOneWidget);
    expect(find.text('Locked checkpoint'), findsOneWidget);
    expect(find.textContaining('Opens '), findsOneWidget);
    expect(find.text('Scan now'), findsNothing);

    await sl.reset();
  });
}
