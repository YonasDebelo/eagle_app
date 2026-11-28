import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class PhysicsCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const PhysicsCourseScreen({
    super.key,
    required this.lang,
    required this.isPremium,
    required this.onUnlockPremium,
    this.onEarnEis,
    this.onLangChanged,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final chapters = [
      {
        'num': 1,
        'title': 'Chapter 1: Preliminaries (Units, Uncertainty, Significant Figures & Vectors)',
        'sub': 'The 7 Basic SI Units, Derived Quantities, Unit Conversions, Systematic vs Random Errors, Scale vs Digital Uncertainty, Significant Figures & 2D/3D Vectors',
        'free': true,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 2,
        'title': 'Chapter 2: Kinematics and Dynamics of Particles',
        'sub': 'Average Speed vs Velocity Trap, 1D/2D Constant Accel, Projectiles (Peak v & Range), Static/Kinetic Friction, Circular Motion, Kepler, Work-Energy & Collisions',
        'free': false,
        'tag': '🏛️ MIDTERM (#1 Weight)',
      },
      {
        'num': 3,
        'title': 'Chapter 3: Fluid Mechanics (Bulk Matter, Hydrostatics, Archimedes & Bernoulli)',
        'sub': 'Density & Specific Gravity, Hydrostatic Pressure (P = P₀ + ρgh), Pascal\'s Principle, Archimedes Buoyant Force & Bernoulli Equation',
        'free': false,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 4,
        'title': 'Chapter 4: Heat and Thermodynamics (Zeroth Law, Expansion, Specific/Latent Heat & First Law)',
        'sub': 'Temperature Scales, Zeroth Law, Thermal Expansion (Linear & Volumetric), Specific Heat Capacity, Latent Heat & 1st Law of Thermodynamics (ΔU = Q - W)',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 5,
        'title': 'Chapter 5: Oscillations, Waves and Optics (SHM, Pendulum, Doppler & Thin Lenses)',
        'sub': 'Simple Harmonic Motion (SHM), Simple & Physical Pendulums, Wave Equations, Sound & Doppler Effect, Geometric Optics & Thin Lens Equation',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 6,
        'title': 'Chapter 6: Electromagnetism and Electronics (Coulomb, Circuits, Faraday, Diodes & Transistors)',
        'sub': 'Coulomb\'s Law, Electric Fields & Potential, Ohm\'s Law, DC Circuits (Kirchhoff\'s Rules), Magnetic Fields, Faraday\'s Law, Diodes & Transistors',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 7,
        'title': 'Chapter 7: Cross-Cutting Applications of Physics (Agrophysics, Motors, Medical Imaging & Radiation)',
        'sub': 'Agrophysics (Soil Moisture & Crop Radiation), Electric Motors & Generators, Medical Imaging (X-Ray, Ultrasound, MRI) & Nuclear Radiation Safety',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
    ];

    return EagleAmbientBackground(
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            CourseBreadcrumbHeader(
              courseCode: 'PHYS 1011',
              courseTitle: 'General Physics',
              accentColor: c.accentGold,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
            // ⚡ Header Banner
            EagleGlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 20,
              enableBlur: true,
              accentColor: c.accentGold,
              topColor: c.isLight
                  ? c.accentGold.withValues(alpha: 0.14)
                  : const Color(0xFF78350F).withValues(alpha: 0.55),
              bottomColor: c.isLight
                  ? Colors.white.withValues(alpha: 0.72)
                  : EagleGlassColors.surfaceBottom.withValues(alpha: 0.65),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⚡ Haramaya University — PHYS 1011',
                    style: TextStyle(
                      color: c.accentGoldText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'General Physics',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '⚡ Haramaya University — PHYS 1011: General Physics (7 Chapters • Midterm: Ch 1–3 • Final Exam: Ch 4–7 • Co-Authored by HU Physics Dept)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ⚡ Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: c.accentGold,
              child: Row(
                children: [
                  Icon(Icons.bolt_rounded, color: c.accentGoldText, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == EagleLang.om
                              ? '🔥 Moojulii Fiiziksii Waliigalaa (PHYS 1011)'
                              : (lang == EagleLang.am
                                  ? '🔥 አጠቃላይ ፊዚክስ ሞጁል (PHYS 1011)'
                                  : '🔥 MoSHE General Physics (7 Chapters)'),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lang == EagleLang.om
                              ? 'Midterm (Boq 1–3) • Final Exam (Boq 4–7) • Qormaata Yuunivarsiitii Haramaayaa!'
                              : (lang == EagleLang.am
                                  ? 'ሚድተርም (ምዕ 1–3) • ፋይናል ፈተና (ምዕ 4–7) • የተረጋገጡ የሐረማያ ፈተናዎች!'
                                  : 'Midterm (Ch 1–3) • Final Exam (Ch 4–7) • Verified HU Past Exams & Tutorials!'),
                          style: TextStyle(color: c.accentGoldText, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            CourseMockExamBanner(
              courseCode: 'PHYS 1011',
              courseTitle: 'General Physics',
              lang: lang,
              isPremium: isPremium,
              onUnlockPremium: onUnlockPremium,
              onEarnEis: onEarnEis,
              accentColor: c.accentGold,
            ),
            const SizedBox(height: 16),

            // 7 Chapters List
            ...chapters.map((ch) {
              final chNum = ch['num'] as int;
              final isFree = AccessPolicy.isChapterFree('PHYS 1011', chNum);
              final unlocked = AccessPolicy.canAccessChapter('PHYS 1011', chNum, isPremium);
              final badge = AccessPolicy.badgeLabel('PHYS 1011', chNum, isPremium);
              final tag = ch['tag'] as String;
              final isMidterm = tag.contains('MIDTERM');

              return EagleGlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                borderRadius: 16,
                accentColor: unlocked ? c.accentGold : null,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: unlocked
                        ? c.accentGold.withValues(alpha: 0.18)
                        : c.divider.withValues(alpha: 0.25),
                    child: Icon(
                      unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: c.accentGoldText,
                    ),
                  ),
                  title: Text(
                    ch['title'] as String,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: c.textPrimary),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: (isMidterm ? c.accentGold : c.accentPurple).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isMidterm ? c.accentGold : c.accentPurple,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: isMidterm ? c.accentGoldText : c.accentPurple,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          ch['sub'] as String,
                          style: TextStyle(color: c.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isFree
                          ? c.accentGold.withValues(alpha: 0.16)
                          : unlocked
                              ? c.accentSuccess.withValues(alpha: 0.16)
                              : c.accentGold.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: isFree
                            ? c.accentGoldText
                            : unlocked
                                ? c.accentSuccess
                                : c.accentGoldText,
                      ),
                    ),
                  ),
                  onTap: () => _handleChapterTap(context, ch),
                ),
              );
            }),
          ],
        ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleChapterTap(
    BuildContext context,
    Map<String, dynamic> ch,
  ) async {
    final chNum = ch['num'] as int;
    final unlocked = AccessPolicy.canAccessChapter('PHYS 1011', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/phys_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

      if (decoded.containsKey('chapter')) {
        final chapterMap = decoded['chapter'] as Map<String, dynamic>;
        chapterMap['course_code'] = 'PHYS 1011';
        chapterMap['chapter_number'] = chNum;
      }

      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChapterLearningScreen(
              data: decoded,
              lang: lang,
              onLangChanged: onLangChanged ?? (_) {},
              onEarnEis: onEarnEis ?? (_) {},
              initialTab: 0,
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Chapter $chNum coming in next batch!'),
            backgroundColor: const Color(0xFF14183E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFF59E0B), width: 1.0),
            ),
          ),
        );
      }
    }
  }

  void _showSemesterPassModal(BuildContext context) {
    showEagleSemesterPassDialog(
      context,
      onUnlockPremium: onUnlockPremium,
      accentColor: EagleGlassColors.gold,
      buttonForegroundColor: Colors.black,
    );
  }
}
