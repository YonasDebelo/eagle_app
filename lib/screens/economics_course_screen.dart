import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import 'chapter_learning_screen.dart';

class EconomicsCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;

  const EconomicsCourseScreen({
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
        'title': 'Chapter 1: Basics of Economics (Scarcity, PPF, Economic Systems & Circular Flow)',
        'sub': 'Central Problem of Scarcity, Micro vs Macro, Positive vs Normative, Factors of Production, Opportunity Cost, Concave PPF & Circular Flow Model',
        'free': true,
        'tag': '🏛️ MIDTERM',
      },
      {
        'num': 2,
        'title': 'Chapter 2: Theory of Demand and Supply (Elasticity & Market Equilibrium)',
        'sub': 'Law of Demand/Supply, Market Demand Summation, Normal/Inferior Goods, Price/Income/Cross Elasticity, Equilibrium & Price Controls',
        'free': false,
        'tag': '🏛️ MIDTERM (#1 Weight)',
      },
      {
        'num': 3,
        'title': 'Chapter 3: Theory of Consumer Behaviour (Cardinal & Ordinal Utility / Indifference Curves)',
        'sub': 'Cardinal Utility & Law of Diminishing MU, Equi-Marginal Principle, Ordinal Indifference Curves, MRS Derivation, Budget Line & Tangency Optimum',
        'free': false,
        'tag': '🏛️ MIDTERM / FINAL',
      },
      {
        'num': 4,
        'title': 'Chapter 4: The Theory of Production and Cost (Short-Run Stages & Cost Curves)',
        'sub': 'Production Functions, Law of Diminishing Returns, Stages I–III of Production, Short-Run Cost Curves (TC, ATC, AVC, MC) & Long-Run Economies of Scale',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
      {
        'num': 5,
        'title': 'Chapter 5: Market Structure (Perfect Competition, Monopoly, Monopolistic & Oligopoly)',
        'sub': 'Perfect Competition (P = MR = MC), Monopoly Profit Maximization & Deadweight Loss, Price Discrimination, Monopolistic Competition & Oligopoly Kinked Demand',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 6,
        'title': 'Chapter 6: Fundamental Concepts of Macroeconomics (GDP/GNP, Business Cycle, Inflation & Policy)',
        'sub': 'Nominal vs Real GDP, Expenditure & Income Approaches, Business Cycle Phases, Unemployment Types, CPI & Inflation, and Fiscal & Monetary Policy',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // 📈 Header Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF064E3B), Color(0xFF0F172A)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.6),
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📈 Haramaya University — ECON 1011',
                style: TextStyle(
                  color: Color(0xFF34D399),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Introduction to Economics',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 6),
              Text(
                '📈 Haramaya University — ECON 1011: Introduction to Economics (6 Chapters • Midterm: Ch 1–3 • Final Exam: Ch 4–6 • Stamped HU College of Business & Economics Past Exams)',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 📈 Milestone & Scope Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF065F46), Color(0xFF022C22)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF10B981), width: 1.5),
          ),
          child: Row(
            children: [
              const Icon(Icons.trending_up_rounded, color: Color(0xFF34D399), size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang == EagleLang.om
                          ? '🔥 Moojulii Ikonoomiksii Waliigalaa (ECON 1011)'
                          : (lang == EagleLang.am
                              ? '🔥 መግቢያ ወደ ኢኮኖሚክስ ሞጁል (ECON 1011)'
                              : '🔥 MoSHE Introduction to Economics (6 Chapters)'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lang == EagleLang.om
                          ? 'Midterm (Boq 1–3) • Final Exam (Boq 4–6) • Qormaata Yuunivarsiitii Haramaayaa!'
                          : (lang == EagleLang.am
                              ? 'ሚድተርም (ምዕ 1–3) • ፋይናል ፈተና (ምዕ 4–6) • የተረጋገጡ የሐረማያ ፈተናዎች!'
                              : 'Midterm (Ch 1–3) • Final Exam (Ch 4–6) • Verified HU CBE Past Exams!'),
                      style: const TextStyle(color: Color(0xFFA7F3D0), fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 6 Chapters List
        ...chapters.map((ch) {
          final chNum = ch['num'] as int;
          final isFree = AccessPolicy.isChapterFree('ECON 1011', chNum);
          final unlocked = AccessPolicy.canAccessChapter('ECON 1011', chNum, isPremium);
          final badge = AccessPolicy.badgeLabel('ECON 1011', chNum, isPremium);
          final tag = ch['tag'] as String;
          final isMidterm = tag.contains('MIDTERM');

          return Card(
            color: const Color(0xFF14183E),
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: unlocked
                    ? const Color(0xFF10B981).withValues(alpha: 0.5)
                    : Colors.white12,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: unlocked
                    ? const Color(0xFF059669).withValues(alpha: 0.25)
                    : Colors.white10,
                child: Icon(
                  unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                  color: unlocked ? const Color(0xFF34D399) : Colors.amber,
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
                        color: isMidterm
                            ? const Color(0xFF059669).withValues(alpha: 0.2)
                            : const Color(0xFFA855F7).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isMidterm ? const Color(0xFF10B981) : const Color(0xFFA855F7),
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          color: isMidterm ? const Color(0xFFA7F3D0) : const Color(0xFFC084FC),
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
                      ? const Color(0xFF059669).withValues(alpha: 0.25)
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
                        ? const Color(0xFFA7F3D0)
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
    final unlocked = AccessPolicy.canAccessChapter('ECON 1011', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/econ_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

      if (decoded.containsKey('chapter')) {
        final chapterMap = decoded['chapter'] as Map<String, dynamic>;
        chapterMap['course_code'] = 'ECON 1011';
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
            content: Text('Chapter $chNum coming in next batch!'),
            backgroundColor: const Color(0xFF14183E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFF10B981), width: 1.0),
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
          side: const BorderSide(color: Color(0xFF10B981)),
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
              backgroundColor: const Color(0xFF10B981),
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
