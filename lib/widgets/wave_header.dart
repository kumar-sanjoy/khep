import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WaveHeader extends StatelessWidget {
  final Widget child;
  final double bottomRadius;
  final double? contentHeight;
  final AlignmentGeometry alignment;

  const WaveHeader({
    super.key,
    required this.child,
    this.bottomRadius = 0,
    this.contentHeight,
    this.alignment = Alignment.centerLeft,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(bottomRadius),
      ),
      child: CustomPaint(
        painter: _NavyWavePainter(),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 12,
            left: 20,
            right: 20,
            bottom: 22,
          ),
          child: contentHeight == null
              ? child
              : SizedBox(
                  height: contentHeight,
                  width: double.infinity,
                  child: Align(
                    alignment: alignment,
                    child: child,
                  ),
                ),
        ),
      ),
    );
  }
}

class _NavyWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.navyDark, AppColors.navyMid],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), basePaint);

    final wave1 = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.45,
        size.width * 0.65,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.65,
        size.width,
        size.height * 0.45,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      wave1,
      Paint()..color = AppColors.navyLight.withValues(alpha: 0.32),
    );

    final wave2 = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.62,
        size.width * 0.72,
        size.height * 0.8,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.88,
        size.width,
        size.height * 0.72,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      wave2,
      Paint()..color = Colors.white.withValues(alpha: 0.05),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
