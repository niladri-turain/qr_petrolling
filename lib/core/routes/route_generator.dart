import 'package:flutter/material.dart';

import '../../data/models/checkpoint_model.dart';
import '../../data/models/scan_log_model.dart';
import '../../presentation/pages/history/history_page.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/otp_page.dart';
import '../../presentation/pages/dashboard/dashboard_page.dart';
import '../../presentation/pages/language/language_page.dart';
import '../../presentation/pages/profile/profile_page.dart';
import '../../presentation/pages/report/report_page.dart';
import '../../presentation/pages/scanner/scan_success_page.dart';
import '../../presentation/pages/scanner/scanner_page.dart';
import '../../presentation/pages/splash/splash_page.dart';
import 'app_routes.dart';

class RouteGenerator {
  RouteGenerator._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case AppRoutes.splash:
        return _page(const SplashPage(), settings);
      case AppRoutes.language:
        return _page(const LanguagePage(), settings);
      case AppRoutes.login:
        return _page(const LoginPage(), settings);
      case AppRoutes.otp:
        // args: mobile number (String)
        return _page(OtpPage(mobile: args as String? ?? ''), settings);
      case AppRoutes.dashboard:
        return _page(const DashboardPage(), settings);
      case AppRoutes.scanner:
        // args: ScannerArgs (or just a CheckpointModel)
        final scan = args is ScannerArgs ? args : ScannerArgs(checkpoint: args as CheckpointModel?);
        return _page(
          ScannerPage(checkpoint: scan.checkpoint, location: scan.location, visitId: scan.visitId),
          settings,
        );
      case AppRoutes.scanSuccess:
        // args: the saved scan log (ScanLogModel)
        return _page(ScanSuccessPage(log: args as ScanLogModel?), settings);
      case AppRoutes.history:
        return _page(const HistoryPage(), settings);
      case AppRoutes.report:
        return _page(const ReportPage(), settings);
      case AppRoutes.profile:
        return _page(const ProfilePage(), settings);
      default:
        return _page(
          Scaffold(body: Center(child: Text('No route for ${settings.name}'))),
          settings,
        );
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget child, RouteSettings settings) =>
      MaterialPageRoute(builder: (_) => child, settings: settings);
}
