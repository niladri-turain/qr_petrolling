// Draws the app icon PNGs into assets/icon/ (same shield + QR mark as AppLogo).
// Run:  flutter test tool/generate_app_icon_test.dart
// then: dart run flutter_launcher_icons
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _navy = Color(0xFF0B1F3A);
const _navyLight = Color(0xFF17396A);
const _green = Color(0xFF34D399);

/// Shield with QR boxes on a 64x64 grid, drawn at [scale] around [center].
void _paintMark(Canvas canvas, Offset center, double size) {
  canvas.save();
  canvas.translate(center.dx - size / 2, center.dy - size / 2);
  canvas.scale(size / 64);

  final shield = Path()
    ..moveTo(32, 4)
    ..lineTo(55, 12)
    ..lineTo(55, 30)
    ..cubicTo(55, 45, 45, 55, 32, 60)
    ..cubicTo(19, 55, 9, 45, 9, 30)
    ..lineTo(9, 12)
    ..close();
  canvas.drawPath(shield, Paint()..color = _green.withValues(alpha: 0.10));
  canvas.drawPath(
    shield,
    Paint()
      ..color = _green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeJoin = StrokeJoin.round,
  );

  // Three finder boxes with a solid centre.
  final white = Paint()..color = Colors.white;
  for (final o in const [Offset(19.5, 18.5), Offset(33.5, 18.5), Offset(19.5, 32.5)]) {
    final r = Rect.fromLTWH(o.dx, o.dy, 11, 11);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r.deflate(1.4), const Radius.circular(2)),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: r.center, width: 3.6, height: 3.6),
          const Radius.circular(0.8)),
      white,
    );
  }

  // Data dots.
  final green = Paint()..color = _green;
  for (final (o, p) in [
    (const Offset(34, 33), green),
    (const Offset(39.5, 33), white),
    (const Offset(36.8, 37.6), white),
    (const Offset(34, 42.2), white),
    (const Offset(39.5, 42.2), green),
  ]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(o.dx, o.dy, 4, 4), const Radius.circular(0.8)),
      p,
    );
  }
  canvas.restore();
}

Future<void> _save(String path, int px, void Function(Canvas, Size) paint) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  paint(canvas, Size.square(px.toDouble()));
  final img = await rec.endRecording().toImage(px, px);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  test('generate app icons', () async {
    const px = 1024;
    // Full icon (iOS + legacy Android): navy gradient square, mark centred.
    await _save('assets/icon/app_icon.png', px, (c, s) {
      final rect = Offset.zero & s;
      c.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_navyLight, _navy],
          ).createShader(rect),
      );
      // Soft green glow behind the shield.
      c.drawCircle(
        s.center(Offset.zero),
        s.width * 0.36,
        Paint()
          ..shader = RadialGradient(
            colors: [_green.withValues(alpha: 0.18), _green.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: s.center(Offset.zero), radius: s.width * 0.36)),
      );
      _paintMark(c, s.center(const Offset(0, 6)), s.width * 0.74);
    });
    // Android adaptive foreground: transparent, mark inside the safe zone.
    await _save('assets/icon/app_icon_foreground.png', px, (c, s) {
      _paintMark(c, s.center(const Offset(0, 4)), s.width * 0.8); // launcher adds a 16% inset
    });
  });
}
