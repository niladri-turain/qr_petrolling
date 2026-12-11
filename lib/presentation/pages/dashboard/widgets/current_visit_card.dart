import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/models/duty_model.dart';
import '../../../widgets/animated_qr_icon.dart';

/// Current and upcoming checkpoints side by side (2-column grid).
class CheckpointGrid extends StatelessWidget {
  final VisitModel? current;

  /// When the current visit was scanned (shows the green check), else null.
  final DateTime? scannedAt;
  final VisitModel? upcoming;
  final DateTime now;
  final VoidCallback onScan;
  final String emptyText;

  const CheckpointGrid({
    super.key,
    this.current,
    this.scannedAt,
    this.upcoming,
    required this.now,
    required this.onScan,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    if (current == null && upcoming == null) {
      return _Cell(
        child: _Placeholder(icon: Icons.check_circle_outline_rounded, text: emptyText),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: current != null
                ? CurrentVisitCard(visit: current!, scannedAt: scannedAt, onScan: onScan)
                : const _Cell(
                    child: _Placeholder(
                      icon: Icons.hourglass_empty_rounded,
                      text: 'No checkpoint open right now',
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: upcoming != null
                ? UpcomingVisitCard(visit: upcoming!, now: now)
                : const _Cell(
                    child: _Placeholder(
                      icon: Icons.flag_outlined,
                      text: 'This is the last checkpoint',
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The checkpoint to scan now. Once scanned it shows a green check and
/// "Scanned · time" instead of the Scan button.
class CurrentVisitCard extends StatelessWidget {
  final VisitModel visit;
  final DateTime? scannedAt;
  final VoidCallback onScan;

  const CurrentVisitCard({super.key, required this.visit, this.scannedAt, required this.onScan});

  @override
  Widget build(BuildContext context) {
    final scanned = scannedAt != null;
    final grace = !scanned && visit.inGrace;
    final end = grace ? visit.closesAt : visit.windowEnd;

    return _Cell(
      borderColor: scanned
          ? AppColors.scannedBorder
          : grace
          ? AppColors.warning
          : AppColors.scannedBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TopRow(
            icon: Icons.qr_code_2_rounded,
            trailing: scanned
                ? const _CheckBadge()
                : _LiveBadge(color: grace ? AppColors.warning : AppColors.success),
          ),
          const SizedBox(height: 14),
          _Title(visit.checkpointName ?? 'Checkpoint'),
          if (visit.locationText != null) ...[
            const SizedBox(height: 3),
            Text(
              visit.locationText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 4),
          if (scanned)
            _Status('Scanned · ${DateFormatter.time(scannedAt!)}', AppColors.successText)
          else if (end != null)
            _Status(
              visit.windowStart == null
                  ? 'Ends ${DateFormatter.time(end)}'
                  : DateFormatter.compactRange(visit.windowStart!, end),
              grace ? AppColors.warningText : AppColors.successText,
            ),
          if (!scanned) ...[
            const Spacer(),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onScan,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedQrIcon(size: 26),
                    SizedBox(width: 8),
                    Flexible(child: Text('Scan now', maxLines: 1, overflow: TextOverflow.fade)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The next checkpoint: hidden until its window opens.
class UpcomingVisitCard extends StatelessWidget {
  final VisitModel visit;
  final DateTime now;

  const UpcomingVisitCard({super.key, required this.visit, required this.now});

  @override
  Widget build(BuildContext context) {
    final start = visit.windowStart;
    final revealed = !visit.hidden && visit.checkpointName != null;

    return _Cell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _TopRow(
            icon: Icons.lock_rounded,
            trailing: Icon(Icons.schedule_rounded, size: 20, color: AppColors.pendingRing),
          ),
          const SizedBox(height: 14),
          _Title(revealed ? visit.checkpointName! : 'Locked checkpoint'),
          const SizedBox(height: 4),
          if (start != null)
            _Status(
              visit.windowEnd == null
                  ? 'Opens ${DateFormatter.time(start)}'
                  : DateFormatter.compactRange(start, visit.windowEnd!),
              AppColors.textHint,
            ),
          const Spacer(),
          const SizedBox(height: 14),
          if (start != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.iconTileBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'in ${DateFormatter.countdown(start.difference(now))}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final Widget child;
  final Color borderColor;

  const _Cell({required this.child, this.borderColor = AppColors.border});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: child,
    );
  }
}

/// Icon tile on the left, status mark on the right.
class _TopRow extends StatelessWidget {
  final IconData icon;
  final Widget trailing;

  const _TopRow({required this.icon, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.iconTileBg,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 22, color: AppColors.textPrimary),
        ),
        const Spacer(),
        trailing,
      ],
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
      child: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
    );
  }
}

/// Softly pulsing dot: the window is open.
class _LiveBadge extends StatefulWidget {
  final Color color;

  const _LiveBadge({required this.color});

  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: Center(
        child: FadeTransition(
          opacity: Tween(begin: 0.35, end: 1.0).animate(_c),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  final String text;

  const _Title(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _Status extends StatelessWidget {
  final String text;
  final Color color;

  const _Status(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Placeholder({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 28, color: AppColors.textHint),
        const SizedBox(height: 8),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
