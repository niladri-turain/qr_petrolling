import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// QR mark whose finder boxes and dots pop one after another in a loop,
/// the same motion as the animated logo on the login screen.
class AnimatedQrIcon extends StatefulWidget {
  final double size;
  final Color color;
  final Color highlight;

  const AnimatedQrIcon({
    super.key,
    this.size = 26,
    this.color = Colors.white,
    this.highlight = AppColors.accent,
  });

  @override
  State<AnimatedQrIcon> createState() => _AnimatedQrIconState();
}

class _AnimatedQrIconState extends State<AnimatedQrIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: _QrPainter(_c.value, widget.color, widget.highlight),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final double t;
  final Color color;
  final Color highlight;

  _QrPainter(this.t, this.color, this.highlight);

  // On a 24x24 grid: three finder boxes, then three data dots, in animation order.
  static const _boxes = [Offset(3, 3), Offset(14, 3), Offset(3, 14)];
  static const _dots = [Offset(15, 15), Offset(19.5, 19.5), Offset(15, 20)];

  double _pulse(int i) {
    final local = (t - i * 0.12) % 1.0;
    if (local > 0.3) return 0;
    return math.sin(local / 0.3 * math.pi);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);

    for (var i = 0; i < _boxes.length; i++) {
      final p = _pulse(i);
      final side = 7 * (1 - 0.3 * p);
      final c = _boxes[i] + const Offset(3.5, 3.5);
      final rect = Rect.fromCenter(center: c, width: side, height: side);
      final tint = Color.lerp(color, highlight, p)!;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        Paint()
          ..color = tint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      canvas.drawRect(
        Rect.fromCenter(center: c, width: side * 0.33, height: side * 0.33),
        Paint()..color = tint,
      );
    }

    for (var i = 0; i < _dots.length; i++) {
      final p = _pulse(i + _boxes.length);
      final side = 3.2 * (1 + 0.4 * p);
      canvas.drawRect(
        Rect.fromCenter(center: _dots[i] + const Offset(1.6, 1.6), width: side, height: side),
        Paint()..color = (i == 1 ? highlight : color).withValues(alpha: 1 - 0.6 * p),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.t != t;
}
