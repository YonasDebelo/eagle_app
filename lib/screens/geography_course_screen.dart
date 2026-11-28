import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class GeographyCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const GeographyCourseScreen({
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
        'title': 'Chapter 1: Introduction: Definition, Scope, Themes, Location, Shape, Size & Map Reading',
        'sub': 'Definition, 4 Spheres, 5 Themes, Astronomical Location (3°N–15°N, 33°E–48°E), 5 Shapes, Compactness & Map Reading',
        'free': true,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 2,
        'title': 'Chapter 2: The Geology of Ethiopia and the Horn',
        'sub': 'Continental Drift, Endogenic/Exogenic, 4 Eras (Precambrian, Paleozoic, Mesozoic, Cenozoic), Half-Life Math & Greenstone Belts',
        'free': false,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 3,
        'title': 'Chapter 3: The Topography of Ethiopia and the Horn',
        'sub': 'Physiographic Divisions: Western Highlands & Lowlands, SE Highlands & Lowlands, Rift Valley System & Impacts',
        'free': false,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 4,
        'title': 'Chapter 4: Drainage Systems and Water Resources of Ethiopia and the Horn',
        'sub': 'Western, SE & Inland Drainage Basins, Ethiopian Lakes, Water Towers of NE Africa & Hydro-Politics (GERD)',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 5,
        'title': 'Chapter 5: The Climate of Ethiopia and the Horn',
        'sub': 'Weather vs. Climate, Controls of Weather/Climate, Traditional Agro-Ecological Zones (Bereha to Kur), ITCZ & Rainfall Seasons',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 6,
        'title': 'Chapter 6: Soils, Natural Vegetation and Wildlife Resources',
        'sub': 'Major Soil Types of Ethiopia, Degradation & Conservation, Natural Vegetation Belts, Endemic Wildlife & National Parks',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 7,
        'title': 'Chapter 7: Population of Ethiopia and the Horn',
        'sub': 'Demographic Trends, Spatial Distribution, Population Structure, Age-Sex Pyramids, Migration & Urbanization',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 8,
        'title': 'Chapter 8: Economic Activities in Ethiopia',
        'sub': 'Primary (Agriculture, Mining, Forestry), Secondary (Manufacturing) & Tertiary (Trade, Tourism, Transport) Sectors',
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
              courseCode: 'GEES 1011',
              courseTitle: 'Geography of Ethiopia & the Horn',
              accentColor: const Color(0xFF10B981),
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
            // 🌍 Header Banner
            EagleGlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 20,
              enableBlur: true,
              accentColor: const Color(0xFF10B981),
              topColor: c.isLight
                  ? const Color(0xFF10B981).withValues(alpha: 0.14)
                  : const Color(0xFF064E3B).withValues(alpha: 0.55),
              bottomColor: c.isLight
                  ? Colors.white.withValues(alpha: 0.72)
                  : EagleGlassColors.surfaceBottom.withValues(alpha: 0.65),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🌍 Haramaya University — GEES 1011',
                    style: TextStyle(
                      color: c.isLight ? const Color(0xFF059669) : const Color(0xFF34D399),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Geography of Ethiopia and the Horn',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '🌍 Haramaya University — GEES 1011: Geography of Ethiopia and the Horn (8 Chapters • Midterm: Ch 1–3 • Final Exam: Ch 4–8 • Verified HU Past Exams)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 🗺️ Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: const Color(0xFF10B981),
              child: Row(
                children: [
                  Icon(Icons.public_rounded,
                      color: c.isLight ? const Color(0xFF059669) : const Color(0xFF34D399), size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == EagleLang.om
                              ? '🔥 Moojulii Ji\'oogiraafii Itoophiyaa fi Gaafa Afrikaa'
                              : (lang == EagleLang.am
                                  ? '🔥 የኢትዮጵያ እና የአፍሪካ ቀንድ ጂኦግራፊ ሞጁል'
                                  : '🔥 MoSHE Geography of Ethiopia & the Horn (8 Chapters)'),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lang == EagleLang.om
                              ? 'Midterm (Boq 1–3) • Final Exam (Boq 4–8) • Qormaata Yuunivarsiitii Haramaayaa!'
                              : (lang == EagleLang.am
                                  ? 'ሚድተርም (ምዕ 1–3) • ፋይናል ፈተና (ምዕ 4–8) • የተረጋገጡ የሐረማያ ፈተናዎች!'
                                  : 'Midterm (Ch 1–3) • Final Exam (Ch 4–8) • Verified HU Past Exams!'),
                          style: TextStyle(
                              color: c.isLight ? const Color(0xFF047857) : const Color(0xFF34D399),
                              fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            CourseMockExamBanner(
              courseCode: 'GEES 1011',
              courseTitle: 'Geography of Ethiopia & the Horn',
              lang: lang,
              isPremium: isPremium,
              onUnlockPremium: onUnlockPremium,
              onEarnEis: onEarnEis,
              accentColor: const Color(0xFF10B981),
            ),
            const SizedBox(height: 16),

            // 8 Chapters List
            ...chapters.map((ch) {
              final chNum = ch['num'] as int;
              final isFree = AccessPolicy.isChapterFree('GEES 1011', chNum);
              final unlocked = AccessPolicy.canAccessChapter('GEES 1011', chNum, isPremium);
              final badge = AccessPolicy.badgeLabel('GEES 1011', chNum, isPremium);
              final tag = ch['tag'] as String;
              final isMidterm = tag.contains('MIDTERM');
              final emerald = c.isLight ? const Color(0xFF059669) : const Color(0xFF34D399);

              return EagleGlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                borderRadius: 16,
                accentColor: unlocked ? const Color(0xFF10B981) : null,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: unlocked
                        ? const Color(0xFF10B981).withValues(alpha: 0.18)
                        : c.divider.withValues(alpha: 0.25),
                    child: Icon(
                      unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: unlocked ? emerald : c.accentGold,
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
                            color: (isMidterm ? c.accentCyan : c.accentPurple).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isMidterm ? c.accentCyan : c.accentPurple,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: isMidterm ? c.accentCyan : c.accentPurple,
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
                          ? emerald.withValues(alpha: 0.16)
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
                            ? emerald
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
    final unlocked = AccessPolicy.canAccessChapter('GEES 1011', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/gees_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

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
            content: Text('Chapter $chNum JSON coming in next batch!'),
            backgroundColor: const Color(0xFF14183E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFF10B981), width: 1.0),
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
      accentColor: const Color(0xFF10B981),
      buttonForegroundColor: Colors.black,
    );
  }
}
