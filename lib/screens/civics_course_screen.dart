import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import 'chapter_learning_screen.dart';

class CivicsCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;

  const CivicsCourseScreen({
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
        'title': 'Chapter 1: Understanding Civics and Ethics (Minimal vs. Maximal, Ethics vs. Law & Political Culture)',
        'sub': 'Minimalist vs Maximalist Civic Education, Ethics vs Morality Theory vs Praxis, 5 Disconnections with Law, Rights & Duties Interplay, Almond & Verba 3 Political Cultures',
        'free': true,
        'tag': '🏛️ MIDTERM / FINAL',
      },
      {
        'num': 2,
        'title': 'Chapter 2: Approaches to Ethics, Theories & Moral Decision-Making (Teleology, Deontology, Virtue & Meta-Ethics)',
        'sub': 'Teleological / Utilitarian Ethics (Bentham Hedonic Calculus vs Mill Quality), Deontology (Kant Categorical Imperative & Ross 7 Prima Facie Duties), Aristotle Virtue Ethics, and Meta-Ethics',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 3,
        'title': 'Chapter 3: State, Government and Citizenship (Montevideo 1933, Hohfeld Rights & Ethiopian Nationality Law)',
        'sub': 'Montevideo 4 Elements, 4 Theories of State (Pluralist, Marxist, Leviathan, Patriarchal), Hohfeld Rights, Jus Sanguinis vs Jus Soli & Ethiopian Nationality Proclamation No. 378/2003',
        'free': false,
        'tag': '🎓 FINAL EXAM (#1 Weight)',
      },
      {
        'num': 4,
        'title': 'Chapter 4: Constitution, Democracy and Human Rights (Ethiopian Constitutions, 3 Generations of HR & Derogations)',
        'sub': 'Constitutionalism, 4 Written Constitutions (1931, 1955, 1987, 1995 FDRE), Democratization Actors, Vasak 3 Generations of HR, Derogations & Non-Derogable Rights',
        'free': false,
        'tag': '🎓 FINAL EXAM',
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // ⚖️ Header Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF78350F), Color(0xFF1E1B4B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFFBBF24).withValues(alpha: 0.6),
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '⚖️ Haramaya University — MCED 1011 / MCIE 1012',
                style: TextStyle(
                  color: Color(0xFFFDE047),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Moral and Citizenship Education',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 6),
              Text(
                '⚖️ Haramaya University — MCED 1011: Moral and Citizenship Education (4 Core Exam Modules • Dec 2021 HU Final Exam & Verified Past Papers)',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ⚖️ Milestone & Scope Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF854D0E), Color(0xFF451A03)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
          ),
          child: Row(
            children: [
              const Icon(Icons.gavel_rounded, color: Color(0xFFFDE047), size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang == EagleLang.om
                          ? '🔥 Barnoota Lammummaa fi Naamusaa (MCED 1011)'
                          : (lang == EagleLang.am
                              ? '🔥 የሥነ-ዜጋና ሥነ-ምግባር ትምህርት (MCED 1011)'
                              : '🔥 MoSHE Moral and Citizenship Education (4 Chapters)'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lang == EagleLang.om
                          ? 'Midterm (Boq 1–2) • Final Exam (Boq 3–4) • Qormaata Yuunivarsiitii Haramaayaa!'
                          : (lang == EagleLang.am
                              ? 'ሚድተርም (ምዕ 1–2) • ፋይናል ፈተና (ምዕ 3–4) • የተረጋገጡ የሐረማያ ፈተናዎች!'
                              : 'Midterm (Ch 1–2) • Final Exam (Ch 3–4) • Verified HU Dec 2021 & Past Papers!'),
                      style: const TextStyle(color: Color(0xFFFEF08A), fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4 Chapters List
        ...chapters.map((ch) {
          final chNum = ch['num'] as int;
          final isFree = AccessPolicy.isChapterFree('MCED 1011', chNum);
          final unlocked = AccessPolicy.canAccessChapter('MCED 1011', chNum, isPremium);
          final badge = AccessPolicy.badgeLabel('MCED 1011', chNum, isPremium);
          final tag = ch['tag'] as String;
          final isMidterm = tag.contains('MIDTERM');

          return Card(
            color: const Color(0xFF14183E),
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: unlocked
                    ? const Color(0xFFF59E0B).withValues(alpha: 0.5)
                    : Colors.white12,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: unlocked
                    ? const Color(0xFFB45309).withValues(alpha: 0.25)
                    : Colors.white10,
                child: Icon(
                  unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                  color: unlocked ? const Color(0xFFFDE047) : Colors.amber,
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
                      ? const Color(0xFFB45309).withValues(alpha: 0.25)
                      : unlocked
                          ? const Color(0xFF22C55E).withValues(alpha: 0.25)
                          : const Color(0xFFD97706).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: isFree
                        ? const Color(0xFFFDE047)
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
    final unlocked = AccessPolicy.canAccessChapter('MCED 1011', chNum, isPremium);

    if (!unlocked) {
      _showSemesterPassModal(context);
      return;
    }

    try {
      final assetPath = 'assets/data/civics_chapter_${chNum}_trilingual.json';
      final decoded = await ChapterRepository.instance.loadChapter(assetPath);

      if (decoded.containsKey('chapter')) {
        final chapterMap = decoded['chapter'] as Map<String, dynamic>;
        chapterMap['course_code'] = 'MCED 1011';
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
              side: const BorderSide(color: Color(0xFFF59E0B), width: 1.0),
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
          side: const BorderSide(color: Color(0xFFF59E0B)),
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
              backgroundColor: const Color(0xFFF59E0B),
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
