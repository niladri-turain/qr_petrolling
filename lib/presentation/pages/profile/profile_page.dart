import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../../../data/models/guard_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/logout_button.dart';
import 'widgets/language_dialog.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_info_card.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProfileProvider>(
      create: (_) => sl<ProfileProvider>(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  /// Calls GET guard/me. On 401 the session is gone, so go back to login.
  Future<void> _load() async {
    final p = context.read<ProfileProvider>();
    await p.load();
    if (!mounted || !p.sessionExpired) return;
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.sessionExpired)));
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  /// "+919876543210" -> "+91 98765 43210"
  static String formatMobile(String m) {
    final digits = m.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return m;
    final local = digits.substring(digits.length - 10);
    return '${AppStrings.countryCode} ${local.substring(0, 5)} ${local.substring(5)}';
  }

  static String _orDash(String? v) => (v == null || v.trim().isEmpty) ? '—' : v.trim();

  Future<void> _selectLanguage() async {
    final locale = context.read<LocaleProvider>();
    final picked = await showLanguageDialog(context, locale.language);
    if (picked == null || !mounted) return;
    locale.select(picked);
    // This screen has not rebuilt yet, so take the toast text from the new language.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          content: Text(lookupAppLocalizations(Locale(picked.code)).languageSelected),
        ),
      );
  }

  Future<void> _confirmLogout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(ctx.l10n.logOutQuestion, style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
          ctx.l10n.logOutMessage,
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
            child: Text(ctx.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(ctx.l10n.logOut, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;

    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProfileProvider>();
    final loggingOut = context.watch<AuthProvider>().isLoading;
    final g = p.guard;
    final l10n = context.l10n;
    final error = p.errorText(l10n);
    final language = context.watch<LocaleProvider>().language;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: AppBottomNavBar(
          current: NavTab.profile,
          onTabSelected: (tab) => AppBottomNavBar.navigate(context, NavTab.profile, tab),
        ),
        body: g == null
            ? _EmptyState(loading: p.isLoading, error: error, onRetry: _load)
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _load,
                child: ListView(
                  padding: EdgeInsets.zero,
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    ProfileHeader(name: g.fullName, employeeCode: g.employeeCode),
                    if (p.isLoading) const LinearProgressIndicator(minHeight: 2),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
                      child: Column(
                        children: [
                          if (error != null) ...[
                            _ErrorBanner(message: error, onRetry: _load),
                            const SizedBox(height: 16),
                          ],
                          ProfileInfoCard(title: l10n.personalDetails, items: _items(g)),
                          const SizedBox(height: 24),
                          ProfileInfoCard(
                            title: l10n.preferences,
                            items: [
                              ProfileInfoItem(
                                icon: Icons.translate_rounded,
                                label: l10n.selectLanguage,
                                value: language.nativeName,
                                onTap: _selectLanguage,
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          LogoutButton(isLoading: loggingOut, onPressed: _confirmLogout),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  List<ProfileInfoItem> _items(GuardModel g) => [
    ProfileInfoItem(
      icon: Icons.phone_rounded,
      label: context.l10n.mobileNumber,
      value: formatMobile(g.mobile),
    ),
    ProfileInfoItem(
      icon: Icons.mail_outline_rounded,
      label: context.l10n.email,
      value: _orDash(g.email),
    ),
    ProfileInfoItem(
      icon: Icons.badge_outlined,
      label: context.l10n.employeeCode,
      value: _orDash(g.employeeCode),
    ),
    ProfileInfoItem(
      icon: Icons.location_on_outlined,
      label: context.l10n.address,
      value: _orDash(g.address),
    ),
  ];
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 18, color: AppColors.warningText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppColors.warningText),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: AppColors.warningText),
            child: Text(context.l10n.retry, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

/// First load with nothing cached: spinner, or error + retry.
class _EmptyState extends StatelessWidget {
  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  const _EmptyState({required this.loading, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    if (loading || error == null) return const Center(child: CircularProgressIndicator());
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.textHint),
            const SizedBox(height: 12),
            Text(
              error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(context.l10n.tryAgain)),
          ],
        ),
      ),
    );
  }
}
