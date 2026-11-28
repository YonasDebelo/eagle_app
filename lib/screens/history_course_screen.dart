import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class HistoryCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const HistoryCourseScreen({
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
        'title': 'Unit 1: Introduction to History, Sources & Periodization',
        'sub': 'Nature of History, Sources (Primary vs. Secondary), Historiography, Periodization & Objectivity',
        'free': true,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 2,
        'title': 'Unit 2: Human Evolution, Stone Ages & Peoples of the Horn',
        'sub': 'Hominid Evolution (Ardipithecus, Australopithecus), Stone Ages (Paleolithic, Neolithic) & Language Families',
        'free': false,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 3,
        'title': 'Unit 3: Polities, Economy and Socio-Cultural Processes to the 13th Century',
        'sub': 'Ancient States (Punt, Da\'amat, Aksum, Zagwe), Early Muslim Sultanates, Architecture & Writing Systems',
        'free': false,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 4,
        'title': 'Unit 4: Politics, Economy & Socio-Cultural Dynamics (Late 13th to early 16th C)',
        'sub': 'Restoration of Solomonic Dynasty, Territorial Expansion, Monastic Movements & External Christian-Egyptian Relations',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 5,
        'title': 'Unit 5: Politics, Economy & Socio-Cultural Dynamics (Early 16th to end of 18th C)',
        'sub': 'Wars of Ahmad Gragn, Portuguese Intervention, Oromo Population Movement & Gadaa, Gondar Period & Zemene Mesafint',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 6,
        'title': 'Unit 6: Internal Interactions & External Relations (1800-1941)',
        'sub': 'Modern State Formation & Centralization, Territorial Re-unification, Colonial Aggression & Battle of Adwa',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 7,
        'title': 'Unit 7: Internal Developments & External Relations (1941-1994)',
        'sub': 'Post-Liberation Ethiopia, Modern Administration, The 1974 Revolution, The Derg Regime & The 1991 Transition',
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
              courseCode: 'HIST 1012',
              courseTitle: 'History of Ethiopia & the Horn',
              accentColor: c.accentGold,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
            // 📜 Header Banner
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
                    '📜 Haramaya University — HIST 1012',
                    style: TextStyle(
                      color: c.accentGoldText,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'History of Ethiopia and the Horn',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '📜 Haramaya University — HIST 1012: History of Ethiopia and the Horn (7 Modules • Midterm: Units 1-3 • Final Exam: Units 4-7 • Stamped HU Exams Included)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 📜 Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: c.accentGold,
              child: Row(
                children: [
                  Icon(Icons.history_edu_rounded, color: c.accentGoldText, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == EagleLang.om
                              ? '🔥 Seenaa Itoophiyaa fi Gaanfa Afrikaa (HIST 1012)'
                              : (lang == EagleLang.am
                                  ? '🔥 የኢትዮጵያና የቀንድ አፍሪካ ታሪክ (HIST 1012)'
                                  : '🔥 MoSHE History of Ethiopia and the Horn (HIST 1012)'),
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
                                  : 'Midterm (Units 1–3) • Final Exam (Units 4–7) • Stamped HU Past Exams!'),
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
              courseCode: 'HIST 1012',
              courseTitle: 'History of Ethiopia & the Horn',
              lang: lang,
              isPremium: isPremium,
              onUnlockPremium: onUnlockPremium,
              onEarnEis: onEarnEis,
              accentColor: c.accentGold,
            ),
            const SizedBox(height: 16),

            // 7 Modules List
            ...modules.map((m) {
              final chNum = m['num'] as int;
              final isFree = AccessPolicy.isChapterFree('HIST 1012', chNum);
              final unlocked = AccessPolicy.canAccessChapter('HIST 1012', chNum, isPremium);
              final badge = AccessPolicy.badgeLabel('HIST 1012', chNum, isPremium);
              final tag = m['tag'] as String;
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
    final unlocked = AccessPolicy.canAccessChapter('HIST 1012', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/hist_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

      if (decoded.containsKey('chapter')) {
        final chapterMap = decoded['chapter'] as Map<String, dynamic>;
        chapterMap['course_code'] = 'HIST 1012';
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
            content: Text('Module $chNum coming in next batch!'),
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
