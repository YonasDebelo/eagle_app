import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class CivicsCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const CivicsCourseScreen({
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
        'title': 'Chapter 1: Understanding Civics and Ethics (Minimal vs. Maximal, Ethics vs. Law & Political Culture)',
        'sub': 'Minimalist vs Maximalist Civic Education, Ethics vs Morality Theory vs Praxis, 5 Disconnections with Law, Rights & Duties Interplay, Almond & Verba 3 Political Cultures',
        'free': true,
        'tag': '🏛️ MIDTERM / FINAL',
      },
      {
        'num': 2,
        'title': 'Chapter 2: Approaches to Ethics, Theories & Moral Decision-Making (Teleology, Deontology, Virtue & Meta-Ethics)',
        'sub': 'Teleological / Utilitarian Ethics (Bentham Hedonic Calculus vs Mill Quality), Deontology (Kant Categorical Imperative & Ross 7 Prima Facie Duties), Aristotle Virtue Ethics, and Meta-Ethics',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 3,
        'title': 'Chapter 3: State, Government and Citizenship (Montevideo 1933, Hohfeld Rights & Ethiopian Nationality Law)',
        'sub': 'Montevideo 4 Elements, 4 Theories of State (Pluralist, Marxist, Leviathan, Patriarchal), Hohfeld Rights, Jus Sanguinis vs Jus Soli & Ethiopian Nationality Proclamation No. 378/2003',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 4,
        'title': 'Chapter 4: Constitution, Democracy and Human Rights (Ethiopian Constitutions, 3 Generations of HR & Derogations)',
        'sub': 'Constitutionalism, 4 Written Constitutions (1931, 1955, 1987, 1995 FDRE), Democratization Actors, Vasak 3 Generations of HR, Derogations & Non-Derogable Rights',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
    ];

    final c = EagleColors.of(context);
    return EagleAmbientBackground(
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            CourseBreadcrumbHeader(
              courseCode: 'MCED 1011',
              courseTitle: 'Moral & Citizenship Education',
              accentColor: c.accentGold,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
            // ⚖️ Header Banner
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
                    '⚖️ Haramaya University — MCED 1011 / MCIE 1012',
                    style: TextStyle(
                      color: c.accentGoldText,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Moral and Citizenship Education',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '⚖️ Haramaya University — MCED 1011: Moral and Citizenship Education (4 Core Exam Modules • Dec 2021 HU Final Exam & Verified Past Papers)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ⚖️ Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: c.accentGold,
              child: Row(
                children: [
                  Icon(Icons.gavel_rounded, color: c.accentGoldText, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == EagleLang.om
                              ? '🔥 Barnoota Lammummaa fi Naamusaa (MCED 1011)'
                              : (lang == EagleLang.am
                                  ? '🔥 የሥነ-ዜጋና ሥነ-ምግባር ትምህርት (MCED 1011)'
                                  : '🔥 MoSHE Moral and Citizenship Education (4 Chapters)'),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lang == EagleLang.om
                              ? 'Midterm (Boq 1–2) • Final Exam (Boq 3–4) • Qormaata Yuunivarsiitii Haramaayaa!'
                              : (lang == EagleLang.am
                                  ? 'ሚድተርም (ምዕ 1–2) • ፋይናል ፈተና (ምዕ 3–4) • የተረጋገጡ የሐረማያ ፈተናዎች!'
                                  : 'Midterm (Ch 1–2) • Final Exam (Ch 3–4) • Verified HU Dec 2021 & Past Papers!'),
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
              courseCode: 'MCED 1011',
              courseTitle: 'Moral & Citizenship Education',
              lang: lang,
              isPremium: isPremium,
              onUnlockPremium: onUnlockPremium,
              onEarnEis: onEarnEis,
              accentColor: c.accentGold,
            ),
            const SizedBox(height: 16),

            // 4 Chapters List
            ...chapters.map((ch) {
              final chNum = ch['num'] as int;
              final isFree = AccessPolicy.isChapterFree('MCED 1011', chNum);
              final unlocked = AccessPolicy.canAccessChapter('MCED 1011', chNum, isPremium);
              final badge = AccessPolicy.badgeLabel('MCED 1011', chNum, isPremium);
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
                            color: (isMidterm ? c.accentSuccess : c.accentPurple).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isMidterm ? c.accentSuccess : c.accentPurple,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: isMidterm ? c.accentSuccess : c.accentPurple,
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
    final unlocked = AccessPolicy.canAccessChapter('MCED 1011', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/civics_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

      if (decoded.containsKey('chapter')) {
        final chapterMap = decoded['chapter'] as Map<String, dynamic>;
        chapterMap['course_code'] = 'MCED 1011';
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
