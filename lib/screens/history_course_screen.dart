import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../main.dart' show EagleLang;
import '../services/chapter_repository.dart';
import 'chapter_learning_screen.dart';

class HistoryCourseScreen extends StatelessWidget {
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final ValueChanged<EagleLang>? onLangChanged;

  const HistoryCourseScreen({
    super.key,
    required this.lang,
    required this.isPremium,
    required this.onUnlockPremium,
    this.onEarnEis,
    this.onLangChanged,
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

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // 📜 Header Banner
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
                '📜 Haramaya University — HIST 1012',
                style: TextStyle(
                  color: Color(0xFFFDE047),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'History of Ethiopia and the Horn',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 6),
              Text(
                '📜 Haramaya University — HIST 1012: History of Ethiopia and the Horn (7 Modules • Midterm: Units 1-3 • Final Exam: Units 4-7 • Stamped HU Exams Included)',
                style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 📜 Milestone & Scope Card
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
              const Icon(Icons.history_edu_rounded, color: Color(0xFFFDE047), size: 32),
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
                      style: const TextStyle(
                        color: Colors.white,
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
                      style: const TextStyle(color: Color(0xFFFEF08A), fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
                m['title'] as String,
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
                      m['sub'] as String,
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
              onTap: () => _handleChapterTap(context, m),
            ),
          );
        }),
      ],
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
