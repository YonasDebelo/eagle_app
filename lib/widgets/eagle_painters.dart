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
  const Beveled3DDonutPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 14;
    const strokeWidth = 26.0;

    // 3D Outer Drop Shadow
    canvas.drawCircle(
      center.translate(0, 5),
      radius,
      Paint()
        ..color = Colors.black54
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final segments = [
      {'pct': 0.30, 'color': const Color(0xFF00D2FF)},
      {'pct': 0.24, 'color': const Color(0xFFF59E0B)},
      {'pct': 0.16, 'color': const Color(0xFF65A30D)},
      {'pct': 0.30, 'color': const Color(0xFF9333EA)},
    ];

    double startAngle = -math.pi / 2;
    for (final seg in segments) {
      final sweep = (seg['pct'] as double) * 2 * math.pi;
      final baseColor = seg['color'] as Color;

      // Main 3D Segment
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep - 0.04,
        false,
        Paint()
          ..color = baseColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt,
      );

      // Glossy 3D Top Highlight Rim
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius + strokeWidth / 2 - 3),
        startAngle,
        sweep - 0.04,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );

      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
