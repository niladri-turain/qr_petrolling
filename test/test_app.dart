import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_petrolling/core/di/service_locator.dart';
import 'package:qr_petrolling/core/routes/route_generator.dart';
import 'package:qr_petrolling/core/theme/app_theme.dart';
import 'package:qr_petrolling/l10n/app_localizations.dart';
import 'package:qr_petrolling/providers/auth_provider.dart';
import 'package:qr_petrolling/providers/locale_provider.dart';

/// The app's providers, language and routes around one page ([home], or the
/// route named [initial]), without going through the splash.
Widget testApp({Widget? home, String? initial}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<LocaleProvider>(create: (_) => sl<LocaleProvider>()),
    ChangeNotifierProvider<AuthProvider>(create: (_) => sl<AuthProvider>()),
  ],
  child: Consumer<LocaleProvider>(
    builder: (_, locale, _) => MaterialApp(
      theme: AppTheme.light(locale.language),
      locale: Locale(locale.language.code),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
      onGenerateInitialRoutes: initial == null
          ? null
          : (_) => [RouteGenerator.onGenerateRoute(RouteSettings(name: initial))],
      onGenerateRoute: RouteGenerator.onGenerateRoute,
    ),
  ),
);
