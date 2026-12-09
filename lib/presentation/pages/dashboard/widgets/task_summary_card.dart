import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/models/task_model.dart';
import '../../../widgets/app_progress_bar.dart';
import '../../../widgets/visit_type_chip.dart';

/// "Today's task" card: floor, visit type, time window and scan progress.
class TaskSummaryCard extends StatelessWidget {
  final TaskModel task;
  final int scanned;
  final int total;

  const TaskSummaryCard({
    super.key,
    required this.task,
    required this.scanned,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "TODAY'S TASK · ASSIGNED BY ADMIN",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: AppColors.textOnPrimaryMuted,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            task.floorName,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              VisitTypeChip(type: task.visitType),
              Text(
                DateFormatter.timeRange(task.startTime, task.endTime),
                style: const TextStyle(fontSize: 13, color: AppColors.textOnPrimarySoft),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Checkpoints scanned',
                  style: TextStyle(fontSize: 13, color: AppColors.textOnPrimarySoft),
                ),
              ),
              Text(
                '$scanned / $total',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppProgressBar(value: total == 0 ? 0 : scanned / total),
        ],
      ),
    );
  }
}
