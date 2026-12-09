import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Square viewfinder: green corner brackets, a faint QR placeholder and a
/// glowing line that sweeps up and down. The camera preview goes in [child].
class ScannerFrame extends StatefulWidget {
  final double size;
  final Widget? child;
  final VoidCallback? onTap;

  const ScannerFrame({super.key, this.size = 260, this.child, this.onTap});

  @override
  State<ScannerFrame> createState() => _ScannerFrameState();
}

class _ScannerFrameState extends State<ScannerFrame> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final inset = size * 0.16;

    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(inset),
                child: widget.child ?? const CustomPaint(painter: _QrPlaceholderPainter()),
              ),
            ),
            const Positioned.fill(child: CustomPaint(painter: _CornerPainter())),
            AnimatedBuilder(
              animation: _c,
              builder: (_, _) {
                final t = Curves.easeInOut.transform(_c.value);
                final top = inset * 0.6 + (size - inset * 1.2) * t;
                return Positioned(
                  left: inset * 0.55,
                  right: inset * 0.55,
                  top: top - 1.5,
                  child: const _ScanLine(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanLine extends StatelessWidget {
  const _ScanLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        gradient: LinearGradient(colors: [
          AppColors.accent.withValues(alpha: 0.1),
          AppColors.accent,
          AppColors.accent.withValues(alpha: 0.1),
        ]),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.6),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final len = size.width * 0.18;
    const r = 18.0;
    const stroke = 4.0;
    final paint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    const h = stroke / 2;
    final w = size.width - h;
    final b = size.height - h;

    // Each corner: straight edge, rounded bend, straight edge.
    canvas.drawPath(
      Path()
        ..moveTo(h, h + len)
        ..lineTo(h, h + r)
        ..arcToPoint(const Offset(h + r, h), radius: const Radius.circular(r))
        ..lineTo(h + len, h),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w - len, h)
        ..lineTo(w - r, h)
        ..arcToPoint(Offset(w, h + r), radius: const Radius.circular(r))
        ..lineTo(w, h + len),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(h, b - len)
        ..lineTo(h, b - r)
        ..arcToPoint(Offset(h + r, b), radius: const Radius.circular(r), clockwise: false)
        ..lineTo(h + len, b),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w - len, b)
        ..lineTo(w - r, b)
        ..arcToPoint(Offset(w, b - r), radius: const Radius.circular(r), clockwise: false)
        ..lineTo(w, b - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Grey QR-like pattern shown while the camera is not wired up yet.
class _QrPlaceholderPainter extends CustomPainter {
  const _QrPlaceholderPainter();

  static const _grid = 17;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _grid;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.32);
    final rnd = math.Random(7);

    bool inFinder(int x, int y) =>
        (x < 5 && y < 5) || (x >= _grid - 5 && y < 5) || (x < 5 && y >= _grid - 5);

    // Finder squares in three corners.
    for (final o in [Offset.zero, Offset((_grid - 5) * cell, 0), Offset(0, (_grid - 5) * cell)]) {
      final outer = o & Size.square(cell * 5);
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(outer)
          ..addRect(outer.deflate(cell)),
        paint,
      );
      canvas.drawRect(outer.deflate(cell * 1.8), paint);
    }

    // Data modules.
    for (var y = 0; y < _grid; y++) {
      for (var x = 0; x < _grid; x++) {
        if (inFinder(x, y) || rnd.nextDouble() > 0.42) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell, cell).deflate(cell * 0.08),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
