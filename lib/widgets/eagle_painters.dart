import 'dart:math' as math;
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
/// CUSTOM PAINTER 1: Mountain Sunrise Horizon + Cliff Ledge
// ─────────────────────────────────────────────────────────────────────────────
class SunsetMountainScenePainter extends CustomPainter {
  const SunsetMountainScenePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Sky Gradient
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0E1442),
            Color(0xFF3B1D6E),
            Color(0xFF9A3412),
            Color(0xFFF59E0B),
          ],
          stops: [0.0, 0.45, 0.80, 1.0],
        ).createShader(rect),
    );

    // Glowing Sun Disk near Horizon
    final sunCenter = Offset(size.width * 0.34, size.height * 0.78);
    canvas.drawCircle(
      sunCenter,
      68,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFFBEB),
            const Color(0xFFFBBF24).withValues(alpha: 0.7),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: 68)),
    );
    canvas.drawCircle(sunCenter, 14, Paint()..color = const Color(0xFFFFFBEB));

    // Distant Mountains
    final mtnBack = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.65)
      ..lineTo(size.width * 0.18, size.height * 0.52)
      ..lineTo(size.width * 0.33, size.height * 0.82)
      ..lineTo(size.width * 0.52, size.height * 0.54)
      ..lineTo(size.width * 0.68, size.height * 0.74)
      ..lineTo(size.width * 0.85, size.height * 0.48)
      ..lineTo(size.width, size.height * 0.65)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      mtnBack,
      Paint()..color = const Color(0xFF1E1B4B).withValues(alpha: 0.85),
    );

    // Left Cliff Ledge for the Crystal Eagle Pedestal
    final cliff = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.25)
      ..lineTo(size.width * 0.08, size.height * 0.28)
      ..lineTo(size.width * 0.11, size.height * 0.75)
      ..lineTo(size.width * 0.23, size.height * 0.82)
      ..lineTo(size.width * 0.25, size.height)
      ..close();
    canvas.drawPath(cliff, Paint()..color = const Color(0xFF17153B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
/// CUSTOM PAINTER 2: Clean Neon-Cyan Crystal Crest (geometric diamond shape)
// ─────────────────────────────────────────────────────────────────────────────
class CrystalEaglePainter extends CustomPainter {
  const CrystalEaglePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final path = Path()
      ..moveTo(cx, cy - 6)
      ..lineTo(cx - 24, cy - 22)
      ..lineTo(cx - 18, cy + 2)
      ..lineTo(cx, cy + 18)
      ..lineTo(cx + 18, cy + 2)
      ..lineTo(cx + 24, cy - 22)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF00F0FF).withValues(alpha: 0.35)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF67E8F9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
/// CUSTOM PAINTER 3: Majestic Soaring Bald Eagle (3/4 flight view)
// ─────────────────────────────────────────────────────────────────────────────
class SoaringEaglePainter extends CustomPainter {
  const SoaringEaglePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '🦅',
        style: TextStyle(
          fontSize: 46,
          shadows: [
            Shadow(color: Colors.black54, blurRadius: 12),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    // Shifts the eagle up and right so it floats in the purple sky above the sun
    final offset = Offset(
      (size.width - textPainter.width) / 2 + 22,
      (size.height - textPainter.height) / 2 - 42,
    );
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
/// CUSTOM PAINTER 4: 3D Beveled Glossy Donut Chart
// ─────────────────────────────────────────────────────────────────────────────
class Beveled3DDonutPainter extends CustomPainter {
  final double understanding;
  final double retrieving;
  final double application;
  final double consistency;
  final bool isLight;

  const Beveled3DDonutPainter({
    this.understanding = 0,
    this.retrieving = 0,
    this.application = 0,
    this.consistency = 0,
    this.isLight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 14;
    const strokeWidth = 26.0;

    // Subtle 360° Track Ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = isLight
            ? Colors.black.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.09)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    const double quadrantStep = math.pi / 2;
    const double quadrantGap = 0.10;
    const double maxSweep = quadrantStep - quadrantGap;

    final segments = [
      {'score': understanding, 'color': const Color(0xFF00D2FF)},
      {'score': retrieving, 'color': const Color(0xFF9333EA)},
      {'score': application, 'color': const Color(0xFFF59E0B)},
      {'score': consistency, 'color': const Color(0xFF22C55E)},
    ];

    double startAngle = -math.pi / 2 + quadrantGap / 2;
    for (final seg in segments) {
      final score = (seg['score'] as double).clamp(0.0, 100.0);
      final sweep = maxSweep * (score / 100.0);
      final baseColor = seg['color'] as Color;

      if (sweep > 0.01) {
        // Soft 3D drop shadow under active arc
        canvas.drawArc(
          Rect.fromCircle(center: center.translate(0, 4), radius: radius),
          startAngle,
          sweep,
          false,
          Paint()
            ..color = Colors.black.withValues(alpha: isLight ? 0.18 : 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..strokeCap = StrokeCap.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );

        // Main 3D Segment
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          sweep,
          false,
          Paint()
            ..color = baseColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..strokeCap = StrokeCap.round,
        );

        // Glossy 3D Top Highlight Rim
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius + strokeWidth / 2 - 4),
          startAngle,
          sweep,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: isLight ? 0.35 : 0.28)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round,
        );
      }

      startAngle += quadrantStep;
    }
  }

  @override
  bool shouldRepaint(covariant Beveled3DDonutPainter oldDelegate) {
    return oldDelegate.understanding != understanding ||
        oldDelegate.retrieving != retrieving ||
        oldDelegate.application != application ||
        oldDelegate.consistency != consistency ||
        oldDelegate.isLight != isLight;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
/// CUSTOM PAINTER 5: 3D Purple Bullseye Target with Arrow
// ─────────────────────────────────────────────────────────────────────────────
class Target3DPainter extends CustomPainter {
  const Target3DPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 4;

    final colors = [
      const Color(0xFF7C3AED),
      const Color(0xFFC4B5FD),
      const Color(0xFF6D28D9),
      const Color(0xFF00F0FF),
    ];
    final radii = [r, r * 0.72, r * 0.45, r * 0.20];

    for (int i = 0; i < colors.length; i++) {
      canvas.drawCircle(center, radii[i], Paint()..color = colors[i]);
    }

    // Arrow Shaft hitting bullseye
    canvas.drawLine(
      center,
      Offset(size.width * 0.88, size.height * 0.14),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
