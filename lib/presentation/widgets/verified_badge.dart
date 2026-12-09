import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Green "Verified" pill that springs in from the right when [visible]
/// becomes true and fades out when it turns false.
class VerifiedBadge extends StatelessWidget {
  final bool visible;
  final String label;

  const VerifiedBadge({super.key, required this.visible, this.label = 'Verified'});

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 450);

    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0.6, 0),
      duration: duration,
      curve: visible ? Curves.easeOutBack : Curves.easeIn,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 250),
        child: AnimatedScale(
          scale: visible ? 1 : 0.6,
          duration: duration,
          curve: visible ? Curves.elasticOut : Curves.easeIn,
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 5, 10, 5),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppColors.onAccent,
                    shape: BoxShape.circle,
                  ),
                  child: _DrawnCheck(play: visible),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Check mark that draws itself stroke by stroke.
class _DrawnCheck extends StatelessWidget {
  final bool play;

  const _DrawnCheck({required this.play});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: play ? 1 : 0),
      duration: Duration(milliseconds: play ? 400 : 1),
      curve: Curves.easeOut,
      builder: (_, t, _) => CustomPaint(painter: _CheckPainter(t)),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double t;

  _CheckPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final w = size.width;
    final path = Path()
      ..moveTo(w * 0.28, w * 0.52)
      ..lineTo(w * 0.44, w * 0.67)
      ..lineTo(w * 0.73, w * 0.36);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * t),
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) => old.t != t;
}
