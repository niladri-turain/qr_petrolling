import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/checkpoint_model.dart';
import '../../../providers/dashboard_provider.dart';
import '../../widgets/app_bottom_nav_bar.dart';
import '../../widgets/checkpoint_card.dart';
import '../scanner/scanner_page.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/task_summary_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DashboardProvider>(
      // TODO: switch to ..loadTask() when the API is ready.
      create: (_) => sl<DashboardProvider>()..loadMock(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  void _openScanner(BuildContext context, CheckpointModel? checkpoint) {
    Navigator.pushNamed(
      context,
      AppRoutes.scanner,
      arguments: ScannerArgs(
        checkpoint: checkpoint,
        location: context.read<DashboardProvider>().task?.floorName,
      ),
    );
  }

  void _onCheckpointTap(BuildContext context, CheckpointModel c) {
    if (c.isScanned) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${c.name} is already scanned')));
      return;
    }
    _openScanner(context, c);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DashboardProvider>();
    final task = p.task;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: task == null
            ? const Center(child: CircularProgressIndicator())
            : CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: DashboardHeader(
                      userName: p.user?.name ?? '',
                      child: TaskSummaryCard(
                        task: task,
                        scanned: p.scannedCount,
                        total: p.totalCount,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: _SectionTitle()),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
                    sliver: SliverGrid.builder(
                      itemCount: p.checkpoints.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 128,
                      ),
                      itemBuilder: (_, i) {
                        final c = p.checkpoints[i];
                        return CheckpointCard(
                          checkpoint: c,
                          onTap: () => _onCheckpointTap(context, c),
                        );
                      },
                    ),
                  ),
                ],
              ),
        bottomNavigationBar: AppBottomNavBar(
          current: NavTab.home,
          onTabSelected: (tab) {
            if (tab == NavTab.report) Navigator.pushNamed(context, AppRoutes.report);
          },
          onScanPressed: () => _openScanner(context, p.nextPending),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 22, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              'Checkpoints',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            'Tap a card to scan',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
