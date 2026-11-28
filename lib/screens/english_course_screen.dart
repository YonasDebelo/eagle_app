import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class EnglishCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const EnglishCourseScreen({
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
        'title': 'Unit 1: Study Skills, Modals of Advice & Present Perfect Tense',
        'sub': 'Note-Taking vs. Note-Making, Spoken vs. Written Lecture, Skimming vs. Scanning, Vocabulary, Had Better Not, Should vs. Ought to, Advice Dialogues & Present Perfect vs. Simple Past',
        'free': true,
        'tag': '🏛️ PART I & III ON EVERY EXAM',
      },
      {
        'num': 2,
        'title': 'Unit 2: Conditionals (Types 0, I, II, III & Mixed) & Context Clues',
        'sub': 'Zero, 1st, 2nd, 3rd, Inverted & Mixed Conditionals, Context Clues (Affixes, Synonyms/Antonyms, Punctuation), McNaghten Rule, Fake News, COVID Leadership & Jean Piaget',
        'free': false,
        'tag': '🏛️ PART II & V ON EVERY EXAM',
      },
      {
        'num': 3,
        'title': 'Unit 3: Mastering All 12 English Tenses in Contrast',
        'sub': 'Present Simple vs. Continuous, Non-Continuous State Verbs, Past Simple vs. Past Perfect (Past-Before-Past), Future Forms, Mursi Tenses & Awramba Egalitarian Community Vocabulary',
        'free': false,
        'tag': '🎓 HIGH-YIELD GRAMMAR',
      },
      {
        'num': 4,
        'title': 'Unit 4: Denotative vs. Connotative Meaning & Phrasal Verbs',
        'sub': 'Denotation vs. Positive/Negative Connotation, Academic Idioms, Separable & Inseparable Phrasal Verbs, Morphological Affixation Rules, and Reading Synthesis Strategies',
        'free': false,
        'tag': '🎓 VOCABULARY & PHRASAL VERBS',
      },
      {
        'num': 5,
        'title': 'Unit 5: Active & Passive Voice, Collocations, Reported Speech & 4 Writing Types',
        'sub': 'Active vs. Passive Voice in Academic Contexts, High-Frequency Academic Collocations, Direct to Indirect Reported Speech Tense Shift Rules, and 4 Writing Discourse Types',
        'free': false,
        'tag': '🎓 PART IV & II ON EVERY EXAM',
      },
    ];

    final c = EagleColors.of(context);
    final blueAccent = c.isLight ? const Color(0xFF2563EB) : const Color(0xFF60A5FA);
    return EagleAmbientBackground(
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            CourseBreadcrumbHeader(
              courseCode: 'FLEN 1011',
              courseTitle: 'Communicative English Skills I',
              accentColor: blueAccent,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
            // 🇬🇧 Header Banner
            EagleGlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 20,
              enableBlur: true,
              accentColor: blueAccent,
              topColor: c.isLight
                  ? blueAccent.withValues(alpha: 0.14)
                  : const Color(0xFF1E3A8A).withValues(alpha: 0.55),
              bottomColor: c.isLight
                  ? Colors.white.withValues(alpha: 0.72)
                  : EagleGlassColors.surfaceBottom.withValues(alpha: 0.65),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🇬🇧 Haramaya University — FLEN 1011',
                    style: TextStyle(
                      color: blueAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Communicative English Language Skills I',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '🇬🇧 Haramaya University — FLEN 1011: Communicative English Language Skills I (5 Language & Grammar Units • 4 Verbatim HU Final Exams: Sep 2021, Mar 2021, Jun 2020 & Feb 2020)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 🇬🇧 Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: blueAccent,
              child: Row(
                children: [
                  Icon(Icons.school_rounded, color: blueAccent, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == EagleLang.om
                              ? '🔥 Moojulii Dandeettii Afaan Ingiliffaa (FLEN 1011)'
                              : (lang == EagleLang.am
                                  ? '🔥 የመግባቢያ እንግሊዝኛ ቋንቋ ክህሎቶች I ሞጁል (FLEN 1011)'
                                  : '🔥 MoSHE Communicative English Skills I (5 Units)'),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lang == EagleLang.om
                              ? 'Units 1–5 • Qormaata Yuunivarsiitii Haramaayaa (Sep 2021, Mar 2021, Jun 2020 & Feb 2020)!'
                              : (lang == EagleLang.am
                                  ? 'ክፍል 1–5 • የተረጋገጡ የሐረማያ ዩኒቨርሲቲ ፈተናዎች (ሴፕቴምበር 2021፣ ማርች 2021፣ ጁን 2020 እና ፌብሩዋሪ 2020)!'
                                  : 'Units 1–5 • 4 Verbatim HU Final Exams (Sep 2021, Mar 2021, Jun 2020 & Feb 2020)!'),
                          style: TextStyle(color: blueAccent, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            CourseMockExamBanner(
              courseCode: 'FLEN 1011',
              courseTitle: 'Communicative English Skills I',
              lang: lang,
              isPremium: isPremium,
              onUnlockPremium: onUnlockPremium,
              onEarnEis: onEarnEis,
              accentColor: blueAccent,
            ),
            const SizedBox(height: 16),

            // 5 Units List
            ...chapters.map((ch) {
              final chNum = ch['num'] as int;
              final isFree = AccessPolicy.isChapterFree('FLEN 1011', chNum);
              final unlocked = AccessPolicy.canAccessChapter('FLEN 1011', chNum, isPremium);
              final badge = AccessPolicy.badgeLabel('FLEN 1011', chNum, isPremium);
              final tag = ch['tag'] as String;
              final isHighYield = tag.contains('PART') || tag.contains('HIGH-YIELD');

              return EagleGlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                borderRadius: 16,
                accentColor: unlocked ? blueAccent : null,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: unlocked
                        ? blueAccent.withValues(alpha: 0.18)
                        : c.divider.withValues(alpha: 0.25),
                    child: Icon(
                      unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: unlocked ? blueAccent : c.accentGold,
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
                            color: (isHighYield ? blueAccent : c.accentPurple).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isHighYield ? blueAccent : c.accentPurple,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: isHighYield ? blueAccent : c.accentPurple,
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
                          ? blueAccent.withValues(alpha: 0.16)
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
                            ? blueAccent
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
    final unlocked = AccessPolicy.canAccessChapter('FLEN 1011', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/engl_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

      if (decoded.containsKey('chapter')) {
        final chapterMap = decoded['chapter'] as Map<String, dynamic>;
        chapterMap['course_code'] = 'FLEN 1011';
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
            content: Text('Unit $chNum coming in next batch!'),
            backgroundColor: const Color(0xFF14183E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFF3B82F6), width: 1.0),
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
      accentColor: const Color(0xFF3B82F6),
      buttonForegroundColor: Colors.white,
    );
  }
}
