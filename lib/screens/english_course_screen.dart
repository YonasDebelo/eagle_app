import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import 'chapter_learning_screen.dart';

class EnglishCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;

  const EnglishCourseScreen({
    super.key,
    required this.lang,
    required this.isPremium,
    required this.onUnlockPremium,
    this.onEarnEis,
    this.onLangChanged,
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

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // 🇬🇧 Header Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.6),
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🇬🇧 Haramaya University — FLEN 1011',
                style: TextStyle(
                  color: Color(0xFF60A5FA),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Communicative English Language Skills I',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 6),
              Text(
                '🇬🇧 Haramaya University — FLEN 1011: Communicative English Language Skills I (5 Language & Grammar Units • 4 Verbatim HU Final Exams: Sep 2021, Mar 2021, Jun 2020 & Feb 2020)',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 🇬🇧 Milestone & Scope Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E40AF), Color(0xFF172554)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF3B82F6), width: 1.5),
          ),
          child: Row(
            children: [
              const Icon(Icons.school_rounded, color: Color(0xFF60A5FA), size: 32),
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
                      style: const TextStyle(
                        color: Colors.white,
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
                      style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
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

          return Card(
            color: const Color(0xFF14183E),
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: unlocked
                    ? const Color(0xFF3B82F6).withValues(alpha: 0.5)
                    : Colors.white12,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: unlocked
                    ? const Color(0xFF1D4ED8).withValues(alpha: 0.25)
                    : Colors.white10,
                child: Icon(
                  unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                  color: unlocked ? const Color(0xFF60A5FA) : Colors.amber,
                ),
              ),
              title: Text(
                ch['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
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
                        color: isHighYield
                            ? const Color(0xFF1D4ED8).withValues(alpha: 0.2)
                            : const Color(0xFFA855F7).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isHighYield ? const Color(0xFF3B82F6) : const Color(0xFFA855F7),
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          color: isHighYield ? const Color(0xFF93C5FD) : const Color(0xFFC084FC),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      ch['sub'] as String,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isFree
                      ? const Color(0xFF1D4ED8).withValues(alpha: 0.25)
                      : unlocked
                          ? const Color(0xFF22C55E).withValues(alpha: 0.25)
                          : const Color(0xFFF59E0B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: isFree
                        ? const Color(0xFF93C5FD)
                        : unlocked
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFFBBF24),
                  ),
                ),
              ),
              onTap: () => _handleChapterTap(context, ch),
            ),
          );
        }),
      ],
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
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF14183E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFF3B82F6)),
        ),
        title: const Text('🦅 Unlock Full EAGLE Semester Pass'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AccessPolicy.premiumModalCopy,
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            SizedBox(height: 14),
            Text('💳 Semester Fee: 150 ETB (One-Time)'),
            Text('📱 Telebirr / CBE Birr Ref: EAGLE-HU-8492'),
            Text('🔒 Bound to Device Hardware ID (Offline-Ready)'),
            Text('✈️ ${AccessPolicy.vipTelegramInfoText}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              onUnlockPremium();
              Navigator.pop(context);
            },
            child: const Text('Simulate Admin Approval (Unlock Demo)'),
          ),
        ],
      ),
    );
  }
}
