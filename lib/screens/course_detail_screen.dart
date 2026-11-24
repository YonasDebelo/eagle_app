import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import 'chapter_learning_screen.dart';
import 'logic_cram_and_mock_screen.dart';

class CourseDetailScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final VoidCallback? onOpenChapter1;
  final Map<String, dynamic>? chapterData;
  final Map<String, dynamic>? chapter2Data;
  final Map<String, dynamic>? chapter3Data;
  final Map<String, dynamic>? chapter4Data;
  final Map<String, dynamic>? chapter5Data;
  final Map<String, dynamic>? chapter6Data;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;

  const CourseDetailScreen({
    super.key,
    required this.lang,
    required this.isPremium,
    required this.onUnlockPremium,
    this.onOpenChapter1,
    this.chapterData,
    this.chapter2Data,
    this.chapter3Data,
    this.chapter4Data,
    this.chapter5Data,
    this.chapter6Data,
    this.onEarnEis,
    this.onLangChanged,
  });

  @override
  Widget build(BuildContext context) {
    final chapters = [
      {
        'num': 1,
        'title': 'Chapter 1: Introducing Philosophy',
        'sub': 'Meaning, 5 Features, Metaphysics, Epistemology, Axiology & HU Traps',
        'free': true,
      },
      {
        'num': 2,
        'title': 'Chapter 2: Basic Concepts of Logic',
        'sub': 'Arguments, Premises, Deduction vs. Induction, Validity & Soundness',
        'free': false,
      },
      {
        'num': 3,
        'title': 'Chapter 3: Logic and Language',
        'sub': 'Cognitive/Emotive Meaning, Intension/Extension & Definitions',
        'free': false,
      },
      {
        'num': 4,
        'title': 'Chapter 4: Basic Concepts of Critical Thinking',
        'sub': 'Standards, Principles of Good Argument & Barriers (Egocentrism/Sociocentrism)',
        'free': false,
      },
      {
        'num': 5,
        'title': 'Chapter 5: Informal Fallacies (22 Fallacies)',
        'sub': 'Relevance, Weak Induction, Presumption, Ambiguity & Grammatical Analogy',
        'free': false,
      },
      {
        'num': 6,
        'title': 'Chapter 6: Categorical Propositions',
        'sub': 'Venn Diagrams, Square of Opposition, Conversion, Obversion & Contraposition',
        'free': false,
      },
    ];

    return Material(
      color: Colors.transparent,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E3A8A), Color(0xFF4C1D95)],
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
                '🏛️ Haramaya University — PHIL 1011',
                style: TextStyle(
                  color: Color(0xFF00F0FF),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Logic and Critical Thinking',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 6),
              Text(
                '🏆 Includes Verbatim Patrick Hurley Exercises + Past HU Midterms, Finals & 30% Placement COC Traps.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Cram Sheet & Timed Mock Exam Banner (Split into Mid Ch 1-3, Final Ch 4-6 & COC)
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => LogicCramAndMockScreen(
                  lang: lang,
                  onEarnEis: onEarnEis ?? (_) {},
                ),
              ),
            );
          },
          child: Container(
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
                const Icon(Icons.bolt_rounded, color: Color(0xFF00F0FF), size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang == EagleLang.om
                            ? '🔥 Cuunfaa Qormaataa fi Mock (Mid / Final / COC)'
                            : (lang == EagleLang.am
                                ? '🔥 የፈተና ማጠቃለያ እና የሙከራ ፈተና (ሚድ / ፋይናል / COC)'
                                : '🔥 Exam Cram Notes & Timed Mock (Mid / Final / COC)'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lang == EagleLang.om
                            ? 'Mid (Boq 1–3), Final (Boq 4–6) fi COC addaan fo\'ameera!'
                            : (lang == EagleLang.am
                                ? 'ለሚድ (ምዕ 1–3)፣ ለፋይናል (ምዕ 4–6) እና ለCOC ለየብቻ የተዘጋጀ!'
                                : 'Split strictly into Midterm (Ch 1–3), Final (Ch 4–6) & COC!'),
                        style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF00F0FF), size: 16),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        ...chapters.map((ch) {
          final chNum = ch['num'] as int;
          final isFree = AccessPolicy.isChapterFree('PHIL 1011', chNum);
          final unlocked = AccessPolicy.canAccessChapter('PHIL 1011', chNum, isPremium);
          final badge = AccessPolicy.badgeLabel('PHIL 1011', chNum, isPremium);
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
                child: Text(
                  ch['sub'] as String,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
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
              onTap: () async {
                if (!unlocked) {
                  _showSemesterPassModal(context);
                  return;
                }
                try {
                  final assetPath = 'assets/data/logic_chapter_${chNum}_trilingual.json';
                  final data = await ChapterRepository.instance.loadChapter(assetPath);
                  if (context.mounted) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChapterLearningScreen(
                          data: data,
                          lang: lang,
                          onLangChanged: onLangChanged ?? (_) {},
                          onEarnEis: onEarnEis ?? (_) {},
                          initialTab: 0,
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  debugPrint('Error loading Logic Chapter $chNum: $e');
                }
              },
            ),
          );
        }),
      ],
    ),
  );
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