import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../theme/eagle_theme.dart';

/// Legacy/Brand color constants kept for compatibility across screens.
class EagleGlassColors {
  EagleGlassColors._();

  static const Color baseMidnightIndigo = Color(0xFF060A1D);
  static const Color surfaceTop = Color(0xFF1A2254);
  static const Color surfaceBottom = Color(0xFF0F1438);
  static const Color cyan = Color(0xFF00D4FF);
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

/// Adaptive frosted glass ambient backdrop ("Dorm Night Glass" in Dark Mode,
/// "Daylight Glass" ice-pearl gradient in Light Mode) with large, vibrant
/// stationary radial aurora orbs wrapped in [RepaintBoundary] behind any [Scaffold].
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

    final c = EagleColors.of(context);
    final topRightAlpha = c.isLight ? 0.18 : 0.22;
    final centerLeftAlpha = c.isLight ? 0.14 : 0.24;
    final bottomRightAlpha = c.isLight ? 0.12 : 0.16;

    return _EagleAmbientScope(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: c.scaffoldGradient,
              ),
            ),
          ),
          RepaintBoundary(
            child: IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Top-right Electric / Sky Cyan aurora orb
                  Positioned(
                    top: -110,
                    right: -85,
                    width: 400,
                    height: 400,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            c.orbTopRight.withValues(alpha: topRightAlpha),
                            c.orbTopRight.withValues(alpha: topRightAlpha * 0.35),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.48, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Center-left Royal Indigo / Soft Lavender aurora orb
                  Positioned(
                    top: 150,
                    left: -130,
                    width: 430,
                    height: 430,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            c.orbCenterLeft.withValues(alpha: centerLeftAlpha),
                            c.orbCenterLeft.withValues(alpha: centerLeftAlpha * 0.35),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.48, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Bottom-right Sunset / Warm Gold aurora orb
                  Positioned(
                    bottom: -110,
                    right: -75,
                    width: 380,
                    height: 380,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            c.orbBottomRight.withValues(alpha: bottomRightAlpha),
                            c.orbBottomRight.withValues(alpha: bottomRightAlpha * 0.32),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.48, 1.0],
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

/// Paints a crisp specular glass rim that gleams brightly along the top and
/// top-left edges and tapers smoothly toward the bottom-right corner.
class _SpecularBorderPainter extends CustomPainter {
  final double radius;
  final double strokeWidth;
  final Color topLeftColor;
  final Color bottomRightColor;
  final Color? topHighlightColor;

  const _SpecularBorderPainter({
    required this.radius,
    required this.strokeWidth,
    required this.topLeftColor,
    required this.bottomRightColor,
    this.topHighlightColor,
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

    // Crisp luminous top-edge specular sheen
    if (topHighlightColor != null && size.width > radius * 2) {
      final topLinePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            topHighlightColor!,
            Colors.transparent,
          ],
          stops: const [0.04, 0.38, 0.96],
        ).createShader(Rect.fromLTWH(0, 0, size.width, 4));
      canvas.drawLine(
        Offset(radius * 0.65, strokeWidth * 0.8),
        Offset(size.width - radius * 0.65, strokeWidth * 0.8),
        topLinePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpecularBorderPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.topLeftColor != topLeftColor ||
        oldDelegate.bottomRightColor != bottomRightColor ||
        oldDelegate.topHighlightColor != topHighlightColor;
  }
}

/// True, visibly distinct frosted glass card for both Dark ("Dorm Night Glass")
/// and Light ("Daylight Glass") themes.
///
/// Set [enableBlur] to `true` for hero cards, summary cards, and fixed panels
/// to apply real [BackdropFilter] (`sigmaX: 12, sigmaY: 12`), while long scrolling
/// lesson lists default to `false` for 60 FPS scrolling with translucent frosted
/// gradients, inner specular sheen, and soft shadows.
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
  final bool enableBlur;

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
    this.enableBlur = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final radius = BorderRadius.circular(borderRadius);

    final topLeftRim = accentColor != null
        ? Color.lerp(c.specularHighlight, accentColor!, 0.45)!
        : c.specularHighlight;
    final bottomRightRim = accentColor != null
        ? accentColor!.withValues(alpha: c.isLight ? 0.28 : 0.12)
        : c.borderSubtle;

    final gradTop = topColor ?? c.glassTop;
    final gradBottom = bottomColor ?? c.glassBottom;

    final Widget content = Padding(padding: padding, child: child);

    final Widget innerCard = Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gradTop, gradBottom],
        ),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: c.isLight ? 0.35 : 0.08),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45],
        ),
      ),
      child: CustomPaint(
        foregroundPainter: _SpecularBorderPainter(
          radius: borderRadius,
          strokeWidth: borderWidth,
          topLeftColor: topLeftRim,
          bottomRightColor: bottomRightRim,
          topHighlightColor: c.specularHighlight,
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

    final Widget cardBody = enableBlur
        ? ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: innerCard,
            ),
          )
        : innerCard;

    return Container(
      margin: margin,
      constraints: constraints,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: c.glassShadow,
            blurRadius: c.isLight ? 18 : 16,
            offset: const Offset(0, 6),
          ),
          if (accentColor != null)
            BoxShadow(
              color: accentColor!.withValues(alpha: c.isLight ? 0.12 : 0.09),
              blurRadius: 14,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: cardBody,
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
  final Color? accentColor;
  final double blurSigma;

  const EagleGlassModal({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding = const EdgeInsets.all(20),
    this.accentColor,
    this.blurSigma = 12,
  });

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final effectiveAccent = accentColor ?? c.accentCyan;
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
              colors: [c.modalTop, c.modalBottom],
            ),
            boxShadow: [
              BoxShadow(
                color: c.isLight
                    ? const Color(0xFF0F172A).withValues(alpha: 0.14)
                    : Colors.black.withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: CustomPaint(
            foregroundPainter: _SpecularBorderPainter(
              radius: topLeftRadius,
              strokeWidth: 1.15,
              topLeftColor: Color.lerp(c.specularHighlight, effectiveAccent, 0.50)!,
              bottomRightColor: c.borderSubtle,
              topHighlightColor: c.specularHighlight,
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
    final c = EagleColors.of(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [c.navTop, c.navBottom],
            ),
            border: Border(
              top: BorderSide(
                color: c.isLight
                    ? c.borderSubtle
                    : c.accentCyan.withValues(alpha: 0.28),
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
  Color? accentColor,
  Color? buttonForegroundColor,
}) {
  showDialog<void>(
    context: context,
    builder: (dialogCtx) {
      final c = EagleColors.of(dialogCtx);
      final effectiveAccent = accentColor ?? c.accentGold;
      final btnFg = buttonForegroundColor ?? Colors.black;
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: EagleGlassModal(
            accentColor: effectiveAccent,
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🦅 Unlock Full EAGLE Semester Pass',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AccessPolicy.premiumModalCopy,
                  style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 14),
                Text('💳 Semester Fee: 150 ETB (One-Time)',
                    style: TextStyle(color: c.textPrimary, fontSize: 13)),
                const SizedBox(height: 4),
                Text('📱 Telebirr / CBE Birr Ref: EAGLE-HU-8492',
                    style: TextStyle(color: c.textPrimary, fontSize: 13)),
                const SizedBox(height: 4),
                Text('🔒 Bound to Device Hardware ID (Offline-Ready)',
                    style: TextStyle(color: c.textPrimary, fontSize: 13)),
                const SizedBox(height: 4),
                Text('✈️ ${AccessPolicy.vipTelegramInfoText}',
                    style: TextStyle(color: c.accentGoldText, fontSize: 13)),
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
                        backgroundColor: effectiveAccent,
                        foregroundColor: btnFg,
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
      );
    },
  );
}
