import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class InclusivenessCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const InclusivenessCourseScreen({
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
        'title': 'Chapter 1: Understanding Disabilities and Vulnerabilities',
        'sub': 'Impairment vs. Disability Concept, Medical vs. Social Models, Causes (Genetic vs. Environmental), Visual, Hearing, SLD, APD, Dyscalculia/Dysgraphia/Dyslexia, Speech/Language & EBD',
        'free': true,
        'tag': '🏛️ HULMS MIDTERM (#1 Weight)',
      },
      {
        'num': 2,
        'title': 'Chapter 2: Concept of Inclusion (Principles, Rationales, Benefits & Barriers)',
        'sub': 'Human Right of Inclusion, UNESCO Principles, Features of Inclusive Environment, Educational, Social & Economic Foundations, Benefits for SEN & Non-SEN, Barriers & Globalization',
        'free': false,
        'tag': '🏛️ HULMS MIDTERM (#1 Weight)',
      },
      {
        'num': 3,
        'title': 'Chapter 3: Identification, Differentiated Services, CBR, AT & Employment',
        'sub': '5 Person-Related Factors, Restricted Environments & ADLs, Self-Efficacy, Family Roles, Prevention Levels, Twin-Track Approach, CBR Principles, AT & Employment Quotas',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight - HU Author)',
      },
      {
        'num': 4,
        'title': 'Chapter 4: Promoting Inclusive Culture (Universal Design, 7 Pillars & Indigenous Inclusion)',
        'sub': 'Universal Design for Learning (UDL), 7 Pillars of Inclusion, Building Inclusive School & Community Cultures, Indigenous Inclusive Values & Practices',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 5,
        'title': 'Chapter 5: Inclusion for Peace, Democracy and Development',
        'sub': 'Peacebuilding through Inclusion, Democratic Participation of Marginalized Groups, Sustainable Development Goals (SDGs) & Human Rights Nexus',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 6,
        'title': 'Chapter 6: Legal Frameworks, Resources & Collaborative Partnerships',
        'sub': 'International Treaties (UNCRPD), National Legal Instruments, Resource Mobilization, Inter-Agency Collaboration & Community Partnerships',
        'free': false,
        'tag': '🎓 FINAL EXAM (Matching)',
      },
    ];

    final c = EagleColors.of(context);
    final indigoAccent = c.isLight ? const Color(0xFF4338CA) : const Color(0xFFA5B4FC);
    return EagleAmbientBackground(
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            CourseBreadcrumbHeader(
              courseCode: 'SNIE 1012',
              courseTitle: 'Inclusiveness',
              accentColor: indigoAccent,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
            // 🤝 Header Banner
            EagleGlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 20,
              enableBlur: true,
              accentColor: indigoAccent,
              topColor: c.isLight
                  ? indigoAccent.withValues(alpha: 0.14)
                  : const Color(0xFF312E81).withValues(alpha: 0.55),
              bottomColor: c.isLight
                  ? Colors.white.withValues(alpha: 0.72)
                  : const Color(0xFF4C1D95).withValues(alpha: 0.55),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🤝 Haramaya University — SNIE 1012',
                    style: TextStyle(
                      color: indigoAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Inclusiveness',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '🤝 Haramaya University — SNIE 1012: Inclusiveness (6 Core Modules • HULMS Session 1 & 2 Mid-Exams [60 Qs] + 2 Official HU Final Exams Included)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 🤝 Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: indigoAccent,
              child: Row(
                children: [
                  Icon(Icons.diversity_3_rounded, color: indigoAccent, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == EagleLang.om
                              ? '🔥 Barnoota Hunda-Hammatoo (SNIE 1012)'
                              : (lang == EagleLang.am
                                  ? '🔥 አካታችነት ትምህርት (SNIE 1012)'
                                  : '🔥 MoSHE Inclusiveness (6 Core Modules)'),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lang == EagleLang.om
                              ? 'HULMS Midterm (Boq 1–2) • Final Exam (Boq 3–6) • Qormaata Yuunivarsiitii Haramaayaa!'
                              : (lang == EagleLang.am
                                  ? 'HULMS ሚድተርም (ምዕ 1–2) • ፋይናል ፈተና (ምዕ 3–6) • የተረጋገጡ የሐረማያ ፈተናዎች!'
                                  : 'HULMS Midterm (Ch 1–2) • Final Exam (Ch 3–6) • Verbatim HULMS & Official HU Finals!'),
                          style: TextStyle(color: indigoAccent, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            CourseMockExamBanner(
              courseCode: 'SNIE 1012',
              courseTitle: 'Inclusiveness',
              lang: lang,
              isPremium: isPremium,
              onUnlockPremium: onUnlockPremium,
              onEarnEis: onEarnEis,
              accentColor: indigoAccent,
            ),
            const SizedBox(height: 16),

            // 6 Chapters List
            ...chapters.map((ch) {
              final chNum = ch['num'] as int;
              final isFree = AccessPolicy.isChapterFree('INCL 1012', chNum);
              final unlocked = AccessPolicy.canAccessChapter('INCL 1012', chNum, isPremium);
              final badge = AccessPolicy.badgeLabel('INCL 1012', chNum, isPremium);
              final tag = ch['tag'] as String;
              final isMidterm = tag.contains('MIDTERM');

              return EagleGlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                borderRadius: 16,
                accentColor: unlocked ? indigoAccent : null,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: unlocked
                        ? indigoAccent.withValues(alpha: 0.18)
                        : c.divider.withValues(alpha: 0.25),
                    child: Icon(
                      unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: unlocked ? indigoAccent : c.accentGold,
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
                          ? indigoAccent.withValues(alpha: 0.16)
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
                            ? indigoAccent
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
    final unlocked = AccessPolicy.canAccessChapter('INCL 1012', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/incl_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);
      decoded['course_code'] = 'SNIE 1012';
      decoded['chapter_number'] = chNum;

      if (decoded.containsKey('chapter')) {
        final chapterMap = decoded['chapter'] as Map<String, dynamic>;
        chapterMap['course_code'] = 'SNIE 1012';
        chapterMap['chapter_number'] = chNum;
        chapterMap['misconception_destroyer'] = (chapterMap['misconception_destroyer'] as List?) ?? [];
        chapterMap['knowledge_tree'] = (chapterMap['knowledge_tree'] as List?) ?? [];
        chapterMap['lessons'] = (chapterMap['lessons'] as List?) ?? [];
        chapterMap['retrieval_prompts'] = (chapterMap['retrieval_prompts'] as List?) ?? [];
        chapterMap['exam_intelligence_questions'] = (chapterMap['exam_intelligence_questions'] as List?) ?? [];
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
            content: Text('Error loading Chapter $chNum: $e'),
            backgroundColor: const Color(0xFF14183E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFF6366F1), width: 1.0),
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
      accentColor: const Color(0xFF6366F1),
      buttonForegroundColor: Colors.white,
    );
  }
}
