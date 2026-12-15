import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/di/service_locator.dart';
import 'core/routes/app_routes.dart';
import 'core/routes/route_generator.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';

class QrPatrollingApp extends StatelessWidget {
  const QrPatrollingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // App-wide providers. Screen-level providers are created inside each page.
      providers: [
        ChangeNotifierProvider<LocaleProvider>(create: (_) => sl<LocaleProvider>()),
        ChangeNotifierProvider<AuthProvider>(create: (_) => sl<AuthProvider>()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (_, locale, _) => MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(locale.language),
          locale: Locale(locale.language.code),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: RouteGenerator.onGenerateRoute,
        ),
      ),
    );
  }
}
