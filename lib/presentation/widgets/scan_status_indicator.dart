import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Green tick when scanned, dashed empty circle when still pending.
class ScanStatusIndicator extends StatelessWidget {
  final bool scanned;
  final double size;

  const ScanStatusIndicator({super.key, required this.scanned, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: scanned
          ? Container(
              key: const ValueKey('scanned'),
              width: size,
              height: size,
              decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
              child: Icon(Icons.check_rounded, size: size * 0.6, color: Colors.white),
            )
          : SizedBox(
              key: const ValueKey('pending'),
              width: size,
              height: size,
              child: CustomPaint(painter: _DashedCirclePainter()),
            ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const dashes = 10;
    const gapFraction = 0.4;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..color = AppColors.pendingRing
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect.deflate(1), i * sweep, sweep * (1 - gapFraction), false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
