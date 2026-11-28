import 'package:flutter/material.dart';

/// Semantic color tokens for EAGLE's Dual Theme Engine:
/// - Dark Mode ("Dorm Night Glass")
/// - Light Mode ("Daylight Glass / W3Schools Comfort")
class EagleColors {
  final bool isLight;

  // Background & Ambient Orbs
  final Color scaffoldBase;
  final List<Color> scaffoldGradient;
  final Color orbTopRight;
  final Color orbCenterLeft;
  final Color orbBottomRight;

  // Frosted Glass Surfaces
  final Color glassTop;
  final Color glassBottom;
  final Color modalTop;
  final Color modalBottom;
  final Color navTop;
  final Color navBottom;
  final Color appBarBg;
  final Color specularHighlight;
  final Color borderSubtle;
  final Color glassShadow;

  // Typography
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color divider;

  // Brand & Semantic Accents
  final Color accentCyan;
  final Color accentPurple;
  final Color accentGold;
  final Color accentGoldText;
  final Color accentSuccess;
  final Color accentDanger;
  final Color accentPink;

  // Bilingual Cards (Afaan Oromoo & Amharic)
  final Color aoFill;
  final Color aoBorder;
  final Color aoText;
  final Color aoBold;

  final Color amFill;
  final Color amBorder;
  final Color amText;
  final Color amBold;

  // W3Schools Reading Engine Blocks
  final Color conceptBlockBg;
  final Color conceptBlockBorder;
  final Color exampleBoxBg;
  final Color exampleBoxBorder;
  final Color badgeBg;
  final Color badgeBorder;
  final Color badgeText;
  final Color hookBg;
  final Color hookBorder;

  // Surface chips / inputs / options
  final Color chipBg;
  final Color inputBg;
  final Color optionBg;

  const EagleColors({
    required this.isLight,
    required this.scaffoldBase,
    required this.scaffoldGradient,
    required this.orbTopRight,
    required this.orbCenterLeft,
    required this.orbBottomRight,
    required this.glassTop,
    required this.glassBottom,
    required this.modalTop,
    required this.modalBottom,
    required this.navTop,
    required this.navBottom,
    required this.appBarBg,
    required this.specularHighlight,
    required this.borderSubtle,
    required this.glassShadow,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.divider,
    required this.accentCyan,
    required this.accentPurple,
    required this.accentGold,
    required this.accentGoldText,
    required this.accentSuccess,
    required this.accentDanger,
    required this.accentPink,
    required this.aoFill,
    required this.aoBorder,
    required this.aoText,
    required this.aoBold,
    required this.amFill,
    required this.amBorder,
    required this.amText,
    required this.amBold,
    required this.conceptBlockBg,
    required this.conceptBlockBorder,
    required this.exampleBoxBg,
    required this.exampleBoxBorder,
    required this.badgeBg,
    required this.badgeBorder,
    required this.badgeText,
    required this.hookBg,
    required this.hookBorder,
    required this.chipBg,
    required this.inputBg,
    required this.optionBg,
  });

  /// Dark Mode ("Dorm Night Glass")
  static final EagleColors dark = EagleColors(
    isLight: false,
    scaffoldBase: const Color(0xFF060A1D),
    scaffoldGradient: const [Color(0xFF060A1D), Color(0xFF0A102E)],
    orbTopRight: const Color(0xFF00D4FF),
    orbCenterLeft: const Color(0xFF7C3AED),
    orbBottomRight: const Color(0xFFF59E0B),
    glassTop: Colors.white.withValues(alpha: 0.08),
    glassBottom: Colors.white.withValues(alpha: 0.04),
    modalTop: const Color(0xFF1A2254).withValues(alpha: 0.84),
    modalBottom: const Color(0xFF0D1333).withValues(alpha: 0.92),
    navTop: const Color(0xFF141C47).withValues(alpha: 0.78),
    navBottom: const Color(0xFF060A1D).withValues(alpha: 0.90),
    appBarBg: const Color(0xFF0B112E).withValues(alpha: 0.74),
    specularHighlight: Colors.white.withValues(alpha: 0.24),
    borderSubtle: Colors.white.withValues(alpha: 0.14),
    glassShadow: Colors.black.withValues(alpha: 0.36),
    textPrimary: const Color(0xFFF1F5F9),
    textSecondary: const Color(0xFF94A3B8),
    textMuted: const Color(0xFF64748B),
    divider: Colors.white.withValues(alpha: 0.16),
    accentCyan: const Color(0xFF00D4FF),
    accentPurple: const Color(0xFFA855F7),
    accentGold: const Color(0xFFF59E0B),
    accentGoldText: const Color(0xFFFBBF24),
    accentSuccess: const Color(0xFF4ADE80),
    accentDanger: const Color(0xFFF87171),
    accentPink: const Color(0xFFEC4899),
    aoFill: const Color(0xFF064E3B).withValues(alpha: 0.38),
    aoBorder: const Color(0xFF10B981).withValues(alpha: 0.65),
    aoText: const Color(0xFF6EE7B7),
    aoBold: const Color(0xFF34D399),
    amFill: const Color(0xFF451A03).withValues(alpha: 0.36),
    amBorder: const Color(0xFFF59E0B).withValues(alpha: 0.65),
    amText: const Color(0xFFFDE68A),
    amBold: const Color(0xFFFBBF24),
    conceptBlockBg: Colors.white.withValues(alpha: 0.05),
    conceptBlockBorder: Colors.white.withValues(alpha: 0.14),
    exampleBoxBg: const Color(0xFF00D4FF).withValues(alpha: 0.08),
    exampleBoxBorder: const Color(0xFF00D4FF).withValues(alpha: 0.55),
    badgeBg: const Color(0xFF1E3A8A).withValues(alpha: 0.85),
    badgeBorder: const Color(0xFF38BDF8).withValues(alpha: 0.45),
    badgeText: Colors.white,
    hookBg: const Color(0xFF311042).withValues(alpha: 0.72),
    hookBorder: const Color(0xFFEC4899).withValues(alpha: 0.75),
    chipBg: const Color(0xFF14183E),
    inputBg: const Color(0xFF0B132B),
    optionBg: const Color(0xFF0F1438).withValues(alpha: 0.62),
  );

  /// Light Mode ("Daylight Glass / W3Schools Comfort")
  static final EagleColors light = EagleColors(
    isLight: true,
    scaffoldBase: const Color(0xFFF3F7FD),
    scaffoldGradient: const [Color(0xFFF3F7FD), Color(0xFFE6EFFB)],
    orbTopRight: const Color(0xFF38BDF8),
    orbCenterLeft: const Color(0xFFA855F7),
    orbBottomRight: const Color(0xFFF59E0B),
    glassTop: Colors.white.withValues(alpha: 0.78),
    glassBottom: Colors.white.withValues(alpha: 0.62),
    modalTop: Colors.white.withValues(alpha: 0.90),
    modalBottom: const Color(0xFFF8FAFC).withValues(alpha: 0.86),
    navTop: Colors.white.withValues(alpha: 0.86),
    navBottom: const Color(0xFFEFF6FF).withValues(alpha: 0.94),
    appBarBg: Colors.white.withValues(alpha: 0.78),
    specularHighlight: Colors.white,
    borderSubtle: const Color(0xFFCBD5E1),
    glassShadow: const Color(0xFF0F172A).withValues(alpha: 0.08),
    textPrimary: const Color(0xFF0F172A),
    textSecondary: const Color(0xFF475569),
    textMuted: const Color(0xFF64748B),
    divider: const Color(0xFFCBD5E1),
    accentCyan: const Color(0xFF0284C7),
    accentPurple: const Color(0xFF7C3AED),
    accentGold: const Color(0xFFD97706),
    accentGoldText: const Color(0xFFB45309),
    accentSuccess: const Color(0xFF059669),
    accentDanger: const Color(0xFFDC2626),
    accentPink: const Color(0xFFDB2777),
    aoFill: const Color(0xFFECFDF5),
    aoBorder: const Color(0xFF10B981),
    aoText: const Color(0xFF065F46),
    aoBold: const Color(0xFF047857),
    amFill: const Color(0xFFFFFBEB),
    amBorder: const Color(0xFFF59E0B),
    amText: const Color(0xFF78350F),
    amBold: const Color(0xFFB45309),
    conceptBlockBg: Colors.white.withValues(alpha: 0.72),
    conceptBlockBorder: const Color(0xFFCBD5E1),
    exampleBoxBg: const Color(0xFFF0F9FF),
    exampleBoxBorder: const Color(0xFF0284C7),
    badgeBg: const Color(0xFFE0F2FE),
    badgeBorder: const Color(0xFF7DD3FC),
    badgeText: const Color(0xFF0369A1),
    hookBg: const Color(0xFFFDF2F8),
    hookBorder: const Color(0xFFF472B6),
    chipBg: Colors.white.withValues(alpha: 0.85),
    inputBg: Colors.white,
    optionBg: Colors.white.withValues(alpha: 0.82),
  );

  static EagleColors of(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return isLight ? light : dark;
  }

  static EagleColors fromIsLight(bool isLight) => isLight ? light : dark;

  // Interactive diagram surface & text harmony helpers
  Color get diagramCardBg =>
      isLight ? Colors.white.withValues(alpha: 0.90) : const Color(0xFF0F172A);
  Color get diagramInnerBg =>
      isLight ? const Color(0xFFF8FAFC) : const Color(0xFF1E293B);
  Color get diagramHeaderBg =>
      isLight ? const Color(0xFFE2E8F0) : const Color(0xFF334155);
  Color get diagramSubtleFill =>
      isLight ? const Color(0xFFF1F5F9) : Colors.white10;
  Color get diagramTrapBg =>
      isLight ? const Color(0xFFFFF7ED) : const Color(0xFF7C2D12).withValues(alpha: 0.28);
  Color get diagramTrapText =>
      isLight ? const Color(0xFF9A3412) : const Color(0xFFFED7AA);
  Color get diagramIndigoBg =>
      isLight ? const Color(0xFFEEF2FF) : const Color(0xFF1E1B4B).withValues(alpha: 0.55);

  /// Adapts bright dark-mode neon accent colors so they remain crisp and legible
  /// on Daylight Glass surfaces in Light Mode.
  Color adaptAccent(Color darkAccent) {
    if (!isLight) return darkAccent;
    final hex = darkAccent.toARGB32();
    if (hex == 0xFF00F0FF ||
        hex == 0xFF38BDF8 ||
        hex == 0xFF22D3EE ||
        hex == 0xFF60A5FA ||
        hex == 0xFFBAE6FD ||
        hex == 0xFF7DD3FC) {
      return accentCyan;
    }
    if (hex == 0xFFFBBF24 ||
        hex == 0xFFFDE047 ||
        hex == 0xFFFDE68A ||
        hex == 0xFFFACC15) {
      return accentGoldText;
    }
    if (hex == 0xFF4ADE80 || hex == 0xFF34D399 || hex == 0xFF22C55E) {
      return accentSuccess;
    }
    if (hex == 0xFFA855F7 ||
        hex == 0xFFA78BFA ||
        hex == 0xFFA5B4FC ||
        hex == 0xFFE9D5FF ||
        hex == 0xFF818CF8 ||
        hex == 0xFF6366F1) {
      return accentPurple;
    }
    if (hex == 0xFFF87171 || hex == 0xFFEF4444) {
      return accentDanger;
    }
    if (hex == 0xFF10B981 || hex == 0xFF14B8A6) {
      return const Color(0xFF059669);
    }
    return darkAccent;
  }
}

class EagleTheme {
  EagleTheme._();

  static ThemeData get darkTheme => ThemeData.dark().copyWith(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF060A1D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00D4FF),
          secondary: Color(0xFFFBBF24),
          surface: Color(0xFF0F1438),
        ),
      );

  static ThemeData get lightTheme => ThemeData.light().copyWith(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF3F7FD),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF0284C7),
          secondary: Color(0xFFD97706),
          surface: Colors.white,
        ),
      );
}
