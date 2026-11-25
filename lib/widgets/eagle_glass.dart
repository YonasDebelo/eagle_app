import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../config/access_policy.dart';

/// Harmonized Midnight Navy, Cyan & Metallic Gold palette for EAGLE's
/// 60 FPS layered glassmorphism system.
class EagleGlassColors {
  EagleGlassColors._();

  static const Color baseMidnightIndigo = Color(0xFF070B1E);
  static const Color surfaceTop = Color(0xFF1A2254);
  static const Color surfaceBottom = Color(0xFF0F1438);
  static const Color cyan = Color(0xFF00F0FF);
  static const Color royalPurple = Color(0xFF7C3AED);
  static const Color purpleGlow = Color(0xFFA855F7);
  static const Color gold = Color(0xFFF59E0B);
  static const Color goldBright = Color(0xFFFBBF24);
  static const Color goldSoft = Color(0xFFFDE68A);
}

class _EagleAmbientScope extends InheritedWidget {
  const _EagleAmbientScope({required super.child});

  @override
  bool updateShouldNotify(covariant _EagleAmbientScope oldWidget) => false;
}

/// Deep midnight-indigo base (`#070B1E`) with 3 stationary, GPU-cheap radial
/// light orbs wrapped in [RepaintBoundary] behind any screen's [Scaffold].
///
/// Automatically avoids redundant overdraw if an ancestor [EagleAmbientBackground]
/// is already active in the widget tree (e.g., course tabs inside `MainShell`).
class EagleAmbientBackground extends StatelessWidget {
  final Widget child;

  const EagleAmbientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final hasAncestor =
        context.dependOnInheritedWidgetOfExactType<_EagleAmbientScope>() != null;
    if (hasAncestor) {
      return child;
    }

    return _EagleAmbientScope(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: EagleGlassColors.baseMidnightIndigo,
            ),
          ),
          RepaintBoundary(
            child: IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Top-right soft cyan orb
                  Positioned(
                    top: -90,
                    right: -70,
                    width: 320,
                    height: 320,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            EagleGlassColors.cyan.withValues(alpha: 0.17),
                            EagleGlassColors.cyan.withValues(alpha: 0.05),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Center-left royal purple orb
                  Positioned(
                    top: 180,
                    left: -110,
                    width: 340,
                    height: 340,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            EagleGlassColors.royalPurple.withValues(alpha: 0.22),
                            EagleGlassColors.purpleGlow.withValues(alpha: 0.07),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Bottom-right subtle warm gold orb
                  Positioned(
                    bottom: -95,
                    right: -65,
                    width: 300,
                    height: 300,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            EagleGlassColors.gold.withValues(alpha: 0.14),
                            EagleGlassColors.goldBright.withValues(alpha: 0.04),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Paints a 1px specular light-catching rim that gleams on the top-left edge
/// and fades cleanly toward the bottom-right corner.
class _SpecularBorderPainter extends CustomPainter {
  final double radius;
  final double strokeWidth;
  final Color topLeftColor;
  final Color bottomRightColor;

  const _SpecularBorderPainter({
    required this.radius,
    required this.strokeWidth,
    required this.topLeftColor,
    required this.bottomRightColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          topLeftColor,
          Color.lerp(topLeftColor, bottomRightColor, 0.55)!,
          bottomRightColor,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _SpecularBorderPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.topLeftColor != topLeftColor ||
        oldDelegate.bottomRightColor != bottomRightColor;
  }
}

/// 60 FPS translucent frosted glass card for scrolling lists and dashboards.
///
/// Intentionally avoids [BackdropFilter] inside scrollables while preserving
/// layered translucent depth, a 1px specular rim, and subtle elevation shadow.
class EagleGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double borderWidth;
  final Color? accentColor;
  final Color? topColor;
  final Color? bottomColor;
  final BoxConstraints? constraints;
  final VoidCallback? onTap;

  const EagleGlassCard({
    super.key,
    required this.child,
    this.margin,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.borderWidth = 1.0,
    this.accentColor,
    this.topColor,
    this.bottomColor,
    this.constraints,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final topLeftRim = accentColor != null
        ? accentColor!.withValues(alpha: 0.48)
        : Colors.white.withValues(alpha: 0.22);
    final bottomRightRim = accentColor != null
        ? accentColor!.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.05);

    final Widget content = Padding(padding: padding, child: child);

    return Container(
      margin: margin,
      constraints: constraints,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            topColor ?? EagleGlassColors.surfaceTop.withValues(alpha: 0.74),
            bottomColor ?? EagleGlassColors.surfaceBottom.withValues(alpha: 0.84),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.36),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          if (accentColor != null)
            BoxShadow(
              color: accentColor!.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: _SpecularBorderPainter(
          radius: borderRadius,
          strokeWidth: borderWidth,
          topLeftColor: topLeftRim,
          bottomRightColor: bottomRightRim,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: onTap != null
              ? InkWell(onTap: onTap, borderRadius: radius, child: content)
              : content,
        ),
      ),
    );
  }
}

/// True frosted-glass overlay container with [BackdropFilter] (`sigmaX: 12, sigmaY: 12`).
///
/// Reserved strictly for fixed non-scrolling overlays (dialogs, bottom sheets,
/// and the fixed bottom navigation bar).
class EagleGlassModal extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final Color accentColor;
  final double blurSigma;

  const EagleGlassModal({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding = const EdgeInsets.all(20),
    this.accentColor = EagleGlassColors.cyan,
    this.blurSigma = 12,
  });

  @override
  Widget build(BuildContext context) {
    final topLeftRadius = borderRadius.topLeft.x;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                EagleGlassColors.surfaceTop.withValues(alpha: 0.80),
                EagleGlassColors.surfaceBottom.withValues(alpha: 0.90),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: CustomPaint(
            foregroundPainter: _SpecularBorderPainter(
              radius: topLeftRadius,
              strokeWidth: 1.1,
              topLeftColor: accentColor.withValues(alpha: 0.55),
              bottomRightColor: Colors.white.withValues(alpha: 0.08),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fixed frosted bottom navigation wrapper using [BackdropFilter] blur.
class EagleGlassBottomNavBar extends StatelessWidget {
  final Widget child;
  final double height;

  const EagleGlassBottomNavBar({
    super.key,
    required this.child,
    this.height = 78,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                EagleGlassColors.surfaceTop.withValues(alpha: 0.72),
                const Color(0xFF080C24).withValues(alpha: 0.88),
              ],
            ),
            border: Border(
              top: BorderSide(
                color: EagleGlassColors.cyan.withValues(alpha: 0.28),
                width: 1.0,
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Shared frosted-glass Semester Pass unlock modal across all 11 courses.
void showEagleSemesterPassDialog(
  BuildContext context, {
  required VoidCallback onUnlockPremium,
  Color accentColor = EagleGlassColors.goldBright,
  Color buttonForegroundColor = Colors.black,
}) {
  showDialog<void>(
    context: context,
    builder: (dialogCtx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: EagleGlassModal(
          accentColor: accentColor,
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '🦅 Unlock Full EAGLE Semester Pass',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                AccessPolicy.premiumModalCopy,
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 14),
              const Text('💳 Semester Fee: 150 ETB (One-Time)',
                  style: TextStyle(color: Colors.white, fontSize: 13)),
              const SizedBox(height: 4),
              const Text('📱 Telebirr / CBE Birr Ref: EAGLE-HU-8492',
                  style: TextStyle(color: Colors.white, fontSize: 13)),
              const SizedBox(height: 4),
              const Text('🔒 Bound to Device Hardware ID (Offline-Ready)',
                  style: TextStyle(color: Colors.white, fontSize: 13)),
              const SizedBox(height: 4),
              const Text('✈️ ${AccessPolicy.vipTelegramInfoText}',
                  style: TextStyle(color: EagleGlassColors.goldSoft, fontSize: 13)),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 10,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogCtx),
                    child: const Text('Later'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: buttonForegroundColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      onUnlockPremium();
                      Navigator.pop(dialogCtx);
                    },
                    child: const Text('Simulate Admin Approval (Unlock Demo)'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
