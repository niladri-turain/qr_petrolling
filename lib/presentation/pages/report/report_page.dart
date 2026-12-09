import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/report_model.dart';
import '../../../data/models/task_model.dart';
import '../../../providers/report_provider.dart';
import '../../widgets/app_back_button.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/app_filter_tabs.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/stat_tile.dart';
import '../scanner/scanner_page.dart';
import 'widgets/report_history_card.dart';
import 'widgets/scan_timeline.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ReportProvider>(
      // TODO: switch to ..load() when the API is ready.
      create: (_) => sl<ReportProvider>()..loadMock(),
      child: const _ReportView(),
    );
  }
}

class _ReportView extends StatelessWidget {
  const _ReportView();

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ReportProvider>();
    final report = p.report;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: report == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
                  children: [
                    Row(
                      children: [
                        const AppBackButton(),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text(
                            'Patrol Report',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        AppIconButton(
                          icon: Icons.download_rounded,
                          tooltip: 'Download report',
                          onPressed: () => _toast(context, 'Report download coming soon'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AppFilterTabs<ReportRange>(
                      values: ReportRange.values,
                      selected: p.range,
                      labelOf: (r) => r.label,
                      onChanged: p.loadMock,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: StatTile(
                            value: report.scannedCount,
                            label: 'Scanned',
                            valueColor: AppColors.successText,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatTile(
                            value: report.pendingCount,
                            label: 'Pending',
                            valueColor: AppColors.warningText,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: StatTile(value: report.totalCount, label: 'Total')),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _SectionHeader(
                      title: report.floorName,
                      trailing: '${DateFormatter.dayMonth(report.date)} · '
                          '${report.visitType == VisitType.oneTime ? 'One Time' : 'Multiple'}',
                    ),
                    const SizedBox(height: 12),
                    ScanTimeline(entries: report.entries),
                    if (report.earlier.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      const _SectionHeader(title: 'Earlier'),
                      const SizedBox(height: 12),
                      for (final item in report.earlier) ...[
                        ReportHistoryCard(
                          item: item,
                          onTap: () => _toast(context, 'Detailed history coming soon'),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ],
                ),
        ),
        bottomNavigationBar: AppBottomNavBar(
          current: NavTab.report,
          onTabSelected: (tab) {
            if (tab == NavTab.home) Navigator.maybePop(context);
          },
          onScanPressed: () => Navigator.pushNamed(
            context,
            AppRoutes.scanner,
            arguments: ScannerArgs(
              checkpoint: report?.nextPending,
              location: report?.floorName,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (trailing != null)
          Text(trailing!, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ],
    );
  }
}
