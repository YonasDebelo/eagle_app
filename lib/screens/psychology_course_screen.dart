import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class PsychologyCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const PsychologyCourseScreen({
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
        'title': 'Chapter 1: Essence of Psychology',
        'sub': 'Definition, 4 Goals, Wundt 1879, 6 Modern Perspectives, 10 Subfields & Research Methods',
        'free': true,
      },
      {
        'num': 2,
        'title': 'Chapter 2: Learning and Theories of Learning',
        'sub': 'Classical, Operant & Social Learning, Pavlov, Thorndike, Skinner & Bandura',
        'free': false,
      },
      {
        'num': 3,
        'title': 'Chapter 3: Memory and Forgetting',
        'sub': 'Sensory, STM & LTM, Encoding, Storage, Retrieval, Interference & Decay',
        'free': false,
      },
      {
        'num': 4,
        'title': 'Chapter 4: Motivation and Emotions',
        'sub': 'Intrinsic & Extrinsic Motivation, Maslow Hierarchy of Needs & Theories of Emotion',
        'free': false,
      },
      {
        'num': 5,
        'title': 'Chapter 5: Personality',
        'sub': 'Psychoanalytic (Id, Ego, Superego), Trait Theories, Humanistic & Big Five Traits',
        'free': false,
      },
      {
        'num': 6,
        'title': 'Chapter 6: Psychological Disorders and Treatment Techniques',
        'sub': 'Anxiety, Mood, Somatoform Disorders, Psychotherapy & Biomedical Treatments',
        'free': false,
      },
      {
        'num': 7,
        'title': 'Chapter 7: Introduction to Life Skills',
        'sub': 'Definition, Need, Classifications, Self-Awareness, Self-Esteem & Self-Confidence',
        'free': false,
      },
      {
        'num': 8,
        'title': 'Chapter 8: Intra-Personal and Interpersonal Skills',
        'sub': 'Self-Concept, Emotional Intelligence, Assertiveness & Conflict Management',
        'free': false,
      },
    ];

    return EagleAmbientBackground(
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            CourseBreadcrumbHeader(
              courseCode: 'PSYC 1011',
              courseTitle: 'General Psychology',
              accentColor: const Color(0xFFA855F7),
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
            // 🏛️ Header Banner
            EagleGlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 20,
              enableBlur: true,
              accentColor: c.accentPurple,
              topColor: c.isLight
                  ? c.accentPurple.withValues(alpha: 0.14)
                  : const Color(0xFF3B0764).withValues(alpha: 0.55),
              bottomColor: c.isLight
                  ? Colors.white.withValues(alpha: 0.72)
                  : EagleGlassColors.surfaceBottom.withValues(alpha: 0.65),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🏛️ Haramaya University — PSYC 1011',
                    style: TextStyle(
                      color: c.accentPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'General Psychology',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '🏛️ Haramaya University — PSYC 1011 • Midterm: Ch 1–5 • Final Exam: Ch 6–8 (Ch 9–10 are Assignment Only)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 🧠 Psychology Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: c.accentCyan,
              child: Row(
                children: [
                  Icon(Icons.psychology_rounded, color: c.accentCyan, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang == EagleLang.om
                              ? '🔥 Moojulii Saayikooloojii fi Dandeettii Jireenyaa'
                              : (lang == EagleLang.am
                                  ? '🔥 የሥነ-ልቦና እና የሕይወት ክህሎት ሞጁል'
                                  : '🔥 MoSHE General Psychology & Life Skills (10 Chapters)'),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lang == EagleLang.om
                              ? 'Mid (Boq 1–5) • Final (Boq 6–8) • Boq 9–10 Asayimantii Qofa!'
                              : (lang == EagleLang.am
                                  ? 'ሚድ (ምዕ 1–5) • ፋይናል (ምዕ 6–8) • ምዕ 9–10 አሳይመንት ብቻ!'
                                  : 'Midterm (Ch 1–5) • Final (Ch 6–8) • Ch 9–10 Assignment Only!'),
                          style: TextStyle(color: c.accentCyan, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            CourseMockExamBanner(
              courseCode: 'PSYC 1011',
              courseTitle: 'General Psychology',
              lang: lang,
              isPremium: isPremium,
              onUnlockPremium: onUnlockPremium,
              onEarnEis: onEarnEis,
              accentColor: const Color(0xFFA855F7),
            ),
            const SizedBox(height: 16),

            // 10 Chapters List
            ...chapters.map((ch) {
              final chNum = ch['num'] as int;
              final isFree = AccessPolicy.isChapterFree('PSYC 1011', chNum);
              final unlocked = AccessPolicy.canAccessChapter('PSYC 1011', chNum, isPremium);
              final badge = AccessPolicy.badgeLabel('PSYC 1011', chNum, isPremium);

              return EagleGlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                borderRadius: 16,
                accentColor: unlocked ? c.accentCyan : null,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: unlocked
                        ? c.accentCyan.withValues(alpha: 0.18)
                        : c.divider.withValues(alpha: 0.25),
                    child: Icon(
                      unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: unlocked ? c.accentCyan : c.accentGold,
                    ),
                  ),
                  title: Text(
                    ch['title'] as String,
                    style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (ch['badge'] != null) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: c.accentGold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: c.accentGold, width: 1.0),
                            ),
                            child: Text(
                              ch['badge'] as String,
                              style: TextStyle(
                                color: c.accentGoldText,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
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
                          ? c.accentCyan.withValues(alpha: 0.16)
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
                            ? c.accentCyan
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
            EagleGlassCard(
              margin: const EdgeInsets.only(top: 8, bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              borderRadius: 14,
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: c.textMuted, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Chapters 9 & 10 are excluded from Haramaya University\'s exam track.',
                      style: TextStyle(color: c.textSecondary, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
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
    final unlocked = AccessPolicy.canAccessChapter('PSYC 1011', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/psyc_chapter_${chNum}_trilingual.json';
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
              side: const BorderSide(color: Color(0xFF00F0FF), width: 1.0),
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
      accentColor: EagleGlassColors.cyan,
      buttonForegroundColor: Colors.black,
    );
  }
}
