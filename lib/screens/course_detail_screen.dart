import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/eagle_glass.dart';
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
  final VoidCallback? onBack;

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
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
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

    return EagleAmbientBackground(
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            CourseBreadcrumbHeader(
              courseCode: 'PHIL 1011',
              courseTitle: 'Logic & Critical Thinking',
              accentColor: c.accentCyan,
              onBack: onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
        EagleGlassCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 20,
          enableBlur: true,
          accentColor: c.accentCyan,
          topColor: c.isLight
              ? c.accentCyan.withValues(alpha: 0.14)
              : const Color(0xFF1E3A8A).withValues(alpha: 0.52),
          bottomColor: c.isLight
              ? Colors.white.withValues(alpha: 0.72)
              : const Color(0xFF311B6B).withValues(alpha: 0.52),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🏛️ Haramaya University — PHIL 1011',
                style: TextStyle(
                  color: c.accentCyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Logic and Critical Thinking',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                '🏆 Includes Verbatim Patrick Hurley Exercises + Past HU Midterms, Finals & 30% Placement COC Traps.',
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Cram Sheet & Timed Mock Exam Banner (Split into Mid Ch 1-3, Final Ch 4-6 & COC)
        EagleGlassCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 16,
          borderWidth: 1.4,
          accentColor: c.accentCyan,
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
          child: Row(
            children: [
              Icon(Icons.bolt_rounded, color: c.accentCyan, size: 32),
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
                      style: TextStyle(
                        color: c.textPrimary,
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
                      style: TextStyle(color: c.accentCyan, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: c.accentCyan, size: 16),
            ],
          ),
        ),
        const SizedBox(height: 16),

        ...chapters.map((ch) {
          final chNum = ch['num'] as int;
          final isFree = AccessPolicy.isChapterFree('PHIL 1011', chNum);
          final unlocked = AccessPolicy.canAccessChapter('PHIL 1011', chNum, isPremium);
          final badge = AccessPolicy.badgeLabel('PHIL 1011', chNum, isPremium);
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
                child: Text(
                  ch['sub'] as String,
                  style: TextStyle(color: c.textSecondary, fontSize: 12),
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
            ),
          ],
        ),
  ),
  );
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