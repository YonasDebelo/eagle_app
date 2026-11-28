import 'package:flutter/material.dart';
import '../services/exam_repository.dart';
import '../services/eagle_state_controller.dart';
import '../theme/eagle_theme.dart';
import '../utils/exam_utils.dart';
import 'eagle_glass.dart';
import 'eagle_text_formatter.dart';

class HuExamArena extends StatefulWidget {
  final Map<String, dynamic> chapterData;
  final EagleLang lang;
  final ValueChanged<int> onEarnEis;

  const HuExamArena({
    super.key,
    required this.chapterData,
    required this.lang,
    required this.onEarnEis,
  });

  @override
  State<HuExamArena> createState() => _HuExamArenaState();
}

class _HuExamArenaState extends State<HuExamArena> {
  String _selectedFilter = 'ALL'; // ALL, MID_2018, MID_2016, MID_2014, COC, TF
  final Map<String, int> _selectedAnswers = {};
  final Set<String> _rewardedQuestions = {};
  List<Map<String, dynamic>> _allQuestions = [];
  bool _isLoading = true;
  String _courseCode = '';
  String _rawCourseCode = '';
  int _chapterNum = 1;

  @override
  void initState() {
    super.initState();
    _extractCourseAndChapter();
    _loadQuestions();
  }

  @override
  void didUpdateWidget(covariant HuExamArena oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chapterData != widget.chapterData) {
      _extractCourseAndChapter();
      _loadQuestions();
    }
  }

  void _extractCourseAndChapter() {
    final chapterMap = widget.chapterData['chapter'] is Map
        ? widget.chapterData['chapter'] as Map
        : null;

    final raw = (chapterMap?['course_code'] as String?) ??
        (chapterMap?['course_id'] as String?) ??
        (widget.chapterData['course_code'] as String?) ??
        (widget.chapterData['course_id'] as String?);
    _rawCourseCode = raw ?? 'UNKNOWN_COURSE';
    _courseCode = _rawCourseCode.replaceAll('_', ' ').trim();

    final dynamic rawChapNum = chapterMap?['chapter_number'] ??
        chapterMap?['chapter_num'] ??
        widget.chapterData['chapter_number'] ??
        widget.chapterData['chapter_num'];
    _chapterNum = (rawChapNum is num)
        ? rawChapNum.toInt()
        : (rawChapNum is String ? int.tryParse(rawChapNum) ?? 1 : 1);
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    final rawQs = await ExamRepository.instance.loadQuestions(_courseCode, _chapterNum);
    if (!mounted) return;

    final qs = rawQs.map(prepareExamQuestion).toList();

    // Restore previously saved answers & reward states from controller
    final saved = EagleStateController.instance.answeredExamIds;
    _selectedAnswers.clear();
    _rewardedQuestions.clear();
    for (final q in qs) {
      final qId = q['id'] as String;
      if (saved.containsKey(qId)) {
        _rewardedQuestions.add(qId);
        if (saved[qId] == true) {
          _selectedAnswers[qId] = q['ans'] as int;
        }
      }
    }

    final availableCategories = qs.map((q) => (q['filter'] as String?) ?? '').toSet();
    if (_selectedFilter != 'ALL' && !availableCategories.contains(_selectedFilter)) {
      _selectedFilter = 'ALL';
    }

    setState(() {
      _allQuestions = qs;
      _isLoading = false;
    });
  }

  String _tr(String en, String om, String am) {
    switch (widget.lang) {
      case EagleLang.om:
        return om;
      case EagleLang.am:
        return am;
      case EagleLang.en:
        return en;
    }
  }

  Color _badgeColor(String filter, EagleColors c) {
    switch (filter) {
      case 'MID_2018':
        return c.accentSuccess;
      case 'MID_2016':
        return c.accentCyan;
      case 'MID_2014':
        return c.isLight ? const Color(0xFF0369A1) : const Color(0xFF38BDF8);
      case 'COC':
        return c.accentPurple;
      case 'COMPREHENSIVE':
        return c.accentPink;
      case 'TF':
        return c.accentGoldText;
      default:
        return c.accentSuccess;
    }
  }

  List<Map<String, String>> _buildDynamicFilters() {
    final counts = <String, int>{};
    for (final q in _allQuestions) {
      final f = (q['filter'] as String?)?.trim() ?? '';
      if (f.isNotEmpty) {
        counts[f] = (counts[f] ?? 0) + 1;
      }
    }

    final filters = <Map<String, String>>[
      {
        'key': 'ALL',
        'label': _tr(
          '🔥 All (${_allQuestions.length})',
          '🔥 Hunda (${_allQuestions.length})',
          '🔥 ሁሉም (${_allQuestions.length})',
        ),
      },
    ];

    const preferredOrder = [
      'MID_2018',
      'MID_2016',
      'MID_2014',
      'COC',
      'COMPREHENSIVE',
      'TF',
    ];

    String labelForCategory(String key, int count) {
      switch (key) {
        case 'MID_2018':
          return '🏛️ HU Mid 2018 E.C. ($count)';
        case 'MID_2016':
          return '🏛️ HU Mid 2016 E.C. ($count)';
        case 'MID_2014':
          return '🏛️ HU Mid 2014 E.C. ($count)';
        case 'COC':
          return '🎯 HU COC Entrance ($count)';
        case 'COMPREHENSIVE':
          return '🎓 Comprehensive ($count)';
        case 'TF':
          return '⚡ True / False ($count)';
        default:
          return '📘 $key ($count)';
      }
    }

    for (final key in preferredOrder) {
      final count = counts[key] ?? 0;
      if (count > 0) {
        filters.add({'key': key, 'label': labelForCategory(key, count)});
      }
    }
    for (final entry in counts.entries) {
      if (!preferredOrder.contains(entry.key) && entry.value > 0) {
        filters.add({
          'key': entry.key,
          'label': labelForCategory(entry.key, entry.value),
        });
      }
    }

    return filters;
  }

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final filteredQs = _selectedFilter == 'ALL'
        ? _allQuestions
        : _allQuestions.where((q) => q['filter'] == _selectedFilter).toList();

    final isIncl = _courseCode.toUpperCase() == 'SNIE 1012' ||
        _courseCode.toUpperCase() == 'SNIE 101' ||
        _courseCode.toUpperCase().contains('SNIE') ||
        _courseCode.toUpperCase().contains('INCL');
    final isAnth = _courseCode.toUpperCase() == 'ANTH 1012' ||
        _courseCode.toUpperCase() == 'ANTH 101' ||
        _courseCode.toUpperCase().contains('ANTH');
    final isHist = _courseCode.toUpperCase() == 'HIST 1012' ||
        _courseCode.toUpperCase().contains('HIST');
    final isPsyc = _courseCode.toUpperCase() == 'PSYC 1011';
    final isGees = _courseCode.toUpperCase() == 'GEES 1011';
    final isMath = _courseCode.toUpperCase().contains('MATH 1011');
    final isPhys = _courseCode.toUpperCase().contains('PHYS 1011');
    final isEcon = _courseCode.toUpperCase().contains('ECON 1011');
    final isEngl = _courseCode.toUpperCase().contains('FLEN 1011') || _courseCode.toUpperCase().contains('ENGL');
    final isCivics = _courseCode.toUpperCase() == 'MCED 1011' ||
        _courseCode.toUpperCase() == 'MCIE 1012' ||
        _courseCode.toUpperCase().contains('MCED') ||
        _courseCode.toUpperCase().contains('MCIE') ||
        _courseCode.toUpperCase().contains('CIVI');

    int correctCount = 0;
    for (final q in _allQuestions) {
      final id = q['id'] as String;
      if (_selectedAnswers.containsKey(id) && _selectedAnswers[id] == q['ans']) {
        correctCount++;
      }
    }

    final filters = _buildDynamicFilters();

    return Column(
      children: [
        // Top Score & Filter Header
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: BoxDecoration(
            color: c.appBarBg,
            border: Border(
              bottom: BorderSide(color: c.accentCyan.withValues(alpha: 0.25)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _tr(
                        isIncl
                            ? '🤝 Verified Haramaya SNIE 1012 Inclusiveness Exam Bank (Ch. $_chapterNum)'
                            : (isAnth
                                ? '🌍 Verified Haramaya ANTH 1012 Social Anthropology Exam Bank (Ch. $_chapterNum)'
                                : (isHist
                                    ? '📜 Verified Haramaya HIST 1012 History of Ethiopia and the Horn Exam Bank (Ch. $_chapterNum)'
                                    : (isCivics
                                        ? '⚖️ Verified Haramaya MCED 1011 Moral and Citizenship Education Exam Bank (Ch. $_chapterNum)'
                                        : (isEngl
                                            ? '🇬🇧 Verified Haramaya FLEN 1011 Communicative English Exam Bank (Ch. $_chapterNum)'
                                            : (isEcon
                                                ? '📈 Verified Haramaya ECON 1011 Exam Bank (Ch. $_chapterNum)'
                                                : (isPhys
                                                    ? '⚡ Verified Haramaya PHYS 1011 Exam Bank (Ch. $_chapterNum)'
                                                    : (isMath
                                                        ? '📐 Verified Haramaya MATH 1011 Exam Bank (Ch. $_chapterNum)'
                                                        : (isGees
                                                            ? '🌍 Verified Haramaya GEES 1011 Exam Bank (Ch. $_chapterNum)'
                                                            : (isPsyc
                                                                ? '🦅 Verified Haramaya PSYC 1011 Exam Bank (Ch. $_chapterNum)'
                                                                : '🦅 Verified Haramaya Past Exam Bank (Ch. $_chapterNum)'))))))))),
                        isIncl
                            ? '🤝 Kuusaa Qormaata Hawaasummaa Hunda-Hammatoo SNIE 1012 Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                            : (isAnth
                                ? '🌍 Kuusaa Qormaata Antirooppooloojii ANTH 1012 Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                                : (isHist
                                    ? '📜 Kuusaa Qormaata Seenaa HIST 1012 Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                                    : (isCivics
                                        ? '⚖️ Kuusaa Qormaata Lammummaa fi Naamusaa MCED 1011 Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                                        : (isEngl
                                            ? '🇬🇧 Kuusaa Qormaata Ingiliffaa FLEN 1011 Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                                            : (isEcon
                                                ? '📈 Kuusaa Qormaata Ikonoomiksii Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                                                : (isPhys
                                                    ? '⚡ Kuusaa Qormaata Fiiziksii Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                                                    : (isMath
                                                        ? '📐 Kuusaa Qormaata Herregaa Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                                                        : (isGees
                                                            ? '🌍 Kuusaa Qormaata Ji\'oogiraafii Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                                                            : (isPsyc
                                                                ? '🦅 Kuusaa Qormaata Saayikooloojii Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'
                                                                : '🦅 Kuusaa Qormaata Darbanii Yuunivarsiitii Haramaayaa (Boq. $_chapterNum)'))))))))),
                        isIncl
                            ? '🤝 የተረጋገጡ የሐረማያ ዩኒቨርሲቲ SNIE 1012 አካታችነት ፈተናዎች (ምዕራፍ $_chapterNum)'
                            : (isAnth
                                ? '🌍 የተረጋገጡ የሐረማያ ዩኒቨርሲቲ ANTH 1012 ማህበራዊ አንትሮፖሎጂ ፈተናዎች (ምዕራፍ $_chapterNum)'
                                : (isHist
                                    ? '📜 የተረጋገጡ የሐረማያ ዩኒቨርሲቲ HIST 1012 የታሪክ ፈተናዎች (ምዕራፍ $_chapterNum)'
                                    : (isCivics
                                        ? '⚖️ የተረጋገጡ የሐረማያ ዩኒቨርሲቲ MCED 1011 የሥነ-ዜጋና ሥነ-ምግባር ፈተናዎች (ምዕራፍ $_chapterNum)'
                                        : (isEngl
                                            ? '🇬🇧 የተረጋገጡ የሐረማያ ዩኒቨርሲቲ FLEN 1011 እንግሊዝኛ ፈተናዎች (ምዕራፍ $_chapterNum)'
                                            : (isEcon
                                                ? '📈 የተረጋገጡ የሐረማያ ዩኒቨርሲቲ የኢኮኖሚክስ ፈተናዎች (ምዕራፍ $_chapterNum)'
                                                : (isPhys
                                                    ? '⚡ የተረጋገጡ የሐረማያ ዩኒቨርሲቲ የፊዚክስ ፈተናዎች (ምዕራፍ $_chapterNum)'
                                                    : (isMath
                                                        ? '📐 የተረጋገጡ የሐረማያ ዩኒቨርሲቲ የሂሳብ ፈተናዎች (ምዕራፍ $_chapterNum)'
                                                        : (isGees
                                                            ? '🌍 የተረጋገጡ የሐረማያ ዩኒቨርሲቲ የጂኦግራፊ ፈተናዎች (ምዕራፍ $_chapterNum)'
                                                            : (isPsyc
                                                                ? '🦅 የተረጋገጡ የሐረማያ ዩኒቨርሲቲ የሥነ-ልቦና ፈተናዎች (ምዕራፍ $_chapterNum)'
                                                                : '🦅 የተረጋገጡ የሐረማያ ዩኒቨርሲቲ ያለፉ ፈተናዎች (ምዕራፍ $_chapterNum)')))))))))),
                      style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.accentSuccess.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.accentSuccess),
                    ),
                    child: Text(
                      '🏆 $correctCount / ${_allQuestions.length}',
                      style: TextStyle(color: c.accentSuccess, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filters.map((f) {
                    final isSelected = _selectedFilter == f['key'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          f['label']!,
                          style: TextStyle(
                            color: isSelected
                                ? (c.isLight ? Colors.white : Colors.black)
                                : c.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: c.accentCyan,
                        backgroundColor: c.chipBg,
                        onSelected: (_) => setState(() => _selectedFilter = f['key']!),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        // Question Cards List or Loading / Empty Diagnostic
        Expanded(
          child: _isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(c.accentCyan),
                  ),
                )
              : (_allQuestions.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: EagleGlassCard(
                          padding: const EdgeInsets.all(22),
                          borderRadius: 20,
                          accentColor: c.accentGold,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.quiz_outlined, size: 48, color: c.accentGold),
                              const SizedBox(height: 12),
                              Text(
                                'No Exam Bank Found',
                                style: TextStyle(color: c.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Unmatched Registry Key: [$_courseCode:CH$_chapterNum]\nRaw Code: "$_rawCourseCode" • Chapter: $_chapterNum',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.4),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Past exam questions for this specific module will be added in the next exam vault update.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: c.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filteredQs.length,
                      itemBuilder: (context, idx) {
                        final q = filteredQs[idx];
                        final qId = q['id'] as String;
                        final options = (q['options'] as List).cast<String>();
                        final correctIdx = q['ans'] as int;
                        final selectedIdx = _selectedAnswers[qId];
                        final answered = selectedIdx != null;
                        final badgeColor = _badgeColor(q['filter'] as String, c);

                        return EagleGlassCard(
                          margin: const EdgeInsets.only(bottom: 18),
                          padding: const EdgeInsets.all(16),
                          borderRadius: 18,
                          borderWidth: answered ? 1.6 : 1.0,
                          accentColor: answered
                              ? (selectedIdx == correctIdx
                                  ? c.accentSuccess
                                  : c.accentDanger)
                              : badgeColor,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Source Tag Badge
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: badgeColor.withValues(alpha: 0.16),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: badgeColor.withValues(alpha: 0.7)),
                                        ),
                                        child: Text(
                                          q['source'] as String,
                                          style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.w800),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '#${idx + 1}',
                                    style: TextStyle(color: c.textMuted, fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Question Stem
                              buildFormattedText(
                                q['q'] as String,
                                style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.w700, height: 1.4),
                              ),
                              const SizedBox(height: 12),

                              // Options
                              ...List.generate(options.length, (optIdx) {
                                final isThisSelected = selectedIdx == optIdx;
                                final isThisCorrect = optIdx == correctIdx;

                                Color tileBg = c.optionBg;
                                Color borderCol = c.borderSubtle;
                                IconData? trailingIcon;
                                Color iconColor = c.textMuted;

                                if (answered) {
                                  if (isThisCorrect) {
                                    tileBg = c.accentSuccess.withValues(alpha: 0.16);
                                    borderCol = c.accentSuccess;
                                    trailingIcon = Icons.check_circle_rounded;
                                    iconColor = c.accentSuccess;
                                  } else if (isThisSelected) {
                                    tileBg = c.accentDanger.withValues(alpha: 0.16);
                                    borderCol = c.accentDanger;
                                    trailingIcon = Icons.cancel_rounded;
                                    iconColor = c.accentDanger;
                                  }
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {
                                      setState(() {
                                        _selectedAnswers[qId] = optIdx;
                                      });
                                      final isCorrect = optIdx == correctIdx;
                                      EagleStateController.instance.recordExamAnswer(qId, isCorrect);
                                      if (isCorrect && !_rewardedQuestions.contains(qId)) {
                                        _rewardedQuestions.add(qId);
                                        widget.onEarnEis(10);
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                                      decoration: BoxDecoration(
                                        color: tileBg,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: borderCol, width: isThisSelected || (answered && isThisCorrect) ? 1.5 : 1.0),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: buildFormattedText(
                                              options[optIdx],
                                              style: TextStyle(color: c.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                          if (trailingIcon != null) Icon(trailingIcon, color: iconColor, size: 20),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),

                              // Trilingual Explanation Box
                              if (answered) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [c.glassTop, c.glassBottom],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: (selectedIdx == correctIdx
                                              ? c.accentCyan
                                              : c.accentGold)
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: c.accentSuccess.withValues(alpha: 0.16),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: c.accentSuccess),
                                        ),
                                        child: Text(
                                          '✔ Correct Answer: ${String.fromCharCode(65 + correctIdx)}',
                                          style: TextStyle(
                                            color: c.accentSuccess,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        selectedIdx == correctIdx
                                            ? _tr('✅ Correct! (+10 EIS) — Exam Breakdown:', '✅ Sirriidha! (+10 EIS) — Ibsa Qormaataa:', '✅ ትክክል! (+10 EIS) — የፈተና ማብራሪያ፦')
                                            : _tr('❌ Exam Trap Alert — Why that is wrong:', '❌ Kiyyoo Qormaataa — Sababa dogoggora ta\'eef:', '❌ የፈተና ወጥመድ — ለምን ስህተት እንደሆነ፦'),
                                        style: TextStyle(
                                          color: selectedIdx == correctIdx ? c.accentSuccess : c.accentGoldText,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      EagleFormattedContent(
                                        rawText: _tr(
                                          (q['exp_en'] as String?) ?? '',
                                          (q['exp_om'] as String?) ?? '',
                                          (q['exp_am'] as String?) ?? '',
                                        ),
                                        style: TextStyle(color: c.textPrimary, fontSize: 12.5, height: 1.45),
                                        accentColor: selectedIdx == correctIdx ? c.accentCyan : c.accentGold,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ))),
      ],
    );
  }
}
