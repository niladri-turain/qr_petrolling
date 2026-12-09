import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Brand logo: a shield with a QR mark, inside a rounded navy tile.
///
/// With [animated] = true the QR boxes pop one after another in a loop
/// (each box shrinks a little, then grows back and briefly turns green).
class AppLogo extends StatefulWidget {
  final double size;
  final bool animated;

  const AppLogo({super.key, this.size = 112, this.animated = false});

  @override
  State<AppLogo> createState() => _AppLogoState();
}

class _AppLogoState extends State<AppLogo> with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(covariant AppLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animated != widget.animated) _syncController();
  }

  void _syncController() {
    if (widget.animated && _c == null) {
      _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))
        ..repeat();
    } else if (!widget.animated && _c != null) {
      _c!.dispose();
      _c = null;
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final painterSize = Size.square(size * 0.6);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(size * 0.29),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      alignment: Alignment.center,
      child: _c == null
          ? CustomPaint(size: painterSize, painter: _ShieldQrPainter(null))
          : AnimatedBuilder(
              animation: _c!,
              builder: (_, _) =>
                  CustomPaint(size: painterSize, painter: _ShieldQrPainter(_c!.value)),
            ),
    );
  }
}

class _ShieldQrPainter extends CustomPainter {
  /// Animation progress 0..1, or null for the static logo.
  final double? t;

  _ShieldQrPainter(this.t);

  // QR finder boxes and small dots, on a 64x64 grid, in the order they animate.
  static const _boxes = [Offset(21, 20), Offset(34, 20), Offset(21, 33)];
  static const _dots = [Offset(35, 34), Offset(40, 39), Offset(35, 41)];

  /// 0 (rest) .. 1 (peak) pulse for item [i], each item a bit later than the last.
  double _pulse(int i) {
    if (t == null) return 0;
    // Each item is active for 30% of the loop, starting 12% after the previous one.
    final local = (t! - i * 0.12) % 1.0;
    if (local > 0.3) return 0;
    return math.sin(local / 0.3 * math.pi);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64;
    canvas.scale(s);

    final shield = Path()
      ..moveTo(32, 4)
      ..lineTo(55, 12)
      ..lineTo(55, 30)
      ..cubicTo(55, 45, 45, 55, 32, 60)
      ..cubicTo(19, 55, 9, 45, 9, 30)
      ..lineTo(9, 12)
      ..close();
    canvas.drawPath(
      shield,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );

    // Finder boxes: shrink to 70% then grow back, tinting green at the peak.
    for (var i = 0; i < _boxes.length; i++) {
      final p = _pulse(i);
      final scale = 1 - 0.3 * p;
      final rect = Rect.fromCenter(
        center: _boxes[i] + const Offset(4.5, 4.5),
        width: 9 * scale,
        height: 9 * scale,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        Paint()
          ..color = Color.lerp(Colors.white, AppColors.accent, p)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }

    // Small data dots: blink in after the boxes.
    for (var i = 0; i < _dots.length; i++) {
      final p = _pulse(i + _boxes.length);
      final base = i == 2 ? Colors.white : AppColors.accent;
      final color = t == null ? base : base.withValues(alpha: 1 - 0.75 * p);
      final scale = 1 + 0.4 * p;
      canvas.drawRect(
        Rect.fromCenter(
          center: _dots[i] + const Offset(1.75, 1.75),
          width: 3.5 * scale,
          height: 3.5 * scale,
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ShieldQrPainter oldDelegate) => oldDelegate.t != t;
}
