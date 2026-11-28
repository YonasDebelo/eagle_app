import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class AnthropologyCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const AnthropologyCourseScreen({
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
    final modules = [
      {
        'num': 1,
        'title': 'Unit 1: Introducing Anthropology and Its Subject Matter',
        'sub': 'Etymology & Scope, Sub-fields (Physical, Archaeology, Linguistic, Socio-Cultural), Holism, Emic/Etic & 4 Misconceptions',
        'free': true,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 2,
        'title': 'Unit 2: Human Culture and Ties That Connect (Marriage, Family & Kinship)',
        'sub': 'Culture Definitions & Features, Ethnocentrism vs. Relativism, Incest Taboo, Marriage Types, Residence Rules & Descent',
        'free': false,
        'tag': '🏛️ MIDTERM (#1 Weight)',
      },
      {
        'num': 3,
        'title': 'Unit 3: Human Diversity, Culture Areas and Contact in Ethiopia',
        'sub': 'Biocultural Animal, Human Evolution Facts, Adaptation, Bergmann\'s Rule, Race as Social Construct & Culture Areas of Ethiopia',
        'free': false,
        'tag': '🏛️ MIDTERM / FINAL',
      },
      {
        'num': 4,
        'title': 'Unit 4: Marginalized, Minorities, and Vulnerable Groups',
        'sub': 'Occupational Caste Marginalization (Craftworkers, Hunters), Gender Disparities, Spatial Marginalization & Vulnerability',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 5,
        'title': 'Unit 5: Identity, Inter-Ethnic Relations and Multiculturalism in Ethiopia',
        'sub': 'Theories of Ethnicity (Primordialism, Instrumentalism, Constructivism), Inter-Ethnic Dynamics & Multiculturalism in Ethiopia',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 6,
        'title': 'Unit 6: Customary and Local Governance Systems and Peace Making',
        'sub': 'Indigenous Governance Systems (Gadaa, Luwa, Sera), Customary Dispute Resolution, Restorative Justice & Peacemaking',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 7,
        'title': 'Unit 7: Indigenous Knowledge Systems (IKS) and Practices',
        'sub': 'IKS Concept & Significance, Ethno-Medicine & Traditional Healing, Conservation, Pastoral Practices & Preservation Strategies',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
    ];

    final c = EagleColors.of(context);
    final tealAccent = c.isLight ? const Color(0xFF0F766E) : const Color(0xFF5EEAD4);
    return EagleAmbientBackground(
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            CourseBreadcrumbHeader(
              courseCode: 'ANTH 1012',
              courseTitle: 'Social Anthropology',
              accentColor: tealAccent,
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
              accentColor: tealAccent,
              topColor: c.isLight
                  ? tealAccent.withValues(alpha: 0.14)
                  : const Color(0xFF0F766E).withValues(alpha: 0.55),
              bottomColor: c.isLight
                  ? Colors.white.withValues(alpha: 0.72)
                  : EagleGlassColors.surfaceBottom.withValues(alpha: 0.65),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🌍 Haramaya University — ANTH 1012',
                    style: TextStyle(
                      color: tealAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Social Anthropology',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '🌍 Haramaya University — ANTH 1012: Social Anthropology (7 Modules • Midterm: Units 1-3 • Final Exam: Units 4-7 • 8 Stamped HU Exam Papers Included)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 🌍 Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: tealAccent,
              child: Row(
                children: [
                  Icon(Icons.public_rounded, color: tealAccent, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == EagleLang.om
                              ? '🔥 Saayinsii Hawaasaa fi Antirooppooloojii (ANTH 1012)'
                              : (lang == EagleLang.am
                                  ? '🔥 ማህበራዊ አንትሮፖሎጂ (ANTH 1012)'
                                  : '🔥 MoSHE Social Anthropology (ANTH 1012)'),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lang == EagleLang.om
                              ? 'Midterm (Kutaa 1–3) • Final Exam (Kutaa 4–7) • Qormaata Yuunivarsiitii Haramaayaa!'
                              : (lang == EagleLang.am
                                  ? 'ሚድተርም (ክፍል 1–3) • ፋይናል ፈተና (ክፍል 4–7) • የተረጋገጡ የሐረማያ ፈተናዎች!'
                                  : 'Midterm (Units 1–3) • Final Exam (Units 4–7) • 8 Stamped HU Exam Papers Included'),
                          style: TextStyle(color: tealAccent, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            CourseMockExamBanner(
              courseCode: 'ANTH 1012',
              courseTitle: 'Social Anthropology',
              lang: lang,
              isPremium: isPremium,
              onUnlockPremium: onUnlockPremium,
              onEarnEis: onEarnEis,
              accentColor: tealAccent,
            ),
            const SizedBox(height: 16),

            // 7 Modules List
            ...modules.map((m) {
              final chNum = m['num'] as int;
              final isFree = AccessPolicy.isChapterFree('ANTH 1012', chNum);
              final unlocked = AccessPolicy.canAccessChapter('ANTH 1012', chNum, isPremium);
              final badge = AccessPolicy.badgeLabel('ANTH 1012', chNum, isPremium);
              final tag = m['tag'] as String;
              final isMidterm = tag.contains('MIDTERM');

              return EagleGlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                borderRadius: 16,
                accentColor: unlocked ? tealAccent : null,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: unlocked
                        ? tealAccent.withValues(alpha: 0.18)
                        : c.divider.withValues(alpha: 0.25),
                    child: Icon(
                      unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: unlocked ? tealAccent : c.accentGold,
                    ),
                  ),
                  title: Text(
                    m['title'] as String,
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
                            color: (isMidterm ? tealAccent : c.accentPurple).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isMidterm ? tealAccent : c.accentPurple,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: isMidterm ? tealAccent : c.accentPurple,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          m['sub'] as String,
                          style: TextStyle(color: c.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isFree
                          ? tealAccent.withValues(alpha: 0.16)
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
                            ? tealAccent
                            : unlocked
                                ? c.accentSuccess
                                : c.accentGoldText,
                      ),
                    ),
                  ),
                  onTap: () => _handleChapterTap(context, m),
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
    Map<String, dynamic> m,
  ) async {
    final chNum = m['num'] as int;
    final unlocked = AccessPolicy.canAccessChapter('ANTH 1012', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/anth_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

      if (decoded.containsKey('chapter')) {
        final chapterMap = decoded['chapter'] as Map<String, dynamic>;
        chapterMap['course_code'] = 'ANTH 1012';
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
            content: Text('Unit $chNum coming in Batch 2!'),
            backgroundColor: const Color(0xFF14183E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFF14B8A6), width: 1.0),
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
      accentColor: const Color(0xFF14B8A6),
      buttonForegroundColor: Colors.black,
    );
  }
}
