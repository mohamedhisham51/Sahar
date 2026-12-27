import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class NightIllustration extends StatelessWidget {
  const NightIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 156,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFF4C97A).withValues(alpha: 0.14),
        ),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF111936),
            Color(0xFF1B2446),
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: const CustomPaint(
          painter: _NightSkyPainter(),
        ),
      ),
    );
  }
}

class _NightSkyPainter extends CustomPainter {
  const _NightSkyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final moonCenter = Offset(size.width * 0.5, size.height * 0.43);

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFF4C97A).withValues(alpha: 0.24),
          const Color(0xFFF4C97A).withValues(alpha: 0.06),
          const Color(0xFFF4C97A).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: 74));
    canvas.drawCircle(moonCenter, 74, glowPaint);

    final moonOuter = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: 26));
    final moonCut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(moonCenter.dx - 10, moonCenter.dy - 6),
          radius: 22,
        ),
      );
    final crescent = Path.combine(
      PathOperation.difference,
      moonOuter,
      moonCut,
    );
    canvas.drawPath(
      crescent,
      Paint()..color = const Color(0xFFF6D48B),
    );

    const stars = [
      (0.14, 0.24, 1.8, 0.75),
      (0.24, 0.46, 1.2, 0.45),
      (0.32, 0.20, 1.5, 0.65),
      (0.68, 0.22, 1.9, 0.80),
      (0.76, 0.42, 1.3, 0.50),
      (0.86, 0.28, 1.6, 0.70),
      (0.41, 0.16, 1.0, 0.40),
      (0.60, 0.14, 1.1, 0.45),
      (0.19, 0.64, 1.1, 0.35),
      (0.82, 0.60, 1.2, 0.35),
    ];

    for (final (fx, fy, radius, alpha) in stars) {
      final starCenter = Offset(size.width * fx, size.height * fy);
      final paint = Paint()
        ..color = const Color(0xFFF5EFE6).withValues(alpha: alpha);
      canvas.drawCircle(starCenter, radius, paint);
    }

    _drawSparkle(
      canvas,
      Offset(size.width * 0.27, size.height * 0.30),
      5.0,
      const Color(0xFFF4C97A).withValues(alpha: 0.7),
    );
    _drawSparkle(
      canvas,
      Offset(size.width * 0.73, size.height * 0.32),
      4.5,
      const Color(0xFFF4C97A).withValues(alpha: 0.65),
    );

    final farHill = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.79)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.64,
        size.width * 0.56,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * 0.90,
        size.width,
        size.height * 0.74,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      farHill,
      Paint()..color = const Color(0xFF131B36).withValues(alpha: 0.9),
    );

    final nearHill = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.86)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.94,
        size.width * 0.50,
        size.height * 0.84,
      )
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height * 0.75,
        size.width,
        size.height * 0.87,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      nearHill,
      Paint()..color = const Color(0xFF0E1428),
    );
  }

  void _drawSparkle(Canvas canvas, Offset center, double size, Color color) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final radius = i.isEven ? size : size * 0.3;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
