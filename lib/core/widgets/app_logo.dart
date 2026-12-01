import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Vector logo of AL-AWNI LAB (drop + cross on a gradient tile).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final tile = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(w * 0.28),
    );
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.blue, AppColors.cyan],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRRect(tile, paint);

    final drop = Path()
      ..moveTo(w * 0.5, h * 0.17)
      ..cubicTo(w * 0.84, h * 0.46, w * 0.80, h * 0.82, w * 0.5, h * 0.84)
      ..cubicTo(w * 0.20, h * 0.82, w * 0.16, h * 0.46, w * 0.5, h * 0.17)
      ..close();
    canvas.drawPath(drop, Paint()..color = Colors.white.withValues(alpha: 0.96));

    final cross = Paint()..color = AppColors.blue;
    final cx = w * 0.5;
    final cy = h * 0.58;
    final arm = w * 0.14;
    final thick = w * 0.06;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: arm * 2, height: thick),
        Radius.circular(thick / 2),
      ),
      cross,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: thick, height: arm * 2),
        Radius.circular(thick / 2),
      ),
      cross,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
