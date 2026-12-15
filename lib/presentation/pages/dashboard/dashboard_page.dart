import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/services/alert_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../../../data/models/checkpoint_model.dart';
import '../../../data/models/duty_model.dart';
import '../../../data/models/scan_log_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../widgets/countdown_text.dart';
import '../../widgets/animated_qr_icon.dart';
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
  DashboardProvider? _provider;

  /// Visit the scan-reminder toast on screen is about (null = none).
  String? _alertVisitId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = _provider = context.read<DashboardProvider>();
      p.addListener(_dropStaleAlert);
      p.onReminder = (title, body) {
        if (mounted) _toast(title.isEmpty ? body : '$title · $body');
      };
      p.onScanAlert = _scanAlert;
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
    ).showSnackBar(SnackBar(content: Text(context.l10n.sessionExpired)));
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  /// Last 2 minutes of an unscanned window, and the whole grace period:
  /// beep and a toast every 30 s. The toast counts down live and closes at
  /// 0, then the dashboard refreshes so the next checkpoint shows.
  void _scanAlert(VisitModel v, Duration left, bool grace) {
    if (!mounted) return;
    final p = context.read<DashboardProvider>();
    final target = grace ? v.closesAt : v.windowEnd;
    if (target == null) return;
    sl<AlertService>().beep();
    _alertVisitId = v.id;
    final name = v.checkpointName ?? context.l10n.checkpoint;
    const white = TextStyle(fontWeight: FontWeight.w600, color: Colors.white);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.warningText, // same colour for window and grace
          // Stays until the countdown hits 0 (closed there) or the next alert.
          duration: left + const Duration(seconds: 2),
          content: Row(
            children: [
              Icon(
                grace ? Icons.hourglass_bottom_rounded : Icons.alarm_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (grace)
                      Text(
                        context.l10n.graceTimeCaps,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: context.tracking(0.8),
                          color: Colors.white,
                        ),
                      ),
                    CountdownText(
                      target: target,
                      clockOffset: p.clockOffset,
                      textAlign: TextAlign.start,
                      message: (time) => grace
                          ? context.l10n.graceToast(name, time)
                          : context.l10n.windowToast(name, time),
                      style: white,
                      timeStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                      onDone: () {
                        if (_alertVisitId == v.id) _hideAlert();
                        if (grace) p.onCountdownDone(); // load the next checkpoint
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _ToastScanButton(
                onTap: () {
                  _hideAlert();
                  _scan(v, p);
                },
              ),
            ],
          ),
        ),
      );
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
            ? context.l10n.noCheckpointOpen
            : context.l10n.nextUnlocksAt(DateFormatter.time(opens)),
      );
      return;
    }
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.scanner,
      arguments: ScannerArgs(
        checkpoint: CheckpointModel(
          id: v.sequence,
          name: v.checkpointName ?? context.l10n.checkpoint,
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
  void dispose() {
    _provider?.removeListener(_dropStaleAlert);
    super.dispose();
  }

  /// The toast belongs to one visit: once it is scanned, closed or the next
  /// checkpoint takes over, the toast goes away.
  void _dropStaleAlert() {
    final id = _alertVisitId;
    if (id == null || !mounted) return;
    if (_provider?.currentVisit?.id != id) _hideAlert();
  }

  void _hideAlert() {
    _alertVisitId = null;
    if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DashboardProvider>();
    final l10n = context.l10n;
    final error = p.errorText(l10n);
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
                  child: _EmptyState(message: error ?? l10n.noDutyToday, onRetry: _load),
                )
              else ...[
                if (error != null)
                  SliverToBoxAdapter(
                    child: _ErrorBanner(message: error, onRetry: _load),
                  ),
                _SectionTitle(l10n.checkpoints).asSliver(),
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
                      emptyText: duty.isUpcoming ? l10n.dutyNotStarted : l10n.noMoreCheckpoints,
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
            child: Text(context.l10n.retry, style: const TextStyle(fontWeight: FontWeight.w700)),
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
          OutlinedButton(onPressed: onRetry, child: Text(context.l10n.refresh)),
        ],
      ),
    );
  }
}

/// Same look as the checkpoint card's button: navy, animated QR, "Scan now".
class _ToastScanButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ToastScanButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AnimatedQrIcon(size: 24),
          const SizedBox(width: 8),
          Text(context.l10n.scanNow),
        ],
      ),
    );
  }
}
