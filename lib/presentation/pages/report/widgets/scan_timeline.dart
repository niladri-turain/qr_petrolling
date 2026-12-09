import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/models/report_model.dart';
import '../../../widgets/status_badge.dart';

/// White card listing each checkpoint with its scan time on a vertical line.
class ScanTimeline extends StatelessWidget {
  final List<ReportEntry> entries;

  const ScanTimeline({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 14, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            ScanTimelineTile(
              entry: entries[i],
              isFirst: i == 0,
              isLast: i == entries.length - 1,
            ),
        ],
      ),
    );
  }
}

class ScanTimelineTile extends StatelessWidget {
  final ReportEntry entry;
  final bool isFirst;
  final bool isLast;

  const ScanTimelineTile({
    super.key,
    required this.entry,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final at = entry.scannedAt;
    final scanned = entry.isScanned;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 70,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                scanned && at != null ? DateFormatter.time(at) : '--:--',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: scanned ? FontWeight.w700 : FontWeight.w500,
                  color: scanned ? AppColors.textPrimary : AppColors.textHint,
                  letterSpacing: scanned ? 0 : 1.5,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 20,
            child: _TimelineRail(scanned: scanned, isFirst: isFirst, isLast: isLast),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.checkpoint.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    scanned ? 'Scanned by ${entry.scannedBy ?? '-'}' : 'Not scanned yet',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Align(alignment: Alignment.topRight, child: StatusBadge(status: entry.status)),
        ],
      ),
    );
  }
}

/// Dot plus the connecting line above and below it.
class _TimelineRail extends StatelessWidget {
  final bool scanned;
  final bool isFirst;
  final bool isLast;

  const _TimelineRail({required this.scanned, required this.isFirst, required this.isLast});

  @override
  Widget build(BuildContext context) {
    const line = AppColors.border;
    return Column(
      children: [
        Container(width: 2, height: 4, color: isFirst ? Colors.transparent : line),
        scanned
            ? Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.successBg, width: 3),
                  boxShadow: const [BoxShadow(color: AppColors.scannedBorder, spreadRadius: 1)],
                ),
              )
            : Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.warning, width: 2.5),
                ),
              ),
        Expanded(
          child: Container(width: 2, color: isLast ? Colors.transparent : line),
        ),
      ],
    );
  }
}
