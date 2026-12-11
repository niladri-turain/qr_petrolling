import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/checkpoint_model.dart';
import '../../../data/models/duty_model.dart';
import '../../../data/models/scan_log_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../scanner/scanner_page.dart';
import 'widgets/current_visit_card.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/duty_summary_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DashboardProvider>(
      create: (_) => sl<DashboardProvider>(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().onReminder = (title, body) {
        if (mounted) _toast(title.isEmpty ? body : '$title · $body');
      };
      _load();
    });
  }

  /// GET guard/today. On 401 the session is gone: back to login.
  Future<void> _load() async {
    final p = context.read<DashboardProvider>();
    await p.load();
    if (!mounted || !p.sessionExpired) return;
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Session expired. Please sign in again.')));
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _scan(VisitModel? v, DashboardProvider p) async {
    if (v == null) {
      final opens = p.nextVisit?.windowStart;
      _toast(
        opens == null
            ? 'No checkpoint is open right now'
            : 'Next checkpoint unlocks at ${DateFormatter.time(opens)}',
      );
      return;
    }
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.scanner,
      arguments: ScannerArgs(
        checkpoint: CheckpointModel(
          id: v.sequence,
          name: v.checkpointName ?? 'Checkpoint',
          qrCode: v.checkpointCode ?? '',
        ),
        location: v.locationText,
        visitId: v.id,
      ),
    );
    // The scanner hands back the scan log when the QR matched.
    if (result is ScanLogModel) {
      p.markScanned(v.id, result.scannedAt);
      p.load(); // pick up the server's updated progress / next visit
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DashboardProvider>();
    final duty = p.duty;
    final current = p.currentVisit;
    final slot = p.currentSlot;
    final next = p.nextVisit;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: DashboardHeader(
                  userName: p.user?.fullName ?? '',
                  onProfileTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                  child: duty != null ? DutySummaryCard(duty: duty) : const SizedBox.shrink(),
                ),
              ),
              if (!p.hasLoaded)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (duty == null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(message: p.error ?? 'No duty for you today.', onRetry: _load),
                )
              else ...[
                if (p.error != null)
                  SliverToBoxAdapter(
                    child: _ErrorBanner(message: p.error!, onRetry: _load),
                  ),
                const _SectionTitle('Checkpoints').asSliver(),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: CheckpointGrid(
                      current: slot,
                      scannedAt: slot == null ? null : p.scannedAtOf(slot),
                      upcoming: next,
                      now: p.now,
                      onScan: () => _scan(current, p),
                      clockOffset: p.clockOffset,
                      onTimerDone: p.onCountdownDone,
                      emptyText: duty.isUpcoming
                          ? 'Your duty has not started yet'
                          : 'No more checkpoints today',
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 48)),
              ],
            ],
          ),
        ),
        bottomNavigationBar: AppBottomNavBar(
          current: NavTab.home,
          onTabSelected: (tab) => AppBottomNavBar.navigate(context, NavTab.home, tab),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  Widget asSliver() => SliverToBoxAdapter(child: this);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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

class _EmptyState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _EmptyState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.event_busy_rounded, size: 44, color: AppColors.textHint),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: const Text('Refresh')),
        ],
      ),
    );
  }
}
