import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_petrolling/app.dart';
import 'package:qr_petrolling/core/di/service_locator.dart';
import 'package:qr_petrolling/core/services/storage_service.dart';
import 'package:qr_petrolling/presentation/pages/dashboard/dashboard_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers the two auth endpoints like the real server (fixed OTP 1234).
class _FakeAuthServer implements HttpClientAdapter {
  final requests = <String, Map<String, dynamic>>{};

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? _, Future<void>? _) async {
    final body = Map<String, dynamic>.from(o.data as Map);
    requests[o.path] = body;
    final soon = DateTime.now().toUtc();
    if (o.path.endsWith('otp/request')) {
      return _json(200, {
        'data': {
          'challenge': {
            'challengeId': 'ch-1',
            'expiresAt': soon.add(const Duration(minutes: 5)).toIso8601String(),
            'resendAvailableAt': soon.add(const Duration(seconds: 30)).toIso8601String(),
            'otpMode': 'fixed',
          },
        },
      });
    }
    if (body['otp'] != '1234') {
      return _json(400, {
        'error': {'code': 'OTP_INVALID', 'message': 'The code is incorrect.'},
      });
    }
    return _json(200, {
      'data': {
        'accountStatus': 'active',
        'accessToken': 'token-abc',
        'tokenType': 'Bearer',
        'expiresIn': 900,
        'expiresAt': soon.add(const Duration(minutes: 15)).toIso8601String(),
        'guard': {
          'id': 'g-1',
          'fullName': 'Test Guard',
          'mobile': '+919876543210',
          'employeeCode': 'BP002',
          'status': 'active',
          'phoneVerified': true,
        },
      },
    });
  }

  ResponseBody _json(int status, Object data) => ResponseBody.fromString(
    jsonEncode(data),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('splash -> login (+91) -> OTP API -> dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await setupServiceLocator();
    final server = _FakeAuthServer();
    sl<Dio>().httpClientAdapter = server;
    await tester.pumpWidget(const QrPatrollingApp());

    // Splash
    expect(find.text('QR Patrolling'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));

    // New install: language screen. Tapping a language switches it at once
    expect(find.text('Choose your language'), findsOneWidget);
    await tester.tap(find.byKey(const Key('language-hi')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('अपनी भाषा चुनें'), findsOneWidget);
    await tester.tap(find.byKey(const Key('language-en')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Login: validation
    expect(find.text('+91'), findsOneWidget);
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    expect(find.text('Please enter your mobile number'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '98765');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Valid number. Tap Send OTP to continue.'), findsNothing);

    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Verified'), findsOneWidget);

    // Request OTP -> challenge stored
    await tester.runAsync(() async {
      await tester.tap(find.text('Send OTP'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(server.requests['guard/auth/otp/request'], {'mobile': '9876543210'});
    final storage = sl<StorageService>();
    expect(storage.otpChallenge?.challengeId, 'ch-1');
    expect(find.textContaining('+91 98765 43210', findRichText: true), findsOneWidget);
    expect(find.textContaining('Resend code in', findRichText: true), findsOneWidget);

    // Wrong code -> server message
    await tester.runAsync(() async {
      await tester.enterText(find.byType(TextField), '0000');
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('The code is incorrect.'), findsOneWidget);

    // Correct code -> token + guard saved, dashboard shows the guard
    await tester.runAsync(() async {
      await tester.enterText(find.byType(TextField), '1234');
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(server.requests['guard/auth/otp/verify'], {
      'mobile': '9876543210',
      'challengeId': 'ch-1',
      'otp': '1234',
    });
    expect(storage.token, 'token-abc');
    expect(storage.guard?.fullName, 'Test Guard');
    expect(storage.otpChallenge, isNull);
    expect(storage.isLoggedIn, isTrue);
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.text('Test Guard'), findsOneWidget);

    await sl.reset();
  });

  testWidgets('language screen is skipped once chosen, and the choice is kept', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'app_language': 'bn', 'app_language_confirmed': true});
    await setupServiceLocator();
    await tester.pumpWidget(const QrPatrollingApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('স্বাগতম, গার্ড'), findsOneWidget);
    expect(find.text('OTP পাঠান'), findsOneWidget);
    await tester.tap(find.text('OTP পাঠান'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('আপনার মোবাইল নম্বর লিখুন'), findsOneWidget);

    await sl.reset();
  });
}
