import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_language.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/models/guard_model.dart';
import '../../../providers/auth_provider.dart';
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
  AppLanguage _language = sl<StorageService>().language;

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
    ).showSnackBar(const SnackBar(content: Text('Session expired. Please sign in again.')));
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
    final picked = await showLanguageDialog(context, _language);
    if (picked == null || !mounted) return;
    setState(() => _language = picked);
    sl<StorageService>().saveLanguage(picked);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          content: Text('${picked.label} language selected'),
        ),
      );
  }

  Future<void> _confirmLogout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log out?', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
          'You will need to sign in again with an OTP to continue your patrol.',
          style: TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Log out', style: TextStyle(fontWeight: FontWeight.w700)),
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: AppBottomNavBar(
          current: NavTab.profile,
          onTabSelected: (tab) => AppBottomNavBar.navigate(context, NavTab.profile, tab),
        ),
        body: g == null
            ? _EmptyState(loading: p.isLoading, error: p.error, onRetry: _load)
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
                          if (p.error != null) ...[
                            _ErrorBanner(message: p.error!, onRetry: _load),
                            const SizedBox(height: 16),
                          ],
                          ProfileInfoCard(title: 'Personal details', items: _items(g)),
                          const SizedBox(height: 24),
                          ProfileInfoCard(
                            title: 'Preferences',
                            items: [
                              ProfileInfoItem(
                                icon: Icons.translate_rounded,
                                label: 'Select language',
                                value: _language.label,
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
      label: 'Mobile number',
      value: formatMobile(g.mobile),
    ),
    ProfileInfoItem(icon: Icons.mail_outline_rounded, label: 'Email', value: _orDash(g.email)),
    ProfileInfoItem(
      icon: Icons.badge_outlined,
      label: 'Employee code',
      value: _orDash(g.employeeCode),
    ),
    ProfileInfoItem(icon: Icons.location_on_outlined, label: 'Address', value: _orDash(g.address)),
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
            child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.w700)),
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
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
