import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../../../data/models/scan_history_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/history_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import 'widgets/history_tile.dart';

/// Every scan the guard has made (GET guard/history), grouped by day.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HistoryProvider>(
      create: (_) => sl<HistoryProvider>(),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final p = context.read<HistoryProvider>();
    await p.load();
    if (!mounted || !p.sessionExpired) return;
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.sessionExpired)));
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  bool _onScroll(ScrollNotification n, HistoryProvider p) {
    if (n.metrics.extentAfter < 300) p.loadMore();
    return false;
  }

  static String _dayLabel(DateTime d, AppLocalizations l) {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = DateUtils.dateOnly(d);
    final diff = today.difference(day).inDays;
    if (diff == 0) return l.today;
    if (diff == 1) return l.yesterday;
    return '${DateFormatter.dayMonth(d, l)} ${d.year}';
  }

  /// Rows for the list: a day header before each new day, then its scans.
  static List<Object> _rows(List<ScanHistoryModel> items, AppLocalizations l) {
    final rows = <Object>[];
    String? last;
    for (final s in items) {
      final label = s.receivedAt == null ? l.earlier : _dayLabel(s.receivedAt!, l);
      if (label != last) {
        rows.add(label);
        last = label;
      }
      rows.add(s);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<HistoryProvider>();
    final l10n = context.l10n;
    final error = p.errorText(l10n);
    final visible = p.visibleItems;
    final rows = _rows(visible, l10n);
    final accepted = p.items.where((s) => s.accepted).length;
    final rejected = p.items.length - accepted;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: AppBottomNavBar(
          current: NavTab.history,
          onTabSelected: (tab) => AppBottomNavBar.navigate(context, NavTab.history, tab),
        ),
        body: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _load,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(n, p),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(
                    accepted: accepted,
                    rejected: rejected,
                    showCounts: p.items.isNotEmpty,
                  ),
                ),
                if (!p.hasLoaded)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (p.items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(error: error, onRetry: _load),
                  )
                else ...[
                  if (error != null)
                    SliverToBoxAdapter(
                      child: _ErrorBanner(message: error, onRetry: _load),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.scanCount(visible.length),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          _FilterDropdown(value: p.filter, onChanged: p.setFilter),
                        ],
                      ),
                    ),
                  ),
                  if (visible.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 48, 32, 8),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.filter_alt_off_rounded,
                              size: 40,
                              color: AppColors.textHint,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              p.filter.emptyText(l10n),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    sliver: SliverList.builder(
                      itemCount: rows.length,
                      itemBuilder: (_, i) {
                        final r = rows[i];
                        if (r is String) return _DayHeader(r);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: HistoryTile(scan: r as ScanHistoryModel),
                        );
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 40),
                      child: Center(
                        child: p.loadingMore
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : p.hasMore && p.filter != HistoryFilter.all
                            // A filtered list may be too short to scroll for more.
                            ? TextButton(onPressed: p.loadMore, child: Text(l10n.loadMore))
                            : p.hasMore
                            ? const SizedBox(height: 22)
                            : Text(
                                l10n.allCaughtUp,
                                style: const TextStyle(fontSize: 12.5, color: AppColors.textHint),
                              ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int accepted;
  final int rejected;
  final bool showCounts;

  const _Header({required this.accepted, required this.rejected, required this.showCounts});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 18, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.historyTitle,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.historySubtitle,
            style: const TextStyle(fontSize: 14, color: AppColors.textOnPrimaryMuted),
          ),
          if (showCounts) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                _CountChip(
                  icon: Icons.check_circle_rounded,
                  color: AppColors.accent,
                  text: context.l10n.acceptedCount(accepted),
                ),
                _CountChip(
                  icon: Icons.cancel_rounded,
                  color: const Color(0xFFF87171),
                  text: context.l10n.missedCount(rejected),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _CountChip({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textOnPrimarySoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final String text;

  const _DayHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 10),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: context.tracking(0.8),
          color: AppColors.textHint,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String? error;
  final VoidCallback onRetry;

  const _EmptyState({this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(color: AppColors.iconTileBg, shape: BoxShape.circle),
            child: Icon(
              error == null ? Icons.history_rounded : Icons.cloud_off_rounded,
              size: 44,
              color: AppColors.textHint,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            error == null ? context.l10n.noHistory : context.l10n.historyLoadFailed,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            error ?? context.l10n.historyEmptyHint,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          OutlinedButton(onPressed: onRetry, child: Text(context.l10n.refresh)),
        ],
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

/// "All / On time / Late / Missed" dropdown for the history list.
class _FilterDropdown extends StatelessWidget {
  final HistoryFilter value;
  final ValueChanged<HistoryFilter> onChanged;

  const _FilterDropdown({required this.value, required this.onChanged});

  static Color _dot(HistoryFilter f) => switch (f) {
    HistoryFilter.all => AppColors.primary,
    HistoryFilter.onTime => AppColors.success,
    HistoryFilter.late => AppColors.warning,
    HistoryFilter.missed => AppColors.error,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<HistoryFilter>(
          key: const Key('history-filter'),
          value: value,
          borderRadius: BorderRadius.circular(12),
          dropdownColor: AppColors.surface,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
          onChanged: (f) {
            if (f != null) onChanged(f);
          },
          items: [
            for (final f in HistoryFilter.values)
              DropdownMenuItem(
                value: f,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: _dot(f), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      f.label(context.l10n),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

extension _HistoryFilterText on HistoryFilter {
  String label(AppLocalizations l) => switch (this) {
    HistoryFilter.all => l.all,
    HistoryFilter.onTime => l.onTime,
    HistoryFilter.late => l.late,
    HistoryFilter.missed => l.missed,
  };

  String emptyText(AppLocalizations l) => switch (this) {
    HistoryFilter.all => l.noHistory,
    HistoryFilter.onTime => l.noOnTimeScans,
    HistoryFilter.late => l.noLateScans,
    HistoryFilter.missed => l.noMissedScans,
  };
}
