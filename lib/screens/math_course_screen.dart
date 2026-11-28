import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import '../theme/eagle_theme.dart';
import '../widgets/course_breadcrumb_header.dart';
import '../widgets/course_mock_exam_banner.dart';
import '../widgets/eagle_glass.dart';
import 'chapter_learning_screen.dart';

class MathCourseScreen extends StatefulWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;
  final VoidCallback? onBack;

  const MathCourseScreen({
    super.key,
    required this.lang,
    required this.isPremium,
    required this.onUnlockPremium,
    this.onEarnEis,
    this.onLangChanged,
    this.onBack,
  });

  @override
  State<MathCourseScreen> createState() => _MathCourseScreenState();
}

class _MathCourseScreenState extends State<MathCourseScreen> {
  bool _isSocialScience = false;

  @override
  Widget build(BuildContext context) {
    final naturalChapters = [
      {
        'num': 1,
        'course_code': 'MATH 1011',
        'asset': 'assets/data/math_chapter_1_trilingual.json',
        'title': 'Chapter 1: Propositional Logic and Set Theory',
        'sub': 'Propositions, Connectives (¬, ∧, ∨, ⇒, ⇔), Truth Tables, Quantifiers (∀, ∃), Rules of Inference & Set Theory (P(A), Symmetric Diff Δ)',
        'free': true,
        'tag': '🏛️ MIDTERM (55%)',
      },
      {
        'num': 2,
        'course_code': 'MATH 1011',
        'asset': 'assets/data/math_chapter_2_trilingual.json',
        'title': 'Chapter 2: The Real and Complex Number Systems',
        'sub': 'Natural Numbers ℕ, Well-Ordering, GCF & LCM, Induction, Repeating Decimals, lub/glb of ℝ, Complex Numbers ℂ & De Moivre',
        'free': false,
        'tag': '🏛️ MIDTERM (45%)',
      },
      {
        'num': 3,
        'course_code': 'MATH 1011',
        'asset': 'assets/data/math_chapter_3_trilingual.json',
        'title': 'Chapter 3: Functions (Relations, Polynomials, Rational, Exp/Log, Trig & Hyperbolic)',
        'sub': 'Relations, Domain & Range, Inverses, Polynomial Roots, Rational Asymptotes, Exp/Log, Trigonometric & Hyperbolic Identities',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 4,
        'course_code': 'MATH 1011',
        'asset': 'assets/data/math_chapter_4_trilingual.json',
        'title': 'Chapter 4: Analytic Geometry (Lines, Circles, Parabolas, Ellipses & Hyperbolas)',
        'sub': 'Distance Formula, Lines, Conic Sections: Circles, Parabolas, Ellipses & Hyperbolas, Standard Equations & Eccentricity',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
    ];

    final socialChapters = [
      {
        'num': 1,
        'course_code': 'MATH 1011-SS',
        'asset': 'assets/data/math_chapter_1_trilingual.json',
        'title': 'Chapter 1: Propositional Logic and Set Theory',
        'sub': 'Propositions, Connectives (¬, ∧, ∨, ⇒, ⇔), Truth Tables, Quantifiers (∀, ∃), Rules of Inference & Set Operations (Shared Core Foundation)',
        'free': true,
        'tag': '🏛️ MIDTERM (Shared)',
      },
      {
        'num': 2,
        'course_code': 'MATH 1011-SS',
        'asset': 'assets/data/math_chapter_3_trilingual.json',
        'title': 'Chapter 2: Functions, Linear & Quadratic Equations',
        'sub': 'Relations, Function Inverses, Linear & Quadratic Equations, Polynomial Roots, Rational & Exponential Models in Economics & Business',
        'free': false,
        'tag': '🏛️ MIDTERM / FINAL',
      },
      {
        'num': 3,
        'course_code': 'MATH 1011-SS',
        'asset': 'assets/data/math_ss_chapter_3_trilingual.json',
        'title': 'Chapter 3: Matrices, Determinants & Systems of Linear Equations',
        'sub': 'Matrix Algebra, Transpose, REF/RREF & Rank, Determinants (det(cA) = cⁿ det(A)), Adjoint/Inverse & Solving Systems via Cramer\'s Rule',
        'free': false,
        'tag': '🎓 FINAL EXAM (Social)',
      },
      {
        'num': 4,
        'course_code': 'MATH 1011-SS',
        'asset': 'assets/data/math_ss_chapter_4_trilingual.json',
        'title': 'Chapter 4: Introduction to Calculus (Limits, Derivatives & Integrals)',
        'sub': 'Limits (0/0, Squeeze, Euler (1+1/x)ˣ), IVT Continuity, Derivative Rules, Tangents, Marginal Cost/Revenue & Integrals by Substitution/Parts',
        'free': false,
        'tag': '🎓 FINAL EXAM (Social)',
      },
    ];

    final c = EagleColors.of(context);
    final chapters = _isSocialScience ? socialChapters : naturalChapters;
    final activeAccent = _isSocialScience ? c.accentPurple : c.accentCyan;

    return EagleAmbientBackground(
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            CourseBreadcrumbHeader(
              courseCode: _isSocialScience ? 'MATH 1011-SS' : 'MATH 1011',
              courseTitle: _isSocialScience
                  ? 'Mathematics for Social Sciences'
                  : 'Mathematics for Natural Sciences',
              accentColor: activeAccent,
              onBack: widget.onBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
            // 📐 Header Banner
            EagleGlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 20,
              enableBlur: true,
              accentColor: activeAccent,
              topColor: c.isLight
                  ? activeAccent.withValues(alpha: 0.14)
                  : (_isSocialScience ? const Color(0xFF4C1D95) : const Color(0xFF0C4A6E))
                      .withValues(alpha: 0.55),
              bottomColor: c.isLight
                  ? Colors.white.withValues(alpha: 0.72)
                  : EagleGlassColors.surfaceBottom.withValues(alpha: 0.65),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isSocialScience
                        ? '⚖️ Haramaya University — MATH 1011-SS'
                        : '📐 Haramaya University — MATH 1011',
                    style: TextStyle(
                      color: activeAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isSocialScience
                        ? 'Mathematics for Social Sciences'
                        : 'Mathematics for Natural Sciences',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: c.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isSocialScience
                        ? '⚖️ Haramaya University — MATH 1011-SS: Mathematics for Social Sciences (4 Chapters • Midterm: Ch 1–2 • Final Exam: Ch 3–4 • Verified HU Past Exams & Tutorials)'
                        : '📐 Haramaya University — MATH 1011: Mathematics for Natural Sciences (4 Chapters • Midterm: Ch 1–2 • Final Exam: Ch 3–4 • Verified HU Past Exams & Tutorials)',
                    style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 🔬 / ⚖️ 2-Pill Stream Selector
            EagleGlassCard(
              padding: const EdgeInsets.all(4),
              borderRadius: 14,
              accentColor: c.accentCyan,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (_isSocialScience) setState(() => _isSocialScience = false);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: !_isSocialScience
                              ? const Color(0xFF0284C7)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: !_isSocialScience
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF0284C7).withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            '🔬 Natural Science (Math 1011)',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: !_isSocialScience ? Colors.white : c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (!_isSocialScience) setState(() => _isSocialScience = true);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _isSocialScience
                              ? const Color(0xFF7C3AED)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _isSocialScience
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            '⚖️ Social Science (Math 1011)',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: _isSocialScience ? Colors.white : c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 📐 Milestone & Scope Card
            EagleGlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              borderWidth: 1.4,
              accentColor: activeAccent,
              child: Row(
                children: [
                  Icon(
                    _isSocialScience ? Icons.account_balance_rounded : Icons.calculate_rounded,
                    color: activeAccent,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isSocialScience
                              ? (widget.lang == EagleLang.om
                                  ? '🔥 Moojulii Herrega Saayinsii Hawaasaa (MATH 1011-SS)'
                                  : (widget.lang == EagleLang.am
                                      ? '🔥 የማህበራዊ ሳይንስ ሂሳብ ሞጁል (MATH 1011-SS)'
                                      : '🔥 MoSHE Mathematics for Social Sciences (4 Chapters)'))
                              : (widget.lang == EagleLang.om
                                  ? '🔥 Moojulii Herrega Saayinsii Uumamaa (MATH 1011)'
                                  : (widget.lang == EagleLang.am
                                      ? '🔥 የተፈጥሮ ሳይንስ ሂሳብ ሞጁል (MATH 1011)'
                                      : '🔥 MoSHE Mathematics for Natural Sciences (4 Chapters)')),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isSocialScience
                              ? (widget.lang == EagleLang.om
                                  ? 'Midterm (Boq 1–2) • Final Exam (Boq 3–4: Maatiriksii & Kaalkulasii) • Yuunivarsiitii Haramaayaa!'
                                  : (widget.lang == EagleLang.am
                                      ? 'ሚድተርም (ምዕ 1–2) • ፋይናል ፈተና (ምዕ 3–4፡ ማትሪክስ እና ካልኩለስ) • የሐረማያ ፈተናዎች!'
                                      : 'Midterm (Ch 1–2) • Final Exam (Ch 3–4: Matrices & Calculus) • Verified HU Exams!'))
                              : (widget.lang == EagleLang.om
                                  ? 'Midterm (Boq 1–2: 100%) • Final Exam (Boq 3–4) • Qormaata Yuunivarsiitii Haramaayaa!'
                                  : (widget.lang == EagleLang.am
                                      ? 'ሚድተርም (ምዕ 1–2፡ 100%) • ፋይናል ፈተና (ምዕ 3–4) • የተረጋገጡ የሐረማያ ፈተናዎች!'
                                      : 'Midterm (Ch 1–2: 100%) • Final Exam (Ch 3–4) • Verified HU Past Exams & Tutorials!')),
                          style: TextStyle(
                            color: activeAccent,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            CourseMockExamBanner(
              courseCode: _isSocialScience ? 'MATH 1011-SS' : 'MATH 1011',
              courseTitle: _isSocialScience
                  ? 'Mathematics for Social Sciences'
                  : 'Mathematics for Natural Sciences',
              lang: widget.lang,
              isPremium: widget.isPremium,
              onUnlockPremium: widget.onUnlockPremium,
              onEarnEis: widget.onEarnEis,
              accentColor: activeAccent,
            ),
            const SizedBox(height: 16),

            // 4 Chapters List
            ...chapters.map((ch) {
              final chNum = ch['num'] as int;
              final code = _isSocialScience ? 'MATH 1011 SS' : 'MATH 1011';
              final isFree = AccessPolicy.isChapterFree(code, chNum);
              final unlocked = AccessPolicy.canAccessChapter(code, chNum, widget.isPremium);
              final badge = AccessPolicy.badgeLabel(code, chNum, widget.isPremium);
              final tag = ch['tag'] as String;
              final isMidterm = tag.contains('MIDTERM');

              return EagleGlassCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                borderRadius: 16,
                accentColor: unlocked ? activeAccent : null,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: unlocked
                        ? activeAccent.withValues(alpha: 0.18)
                        : c.divider.withValues(alpha: 0.25),
                    child: Icon(
                      unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: unlocked ? activeAccent : c.accentGold,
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
                            color: (isMidterm ? c.accentCyan : c.accentPurple).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isMidterm ? c.accentCyan : c.accentPurple,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: isMidterm ? c.accentCyan : c.accentPurple,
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
                          ? activeAccent.withValues(alpha: 0.16)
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
                            ? activeAccent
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
    final code = _isSocialScience ? 'MATH 1011 SS' : 'MATH 1011';
    final unlocked = AccessPolicy.canAccessChapter(code, chNum, widget.isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = ch['asset'] as String;
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

      final isSocialCh2 = _isSocialScience && chNum == 2;
      final displayCh = isSocialCh2 ? 2 : null;
      final displayCode = isSocialCh2 ? 'MATH 1011 SS' : (ch['course_code'] as String?);

      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChapterLearningScreen(
              data: decoded,
              lang: widget.lang,
              onLangChanged: widget.onLangChanged ?? (_) {},
              onEarnEis: widget.onEarnEis ?? (_) {},
              initialTab: 0,
              displayChapterNumber: displayCh,
              displayCourseCode: displayCode,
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
              side: const BorderSide(color: Color(0xFF38BDF8), width: 1.0),
            ),
          ),
        );
      }
    }
  }

  void _showSemesterPassModal(BuildContext context) {
    showEagleSemesterPassDialog(
      context,
      onUnlockPremium: widget.onUnlockPremium,
      accentColor: const Color(0xFF38BDF8),
      buttonForegroundColor: Colors.black,
    );
  }
}
