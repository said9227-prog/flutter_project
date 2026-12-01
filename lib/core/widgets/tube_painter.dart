import 'package:flutter/material.dart';

/// Flat 2D rendering of a collection tube. Used by the rack, the order-of-draw
/// cards and as the functional fallback when 3D rendering is unavailable.
class TubeIcon2D extends StatelessWidget {
  const TubeIcon2D({
    super.key,
    required this.cap,
    this.height = 72,
    this.bottle = false,
    this.slim = false,
    this.fillFraction = 0.55,
  });

  final Color cap;
  final double height;
  final bool bottle;
  final bool slim;
  final double fillFraction;

  @override
  Widget build(BuildContext context) {
    final aspect = bottle ? 0.62 : (slim ? 0.2 : 0.26);
    return SizedBox(
      width: height * aspect,
      height: height,
      child: CustomPaint(
        painter: _TubePainter(cap, bottle, fillFraction),
      ),
    );
  }
}

class _TubePainter extends CustomPainter {
  _TubePainter(this.cap, this.bottle, this.fill);

  final Color cap;
  final bool bottle;
  final double fill;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final capH = h * (bottle ? 0.14 : 0.18);
    final bodyTop = capH * 0.85;
    final bodyW = bottle ? w : w * 0.84;
    final left = (w - bodyW) / 2;

    final body = Path()
      ..moveTo(left, bodyTop)
      ..lineTo(left, h - bodyW / 2)
      ..arcToPoint(
        Offset(left + bodyW, h - bodyW / 2),
        radius: Radius.circular(bodyW / 2),
        clockwise: false,
      )
      ..lineTo(left + bodyW, bodyTop)
      ..close();

    canvas.drawPath(body, Paint()..color = Colors.white.withValues(alpha: 0.12));

    final fillTop = bodyTop + (h - bodyTop) * (1 - fill);
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(
      Rect.fromLTWH(left, fillTop, bodyW, h - fillTop),
      Paint()..color = const Color(0xFF7A0F1B).withValues(alpha: 0.85),
    );
    canvas.restore();

    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.55),
    );

    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left - w * 0.04, 0, bodyW + w * 0.08, capH),
      Radius.circular(capH * 0.35),
    );
    canvas.drawRRect(capRect, Paint()..color = cap);
    canvas.drawRRect(
      capRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.25),
    );
    canvas.drawRect(
      Rect.fromLTWH(left + bodyW * 0.14, bodyTop + h * 0.04, bodyW * 0.1, (h - bodyTop) * 0.5),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
  }

  @override
  bool shouldRepaint(covariant _TubePainter oldDelegate) =>
      oldDelegate.cap != cap || oldDelegate.bottle != bottle || oldDelegate.fill != fill;
}
