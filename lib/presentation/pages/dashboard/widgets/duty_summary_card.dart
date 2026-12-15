import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../../data/models/duty_model.dart';

/// Navy card in the header: shift name, time, status and visit counts.
class DutySummaryCard extends StatelessWidget {
  final DutyModel duty;

  const DutySummaryCard({super.key, required this.duty});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = duty.progress;
    final start = duty.startsAt;
    final isToday = start != null && DateUtils.isSameDay(start, DateTime.now());
    final dayLabel = start == null
        ? ''
        : isToday
        ? l10n.today
        : DateFormatter.dayMonth(start, l10n);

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
          Row(
            children: [
              Expanded(
                child: Text(
                  isToday ? l10n.todaysDuty : l10n.nextDuty,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: context.tracking(0.8),
                    color: AppColors.textOnPrimaryMuted,
                  ),
                ),
              ),
              DutyStatusChip(status: duty.dutyStatus),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            duty.shiftName.isEmpty ? l10n.duty : duty.shiftName,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 15, color: AppColors.textOnPrimarySoft),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  [
                    dayLabel,
                    DateFormatter.timeRange(duty.startsAt, duty.endsAt),
                  ].where((e) => e.isNotEmpty).join(' · '),
                  style: const TextStyle(fontSize: 13, color: AppColors.textOnPrimarySoft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _MiniStat(label: l10n.onTime, value: p.completedOnTime, color: AppColors.accent),
              _MiniStat(label: l10n.late, value: p.completedLate, color: AppColors.warning),
              _MiniStat(label: l10n.missed, value: p.missed, color: const Color(0xFFF87171)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textOnPrimaryMuted)),
        ],
      ),
    );
  }
}

/// "On duty" / "Upcoming" / other status pill.
class DutyStatusChip extends StatelessWidget {
  final String status;

  const DutyStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      'on_duty' => (context.l10n.onDuty, AppColors.accent, AppColors.onAccent),
      'upcoming' => (context.l10n.upcoming, const Color(0xFFFBBF24), const Color(0xFF4A2F00)),
      '' => ('—', AppColors.primaryMuted, Colors.white),
      _ => (
        status.replaceAll('_', ' ').replaceFirstMapped(RegExp(r'^\w'), (m) => m[0]!.toUpperCase()),
        AppColors.primaryMuted,
        Colors.white,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
