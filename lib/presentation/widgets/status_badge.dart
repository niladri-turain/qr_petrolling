import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/report_model.dart';

/// Small rounded label: On time (green), Late (red), Pending (amber).
class StatusBadge extends StatelessWidget {
  final ScanStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      ScanStatus.onTime => ('On time', AppColors.successBg, AppColors.successText),
      ScanStatus.late => ('Late', AppColors.errorBg, AppColors.error),
      ScanStatus.pending => ('Pending', AppColors.warningBg, AppColors.warningText),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
