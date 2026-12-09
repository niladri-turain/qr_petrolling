import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/task_model.dart';

/// "One Time Visitor" (green) or "Multiple Time Visitor" (amber) pill.
class VisitTypeChip extends StatelessWidget {
  final VisitType type;

  const VisitTypeChip({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isOneTime = type == VisitType.oneTime;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isOneTime ? AppColors.accent : const Color(0xFFFBBF24),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isOneTime ? AppStrings.oneTimeVisitor : AppStrings.multipleTimeVisitor,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isOneTime ? AppColors.onAccent : const Color(0xFF4A2C02),
        ),
      ),
    );
  }
}
