import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qr_petrolling/core/constants/app_language.dart';
import 'package:qr_petrolling/core/di/service_locator.dart';
import 'package:qr_petrolling/core/routes/route_generator.dart';
import 'package:qr_petrolling/core/services/storage_service.dart';
import 'package:qr_petrolling/data/models/auth_session_model.dart';
import 'package:qr_petrolling/data/models/guard_model.dart';
import 'package:qr_petrolling/presentation/pages/auth/login_page.dart';
import 'package:qr_petrolling/presentation/pages/dashboard/dashboard_page.dart';
import 'package:qr_petrolling/presentation/pages/profile/profile_page.dart';
import 'package:qr_petrolling/presentation/widgets/user_avatar.dart';
import 'package:qr_petrolling/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OkServer implements HttpClientAdapter {
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? _, Future<void>? _) async {
    paths.add('${o.method} ${o.path} ${o.headers['Authorization']}');
    final data = o.path == 'guard/me'
        ? {
            'guard': {
              'id': 'g-1',
              'fullName': 'Test Guard',
              'mobile': '+919876543210',
              'email': 'guard@example.com',
              'employeeCode': 'BP002',
              'address': '12 Test Lane\n143, A-8',
              'status': 'active',
              'phoneVerified': true,
            },
          }
        : {};
    return ResponseBody.fromString(
      jsonEncode({'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('profile shows stored guard and logs out', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await setupServiceLocator();
    final server = _OkServer();
    sl<Dio>().httpClientAdapter = server;

    final storage = sl<StorageService>();
    await storage.saveSession(
      AuthSessionModel(
        accessToken: 'token-abc',
        expiresAt: DateTime.now().add(const Duration(minutes: 15)),
        guard: GuardModel(
          id: 'g-1',
          fullName: 'Cached Name',
          mobile: '+919876543210',
          email: 'old@mail.com',
          employeeCode: 'BP002',
          address: 'Old address',
          phoneVerified: true,
        ),
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>(
        create: (_) => sl<AuthProvider>(),
        // Start on the dashboard only (initialRoute would also build the splash
        // underneath, whose timer pushes another dashboard).
        child: MaterialApp(
          onGenerateInitialRoutes: (_) => [
            RouteGenerator.onGenerateRoute(const RouteSettings(name: '/dashboard')),
          ],
          onGenerateRoute: RouteGenerator.onGenerateRoute,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DashboardPage), findsOneWidget);

    // Profile is a bottom tab again; tapping the name in the header also opens it
    expect(find.text('Profile'), findsOneWidget);
    await tester.tap(find.text('Cached Name'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProfilePage), findsOneWidget);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // GET guard/me with the bearer token, and the screen shows its data
    expect(server.paths, contains('GET guard/me Bearer token-abc'));
    expect(
      find.descendant(of: find.byType(ProfilePage), matching: find.text('Test Guard')),
      findsOneWidget,
    );
    expect(find.text('Cached Name'), findsNothing);
    expect(find.text('12 Test Lane\n143, A-8'), findsOneWidget);
    expect(sl<StorageService>().guard?.email, 'guard@example.com');
    expect(find.text('Security Guard · BP002'), findsOneWidget);
    expect(find.text('+91 98765 43210'), findsOneWidget);
    expect(find.text('guard@example.com'), findsOneWidget);

    // Language: English by default; picking one closes the popup and shows a toast
    Future<void> openLanguages() async {
      await tester.ensureVisible(find.text('Select language'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Select language'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    expect(find.text('English'), findsOneWidget);
    await openLanguages();
    expect(find.byType(Dialog), findsOneWidget);
    for (final code in ['en', 'bn', 'hi']) {
      expect(find.byKey(Key('language-$code')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('language-bn')));
    await settle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Bengali language selected'), findsOneWidget);
    expect(find.text('Bengali'), findsOneWidget);
    expect(storage.language, AppLanguage.bengali);

    await openLanguages();
    await tester.tap(find.byKey(const Key('language-hi')));
    await settle();
    expect(find.text('Hindi language selected'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await settle();

    // Bottom bar: Home returns to the dashboard; the avatar opens Profile again
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProfilePage), findsNothing);
    await tester.tap(find.byType(UserAvatar));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Log out -> confirm -> login, storage cleared
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Log out'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Log out?'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.text('Log out')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(server.paths, contains('POST guard/auth/logout Bearer token-abc'));
    expect(storage.token, isNull);
    expect(storage.guard, isNull);
    expect(find.byType(LoginPage), findsOneWidget);

    await sl.reset();
  });
}
