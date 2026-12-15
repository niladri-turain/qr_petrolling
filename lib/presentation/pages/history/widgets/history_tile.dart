import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../../data/models/scan_history_model.dart';

/// One scan in the history list: checkpoint, location, time and result.
class HistoryTile extends StatelessWidget {
  final ScanHistoryModel scan;

  const HistoryTile({super.key, required this.scan});

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, IconData icon, String label) = !scan.accepted
        ? (AppColors.error, AppColors.errorBg, Icons.close_rounded, context.l10n.missed)
        : scan.late
        ? (AppColors.warningText, AppColors.warningBg, Icons.schedule_rounded, context.l10n.late)
        : (AppColors.successText, AppColors.successBg, Icons.check_rounded, context.l10n.onTime);
    final at = scan.receivedAt;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, color: fg, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        scan.checkpointName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
                      child: Text(
                        label,
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg),
                      ),
                    ),
                  ],
                ),
                if (scan.location != null) ...[
                  const SizedBox(height: 5),
                  _Meta(icon: Icons.location_on_outlined, text: scan.location!),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (at != null)
                      Flexible(
                        child: _Meta(icon: Icons.access_time_rounded, text: DateFormatter.time(at)),
                      ),
                    if (scan.checkpointCode != null) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.iconTileBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          scan.checkpointCode!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1.5),
          child: Icon(icon, size: 15, color: AppColors.textHint),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
