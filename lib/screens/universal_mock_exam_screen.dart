import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../config/access_policy.dart';
import '../services/eagle_state_controller.dart';
import '../services/exam_repository.dart';
import '../theme/eagle_theme.dart';
import '../utils/course_catalog.dart';
import '../utils/exam_utils.dart';
import '../widgets/eagle_glass.dart';
import '../widgets/eagle_text_formatter.dart';

enum UniversalMockMode {
  midterm,
  finalExam,
  coc30,
}

class UniversalMockExamScreen extends StatefulWidget {
  final UniversalMockMode mode;
  final String courseCode;
  final String courseTitle;
  final EagleLang lang;
  final bool isPremium;
  final String stream;
  final VoidCallback? onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final Color? accentColor;
  final int? questionLimitOverride;
  final int? durationSecondsOverride;
  final bool shuffleQuestions;

  const UniversalMockExamScreen({
    super.key,
    required this.mode,
    required this.courseCode,
    required this.courseTitle,
    required this.lang,
    required this.isPremium,
    this.stream = 'Natural Science',
    this.onUnlockPremium,
    this.onEarnEis,
    this.accentColor,
    this.questionLimitOverride,
    this.durationSecondsOverride,
    this.shuffleQuestions = true,
  });

  @override
  State<UniversalMockExamScreen> createState() =>
      _UniversalMockExamScreenState();
}

class _UniversalMockExamScreenState extends State<UniversalMockExamScreen> {
  bool _loading = true;
  bool _submitted = false;
  late EagleLang _lang;
  late int _secondsRemaining;
  Timer? _timer;

  List<Map<String, dynamic>> _questions = [];
  int _currentIndex = 0;
  final Map<int, int> _selectedAnswers = {};

  int _earnedEis = 0;

  @override
  void initState() {
    super.initState();
    _lang = widget.lang;
    _secondsRemaining = widget.durationSecondsOverride ??
        (widget.mode == UniversalMockMode.coc30 ? 3600 : 1800);
    _loadExamQuestions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadExamQuestions() async {
    if (widget.mode == UniversalMockMode.finalExam && !widget.isPremium) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    final collected = <Map<String, dynamic>>[];

    if (widget.mode == UniversalMockMode.coc30) {
      final courses = CourseCatalog.placementCoursesForStream(widget.stream);
      final targetTotal = widget.questionLimitOverride ?? 30;
      final perCourse = (targetTotal / courses.length).ceil();

      for (final course in courses) {
        final coursePool = <Map<String, dynamic>>[];
        final maxCh = widget.isPremium
            ? course.totalChapters
            : (AccessPolicy.maxFreeMidtermChapter[
                    AccessPolicy.normalizeCourseCode(course.code)] ??
                2);
        for (int ch = 1; ch <= maxCh; ch++) {
          final qs =
              await ExamRepository.instance.loadQuestions(course.code, ch);
          for (final q in qs) {
            final prepared = prepareExamQuestion(q);
            prepared['__courseCode'] = course.code;
            prepared['__courseShort'] = course.shortTitle;
            prepared['__chapterNum'] = ch;
            coursePool.add(prepared);
          }
        }
        if (widget.shuffleQuestions && coursePool.length > 1) {
          coursePool.shuffle(Random(stableExamSeed('${course.code}_${DateTime.now().minute}')));
        }
        collected.addAll(coursePool.take(perCourse));
      }

      if (widget.shuffleQuestions && collected.length > 1) {
        collected.shuffle(Random());
      }
      if (collected.length > targetTotal) {
        collected.removeRange(targetTotal, collected.length);
      }
    } else {
      final course = CourseCatalog.findCourse(widget.courseCode);
      final norm = AccessPolicy.normalizeCourseCode(course.code);
      final maxFree = AccessPolicy.maxFreeMidtermChapter[norm] ?? 2;
      final int startCh =
          widget.mode == UniversalMockMode.midterm ? 1 : maxFree + 1;
      final int endCh =
          widget.mode == UniversalMockMode.midterm ? maxFree : course.totalChapters;

      for (int ch = startCh; ch <= endCh; ch++) {
        final qs = await ExamRepository.instance.loadQuestions(course.code, ch);
        for (final q in qs) {
          final prepared = prepareExamQuestion(q);
          prepared['__courseCode'] = course.code;
          prepared['__courseShort'] = course.shortTitle;
          prepared['__chapterNum'] = ch;
          collected.add(prepared);
        }
      }

      if (widget.shuffleQuestions && collected.length > 1) {
        collected.shuffle(Random());
      }
      final limit = widget.questionLimitOverride ??
          (widget.mode == UniversalMockMode.midterm ? 20 : 25);
      if (collected.length > limit) {
        collected.removeRange(limit, collected.length);
      }
    }

    if (!mounted) return;
    final defaultDuration = widget.durationSecondsOverride ??
        (widget.mode == UniversalMockMode.coc30
            ? 3600
            : (collected.length * 90).clamp(600, 2700));

    setState(() {
      _questions = collected;
      _secondsRemaining = defaultDuration;
      _loading = false;
    });

    if (_questions.isNotEmpty) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _submitted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        _submitExam();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _submitExam() {
    if (_submitted || _questions.isEmpty) return;
    _timer?.cancel();

    int correctCount = 0;
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final ansIdx = (q['ans'] as num?)?.toInt() ?? 0;
      final chosen = _selectedAnswers[i];
      final isCorrect = chosen != null && chosen == ansIdx;
      if (isCorrect) correctCount++;

      if (chosen != null) {
        final cCode = q['__courseCode']?.toString() ?? widget.courseCode;
        final chNum = (q['__chapterNum'] as num?)?.toInt() ?? 1;
        final qId =
            q['id']?.toString() ?? '${cCode}_ch${chNum}_mock_$i';
        EagleStateController.instance.recordExamAnswer(qId, isCorrect);
      }
    }

    final pct = (_questions.isEmpty)
        ? 0.0
        : (correctCount / _questions.length) * 100.0;
    final eis = (correctCount * 5) + (pct >= 80 ? 20 : 0);
    if (eis > 0) {
      EagleStateController.instance.addEisPoints(eis);
      widget.onEarnEis?.call(eis);
    }

    setState(() {
      _earnedEis = eis;
      _submitted = true;
    });
  }

  String _formatClock(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _modeHeadline() {
    switch (widget.mode) {
      case UniversalMockMode.midterm:
        return '${widget.courseCode} • Midterm Mock';
      case UniversalMockMode.finalExam:
        return '${widget.courseCode} • Final Exam Mock';
      case UniversalMockMode.coc30:
        return '30% HU Placement COC Simulator';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final accent = c.adaptAccent(widget.accentColor ?? c.accentCyan);

    return Scaffold(
      backgroundColor: c.scaffoldBase,
      body: EagleAmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(c, accent),
              Expanded(child: _buildBody(c, accent)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(EagleColors c, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.appBarBg,
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close_rounded, color: c.textPrimary),
            tooltip: 'Exit Mock',
            visualDensity: VisualDensity.compact,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _modeHeadline(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                Text(
                  widget.mode == UniversalMockMode.coc30
                      ? '${widget.stream} Stream • 6 Courses'
                      : widget.courseTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: c.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          if (!_loading && _questions.isNotEmpty && !_submitted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: (_secondsRemaining <= 120 ? c.accentDanger : accent)
                    .withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (_secondsRemaining <= 120 ? c.accentDanger : accent)
                      .withValues(alpha: 0.55),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer_rounded,
                    size: 14,
                    color: _secondsRemaining <= 120 ? c.accentDanger : accent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatClock(_secondsRemaining),
                    style: TextStyle(
                      color:
                          _secondsRemaining <= 120 ? c.accentDanger : accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(EagleColors c, Color accent) {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: accent),
            const SizedBox(height: 12),
            Text(
              'Assembling shuffled HU questions...',
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
          ],
        ),
      );
    }

    if (widget.mode == UniversalMockMode.finalExam && !widget.isPremium) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: EagleGlassCard(
            padding: const EdgeInsets.all(22),
            borderRadius: 20,
            accentColor: c.accentGold,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_rounded, color: c.accentGoldText, size: 42),
                const SizedBox(height: 12),
                Text(
                  'Final Exam Timed Simulator',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AccessPolicy.premiumModalCopy,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onUnlockPremium?.call();
                  },
                  icon: const Icon(Icons.workspace_premium_rounded),
                  label: const Text(
                    'Unlock Final & COC Pass',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accentGold,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: EagleGlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.quiz_outlined, color: c.textMuted, size: 40),
                const SizedBox(height: 10),
                Text(
                  'No exam questions found for this mode yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_submitted) {
      return _buildResultsView(c, accent);
    }

    return _buildActiveQuestionView(c, accent);
  }

  Widget _buildActiveQuestionView(EagleColors c, Color accent) {
    final q = _questions[_currentIndex];
    final options = (q['options'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final qCourse = q['__courseCode']?.toString() ?? widget.courseCode;
    final qChapter = (q['__chapterNum'] as num?)?.toInt() ?? 1;
    final selected = _selectedAnswers[_currentIndex];

    return Column(
      children: [
        LinearProgressIndicator(
          value: (_currentIndex + 1) / _questions.length,
          backgroundColor: c.divider,
          color: accent,
          minHeight: 4,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: accent.withValues(alpha: 0.45)),
                    ),
                    child: Text(
                      '$qCourse • Ch $qChapter',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  if ((q['source']?.toString() ?? '').trim().isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.chipBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.borderSubtle),
                      ),
                      child: Text(
                        q['source'].toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  Text(
                    'Q${_currentIndex + 1}/${_questions.length}',
                    style: TextStyle(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              EagleGlassCard(
                padding: const EdgeInsets.all(16),
                borderRadius: 16,
                child: buildFormattedText(
                  q['q']?.toString() ?? '',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ...List.generate(options.length, (idx) {
                final isSelected = selected == idx;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () =>
                        setState(() => _selectedAnswers[_currentIndex] = idx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? accent.withValues(alpha: c.isLight ? 0.14 : 0.22)
                            : c.optionBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? accent : c.borderSubtle,
                          width: isSelected ? 1.6 : 1.0,
                        ),
                      ),
                      child: buildFormattedText(
                        options[idx],
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: BoxDecoration(
            color: c.appBarBg,
            border: Border(top: BorderSide(color: c.borderSubtle)),
          ),
          child: Row(
            children: [
              if (_currentIndex > 0)
                OutlinedButton(
                  onPressed: () => setState(() => _currentIndex--),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.textPrimary,
                    side: BorderSide(color: c.borderSubtle),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Previous'),
                ),
              if (_currentIndex > 0) const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    if (_currentIndex < _questions.length - 1) {
                      setState(() => _currentIndex++);
                    } else {
                      _submitExam();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _currentIndex == _questions.length - 1
                        ? c.accentSuccess
                        : accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _currentIndex == _questions.length - 1
                        ? 'Submit & See Trap Review (${_selectedAnswers.length}/${_questions.length})'
                        : 'Next Question',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultsView(EagleColors c, Color accent) {
    int correctCount = 0;
    final courseStats = <String, List<int>>{}; // code -> [correct, total]

    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final ansIdx = (q['ans'] as num?)?.toInt() ?? 0;
      final isCorrect = _selectedAnswers[i] == ansIdx;
      if (isCorrect) correctCount++;

      final code = q['__courseCode']?.toString() ?? widget.courseCode;
      courseStats.putIfAbsent(code, () => [0, 0]);
      courseStats[code]![1]++;
      if (isCorrect) courseStats[code]![0]++;
    }

    final pct = ((correctCount / _questions.length) * 100).round();
    final passColor = pct >= 70
        ? c.accentSuccess
        : (pct >= 50 ? c.accentGoldText : c.accentDanger);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EagleGlassCard(
          padding: const EdgeInsets.all(18),
          borderRadius: 20,
          accentColor: passColor,
          child: Column(
            children: [
              Text(
                pct >= 80
                    ? 'First-Choice Department Pace!'
                    : (pct >= 60 ? 'Solid Progress — Review Traps' : 'Trap Alert — Study Review Below'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: passColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$correctCount / ${_questions.length} ($pct%)',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '+$_earnedEis EIS Earned • Timer Left ${_formatClock(_secondsRemaining)}',
                style: TextStyle(
                  color: c.accentGoldText,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _langToggleChip(c, EagleLang.en, 'EN'),
                  const SizedBox(width: 8),
                  _langToggleChip(c, EagleLang.om, '+AO'),
                  const SizedBox(width: 8),
                  _langToggleChip(c, EagleLang.am, '+AM'),
                ],
              ),
            ],
          ),
        ),

        if (courseStats.length > 1) ...[
          const SizedBox(height: 14),
          EagleGlassCard(
            padding: const EdgeInsets.all(14),
            borderRadius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Per-Course Breakdown',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                ...courseStats.entries.map((entry) {
                  final right = entry.value[0];
                  final total = entry.value[1];
                  final ratio = total > 0 ? right / total : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entry.key,
                              style: TextStyle(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '$right / $total (${(ratio * 100).round()}%)',
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 6,
                            backgroundColor: c.divider,
                            color: ratio >= 0.7 ? c.accentSuccess : accent,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),
        Text(
          'Trilingual Teacher Trap Review',
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        ...List.generate(_questions.length, (i) {
          final q = _questions[i];
          final options = (q['options'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toList();
          final ansIdx = (q['ans'] as num?)?.toInt() ?? 0;
          final chosen = _selectedAnswers[i];
          final isCorrect = chosen == ansIdx;
          final ansLetter = String.fromCharCode(65 + ansIdx);

          final String trapText;
          if (_lang == EagleLang.om) {
            trapText = (q['trap_om'] ?? q['trap_en'] ?? '').toString();
          } else if (_lang == EagleLang.am) {
            trapText = (q['trap_am'] ?? q['trap_en'] ?? '').toString();
          } else {
            trapText = (q['trap_en'] ?? '').toString();
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: EagleGlassCard(
              padding: const EdgeInsets.all(14),
              borderRadius: 16,
              accentColor: isCorrect ? c.accentSuccess : c.accentDanger,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                            size: 18,
                            color: isCorrect ? c.accentSuccess : c.accentDanger,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Q${i + 1} • ${q['__courseCode'] ?? widget.courseCode}',
                            style: TextStyle(
                              color: isCorrect ? c.accentSuccess : c.accentDanger,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: c.accentSuccess.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: c.accentSuccess.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          '✔ Correct Answer: $ansLetter',
                          style: TextStyle(
                            color: c.accentSuccess,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  buildFormattedText(
                    q['q']?.toString() ?? '',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  if (chosen != null && chosen >= 0 && chosen < options.length) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Your Choice: ${options[chosen]}',
                      style: TextStyle(
                        color: isCorrect ? c.accentSuccess : c.accentDanger,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 6),
                    Text(
                      'Not answered',
                      style: TextStyle(color: c.textMuted, fontSize: 12),
                    ),
                  ],
                  if (ansIdx >= 0 && ansIdx < options.length) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Answer: ${options[ansIdx]}',
                      style: TextStyle(
                        color: c.accentSuccess,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (trapText.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: c.diagramTrapBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: c.accentGold.withValues(alpha: 0.4)),
                      ),
                      child: buildFormattedText(
                        trapText,
                        style: TextStyle(
                          color: c.diagramTrapText,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _langToggleChip(EagleColors c, EagleLang lang, String label) {
    final active = _lang == lang;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: active ? Colors.black : c.textPrimary,
          fontWeight: FontWeight.w800,
          fontSize: 11.5,
        ),
      ),
      selected: active,
      selectedColor: c.accentCyan,
      backgroundColor: c.chipBg,
      onSelected: (_) => setState(() => _lang = lang),
    );
  }
}
