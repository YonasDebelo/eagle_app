import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class EconomicsCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const EconomicsCourseScreen({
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
    final chapters = [
      {
        'num': 1,
        'title': 'Chapter 1: Basics of Economics (Scarcity, PPF, Economic Systems & Circular Flow)',
        'sub': 'Central Problem of Scarcity, Micro vs Macro, Positive vs Normative, Factors of Production, Opportunity Cost, Concave PPF & Circular Flow Model',
        'free': true,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 2,
        'title': 'Chapter 2: Theory of Demand and Supply (Elasticity & Market Equilibrium)',
        'sub': 'Law of Demand/Supply, Market Demand Summation, Normal/Inferior Goods, Price/Income/Cross Elasticity, Equilibrium & Price Controls',
        'free': false,
        'tag': '🏛️ MIDTERM (#1 Weight)',
      },
      {
        'num': 3,
        'title': 'Chapter 3: Theory of Consumer Behaviour (Cardinal & Ordinal Utility / Indifference Curves)',
        'sub': 'Cardinal Utility & Law of Diminishing MU, Equi-Marginal Principle, Ordinal Indifference Curves, MRS Derivation, Budget Line & Tangency Optimum',
        'free': false,
        'tag': '🏛️ MIDTERM / FINAL',
      },
      {
        'num': 4,
        'title': 'Chapter 4: The Theory of Production and Cost (Short-Run Stages & Cost Curves)',
        'sub': 'Production Functions, Law of Diminishing Returns, Stages I–III of Production, Short-Run Cost Curves (TC, ATC, AVC, MC) & Long-Run Economies of Scale',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 5,
        'title': 'Chapter 5: Market Structure (Perfect Competition, Monopoly, Monopolistic & Oligopoly)',
        'sub': 'Perfect Competition (P = MR = MC), Monopoly Profit Maximization & Deadweight Loss, Price Discrimination, Monopolistic Competition & Oligopoly Kinked Demand',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 6,
        'title': 'Chapter 6: Fundamental Concepts of Macroeconomics (GDP/GNP, Business Cycle, Inflation & Policy)',
        'sub': 'Nominal vs Real GDP, Expenditure & Income Approaches, Business Cycle Phases, Unemployment Types, CPI & Inflation, and Fiscal & Monetary Policy',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
    ];

    final c = EagleColors.of(context);
    final emerald = c.isLight ? const Color(0xFF059669) : const Color(0xFF34D399);
    return EagleAmbientBackground(
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            CourseBreadcrumbHeader(
              courseCode: 'ECON 1011',
              courseTitle: 'Introduction to Economics',
              accentColor: emerald,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
            // 📈 Header Banner
            EagleGlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 20,
              enableBlur: true,
              accentColor: emerald,
              topColor: c.isLight
                  ? emerald.withValues(alpha: 0.14)
                  : const Color(0xFF064E3B).withValues(alpha: 0.55),
              bottomColor: c.isLight
                  ? Colors.white.withValues(alpha: 0.72)
                  : EagleGlassColors.surfaceBottom.withValues(alpha: 0.65),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📈 Haramaya University — ECON 1011',
                    style: TextStyle(
                      color: emerald,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Introduction to Economics',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '📈 Haramaya University — ECON 1011: Introduction to Economics (6 Chapters • Midterm: Ch 1–3 • Final Exam: Ch 4–6 • Stamped HU College of Business & Economics Past Exams)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 📈 Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: emerald,
              child: Row(
                children: [
                  Icon(Icons.trending_up_rounded, color: emerald, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == EagleLang.om
                              ? '🔥 Moojulii Ikonoomiksii Waliigalaa (ECON 1011)'
                              : (lang == EagleLang.am
                                  ? '🔥 መግቢያ ወደ ኢኮኖሚክስ ሞጁል (ECON 1011)'
                                  : '🔥 MoSHE Introduction to Economics (6 Chapters)'),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lang == EagleLang.om
                              ? 'Midterm (Boq 1–3) • Final Exam (Boq 4–6) • Qormaata Yuunivarsiitii Haramaayaa!'
                              : (lang == EagleLang.am
                                  ? 'ሚድተርም (ምዕ 1–3) • ፋይናል ፈተና (ምዕ 4–6) • የተረጋገጡ የሐረማያ ፈተናዎች!'
                                  : 'Midterm (Ch 1–3) • Final Exam (Ch 4–6) • Verified HU CBE Past Exams!'),
                          style: TextStyle(color: emerald, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            CourseMockExamBanner(
              courseCode: 'ECON 1011',
              courseTitle: 'Introduction to Economics',
              lang: lang,
              isPremium: isPremium,
              onUnlockPremium: onUnlockPremium,
              onEarnEis: onEarnEis,
              accentColor: emerald,
            ),
            const SizedBox(height: 16),

            // 6 Chapters List
            ...chapters.map((ch) {
              final chNum = ch['num'] as int;
              final isFree = AccessPolicy.isChapterFree('ECON 1011', chNum);
              final unlocked = AccessPolicy.canAccessChapter('ECON 1011', chNum, isPremium);
              final badge = AccessPolicy.badgeLabel('ECON 1011', chNum, isPremium);
              final tag = ch['tag'] as String;
              final isMidterm = tag.contains('MIDTERM');

              return EagleGlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                borderRadius: 16,
                accentColor: unlocked ? emerald : null,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: unlocked
                        ? emerald.withValues(alpha: 0.18)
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
                            color: (isMidterm ? emerald : c.accentPurple).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isMidterm ? emerald : c.accentPurple,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: isMidterm ? emerald : c.accentPurple,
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
    final unlocked = AccessPolicy.canAccessChapter('ECON 1011', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/econ_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

      if (decoded.containsKey('chapter')) {
        final chapterMap = decoded['chapter'] as Map<String, dynamic>;
        chapterMap['course_code'] = 'ECON 1011';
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
