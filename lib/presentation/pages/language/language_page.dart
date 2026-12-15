import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_language.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/language_option.dart';
import '../../widgets/primary_button.dart';

/// Shown once after the splash on a new install. Tapping a language previews
/// it on this screen straight away; Continue keeps it.
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  Future<void> _continue(BuildContext context) async {
    await context.read<LocaleProvider>().confirm();
    if (!context.mounted) return;
    final loggedIn = context.read<AuthProvider>().isLoggedIn;
    Navigator.pushReplacementNamed(context, loggedIn ? AppRoutes.dashboard : AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final l10n = context.l10n;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const _Header(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 30, 28, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.chooseLanguageTitle, style: AppTextStyles.h1),
                          const SizedBox(height: 8),
                          Text(l10n.chooseLanguageSubtitle, style: AppTextStyles.body),
                          const SizedBox(height: 24),
                          for (final l in AppLanguage.values)
                            LanguageOption(
                              language: l,
                              selected: l == locale.language,
                              onTap: () => locale.select(l),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                child: PrimaryButton(
                  label: l10n.continueLabel,
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => _continue(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: const SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 36),
          child: Column(
            children: [
              AppLogo(size: 80, animated: true),
              SizedBox(height: 16),
              Text(
                AppStrings.appName,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
