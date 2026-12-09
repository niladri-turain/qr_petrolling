import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_petrolling/app.dart';
import 'package:qr_petrolling/core/di/service_locator.dart';
import 'package:qr_petrolling/presentation/pages/dashboard/dashboard_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('splash -> login (+91) -> random OTP -> dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await setupServiceLocator();
    await tester.pumpWidget(const QrPetrollingApp());

    // Splash
    expect(find.text('QR Petrolling'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));

    // Login: validation
    expect(find.text('+91'), findsOneWidget);
    await tester.tap(find.text('Send OTP'));
    await tester.pump();
    expect(find.text('Please enter your mobile number'), findsOneWidget);

    // Partial number: no verified badge text yet
    await tester.enterText(find.byType(TextField), '98765');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Valid number. Tap Send OTP to continue.'), findsNothing);

    // Full valid number: verified state appears
    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Valid number. Tap Send OTP to continue.'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);

    await tester.tap(find.text('Send OTP'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    // OTP: read the random code from the SMS-like snackbar
    expect(find.textContaining('+91 98765 43210', findRichText: true), findsOneWidget);
    final msg = tester.widget<Text>(find.textContaining('Your QR Petrolling OTP is')).data!;
    final otp = msg.split(' ').last;
    expect(otp.length, 4);

    // wrong code first
    await tester.enterText(find.byType(TextField), otp == '1111' ? '2222' : '1111');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Incorrect code. Please try again.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), otp);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DashboardPage), findsOneWidget);

    await sl.reset();
  });
}
