import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import 'chapter_learning_screen.dart';

class PsychologyCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;

  const PsychologyCourseScreen({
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

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // 🏛️ Header Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF3B0764), Color(0xFF1E1B4B)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF00F0FF).withValues(alpha: 0.5),
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🏛️ Haramaya University — PSYC 1011',
                style: TextStyle(
                  color: Color(0xFF00F0FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'General Psychology',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 6),
              Text(
                '🏛️ Haramaya University — PSYC 1011 • Midterm: Ch 1–5 • Final Exam: Ch 6–8 (Ch 9–10 are Assignment Only)',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 🧠 Psychology Milestone & Scope Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF151B4A), Color(0xFF0F172A)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF00F0FF), width: 1.5),
          ),
          child: Row(
            children: [
              const Icon(Icons.psychology_rounded, color: Color(0xFF00F0FF), size: 32),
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
                      style: const TextStyle(
                        color: Colors.white,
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
                      style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 10 Chapters List
        ...chapters.map((ch) {
          final chNum = ch['num'] as int;
          final isFree = AccessPolicy.isChapterFree('PSYC 1011', chNum);
          final unlocked = AccessPolicy.canAccessChapter('PSYC 1011', chNum, isPremium);
          final badge = AccessPolicy.badgeLabel('PSYC 1011', chNum, isPremium);

          return Card(
            color: const Color(0xFF151B4A),
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: unlocked
                    ? const Color(0xFF00F0FF).withValues(alpha: 0.5)
                    : Colors.white12,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: unlocked
                    ? const Color(0xFF00F0FF).withValues(alpha: 0.2)
                    : Colors.white10,
                child: Icon(
                  unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                  color: unlocked ? const Color(0xFF00F0FF) : Colors.amber,
                ),
              ),
              title: Text(
                ch['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold),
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
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFF59E0B), width: 1.0),
                        ),
                        child: Text(
                          ch['badge'] as String,
                          style: const TextStyle(
                            color: Color(0xFFFBBF24),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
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
                      ? const Color(0xFF00F0FF).withValues(alpha: 0.2)
                      : unlocked
                          ? const Color(0xFF22C55E).withValues(alpha: 0.2)
                          : const Color(0xFFF59E0B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: isFree
                        ? const Color(0xFF00F0FF)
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
        Container(
          margin: const EdgeInsets.only(top: 8, bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF14183E).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white12),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Colors.white54, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Chapters 9 & 10 are excluded from Haramaya University\'s exam track.',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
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
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF14183E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFF00F0FF)),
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
              backgroundColor: const Color(0xFF22C55E),
              foregroundColor: Colors.black,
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
