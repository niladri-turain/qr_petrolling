import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../../data/models/duty_model.dart';
import '../../../widgets/animated_qr_icon.dart';
import '../../../widgets/countdown_text.dart';

/// Current and upcoming checkpoints side by side (2-column grid).
class CheckpointGrid extends StatelessWidget {
  final VisitModel? current;

  /// When the current visit was scanned (shows the green check), else null.
  final DateTime? scannedAt;
  final VisitModel? upcoming;
  final DateTime now;
  final VoidCallback onScan;
  final String emptyText;

  /// Device -> server clock correction for the live timers.
  final Duration clockOffset;

  /// A timer reached zero (refresh to unlock the next checkpoint).
  final VoidCallback? onTimerDone;

  const CheckpointGrid({
    super.key,
    this.current,
    this.scannedAt,
    this.upcoming,
    required this.now,
    required this.onScan,
    required this.emptyText,
    this.clockOffset = Duration.zero,
    this.onTimerDone,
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
                ? CurrentVisitCard(visit: current!, scannedAt: scannedAt, onScan: onScan, now: now)
                : _Cell(
                    child: _Placeholder(
                      icon: Icons.hourglass_empty_rounded,
                      text: context.l10n.noCheckpointOpen,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: upcoming != null
                ? UpcomingVisitCard(
                    visit: upcoming!,
                    now: now,
                    clockOffset: clockOffset,
                    onTimerDone: onTimerDone,
                  )
                : _Cell(
                    child: _Placeholder(
                      icon: Icons.flag_outlined,
                      text: context.l10n.lastCheckpoint,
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

  final DateTime? now;

  const CurrentVisitCard({
    super.key,
    required this.visit,
    this.scannedAt,
    required this.onScan,
    this.now,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scanned = scannedAt != null;
    final we = visit.windowEnd;
    final pastEnd = now != null && we != null && now!.isAfter(we);
    final grace = !scanned && (visit.inGrace || pastEnd);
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
          _Title(visit.checkpointName ?? l10n.checkpoint),
          if (visit.locationText != null) ...[
            const SizedBox(height: 3),
            Text(
              visit.locationText!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 4),
          if (scanned)
            _Status(l10n.scannedTime(DateFormatter.time(scannedAt!)), AppColors.successText)
          else if (grace && end != null) ...[
            _Status(l10n.graceTime, AppColors.warningText),
            const SizedBox(height: 2),
            Text(
              l10n.scanBefore(DateFormatter.time(end)),
              style: const TextStyle(fontSize: 12.5, color: AppColors.warningText),
            ),
          ] else if (end != null)
            _Status(
              visit.windowStart == null
                  ? l10n.endsAt(DateFormatter.time(end))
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AnimatedQrIcon(size: 26),
                    const SizedBox(width: 8),
                    Flexible(child: Text(l10n.scanNow, maxLines: 1, overflow: TextOverflow.fade)),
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

/// The next checkpoint: hidden until its window opens. A swinging lock in
/// the middle and a live timer counting down to the unlock.
class UpcomingVisitCard extends StatelessWidget {
  final VisitModel visit;
  final DateTime now;
  final Duration clockOffset;
  final VoidCallback? onTimerDone;

  const UpcomingVisitCard({
    super.key,
    required this.visit,
    required this.now,
    this.clockOffset = Duration.zero,
    this.onTimerDone,
  });

  @override
  Widget build(BuildContext context) {
    final start = visit.windowStart;
    final revealed = !visit.hidden && visit.checkpointName != null;

    return _Cell(
      child: Column(
        children: [
          const SizedBox(height: 4),
          const AnimatedLock(),
          const SizedBox(height: 12),
          Text(
            revealed ? visit.checkpointName! : context.l10n.lockedCheckpoint,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (start != null) ...[
            const SizedBox(height: 4),
            Text(
              visit.windowEnd == null
                  ? context.l10n.opensAt(DateFormatter.time(start))
                  : DateFormatter.compactRange(start, visit.windowEnd!),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textHint,
              ),
            ),
          ],
          const Spacer(),
          const SizedBox(height: 14),
          if (start != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.iconTileBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: CountdownText(
                target: start,
                clockOffset: clockOffset,
                message: context.l10n.unlocksIn,
                onDone: onTimerDone,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                timeStyle: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Lock that gently swings, with soft rings rippling out behind it.
class AnimatedLock extends StatefulWidget {
  final double size;

  const AnimatedLock({super.key, this.size = 76});

  @override
  State<AnimatedLock> createState() => _AnimatedLockState();
}

class _AnimatedLockState extends State<AnimatedLock> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final core = size * 0.68;
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final t = _c.value;
            // Two rings, half a cycle apart, growing and fading out.
            Widget ring(double phase) {
              final p = (t + phase) % 1.0;
              return Container(
                width: core + (size - core) * p,
                height: core + (size - core) * p,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.pendingRing.withValues(alpha: (1 - p) * 0.7),
                    width: 2,
                  ),
                ),
              );
            }

            // Swing during the first 40% of the loop, then rest.
            final swing = t < 0.4 ? math.sin(t / 0.4 * math.pi * 3) * (1 - t / 0.4) * 0.22 : 0.0;
            return Stack(
              alignment: Alignment.center,
              children: [
                ring(0),
                ring(0.5),
                Container(
                  width: core,
                  height: core,
                  decoration: const BoxDecoration(
                    color: AppColors.iconTileBg,
                    shape: BoxShape.circle,
                  ),
                  child: Transform.rotate(
                    angle: swing,
                    alignment: const Alignment(0, -0.6),
                    child: Icon(Icons.lock_rounded, size: core * 0.5, color: AppColors.primary),
                  ),
                ),
              ],
            );
          },
        ),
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
