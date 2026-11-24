import 'package:flutter/material.dart';
import '../services/eagle_state_controller.dart';
import '../widgets/beta_bug_reporter.dart';
import '../widgets/eagle_text_formatter.dart';
import '../widgets/hu_exam_arena.dart';
import '../widgets/logic_visual_diagrams.dart';

enum _ReadingSize { normal, large, extraLarge }

class ChapterLearningScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  final EagleLang lang;
  final ValueChanged<EagleLang> onLangChanged;
  final ValueChanged<int> onEarnEis;
  final int initialTab;
  final int? displayChapterNumber;
  final String? displayCourseCode;

  const ChapterLearningScreen({
    super.key,
    required this.data,
    required this.lang,
    required this.onLangChanged,
    required this.onEarnEis,
    this.initialTab = 0,
    this.displayChapterNumber,
    this.displayCourseCode,
  });

  @override
  State<ChapterLearningScreen> createState() => _ChapterLearningScreenState();
}

class _ChapterLearningScreenState extends State<ChapterLearningScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late EagleLang _currentLang;
  int? _preTestSelected;
  final Map<String, String> _miscSelected = {};
  final Set<int> _revealedRetrievals = {};
  _ReadingSize _readingSize = _ReadingSize.large;

  double get _englishBodyFontSize {
    switch (_readingSize) {
      case _ReadingSize.normal:
        return 14;
      case _ReadingSize.large:
        return 15.5;
      case _ReadingSize.extraLarge:
        return 17;
    }
  }

  double get _localBodyFontSize {
    switch (_readingSize) {
      case _ReadingSize.normal:
        return 13.5;
      case _ReadingSize.large:
        return 15;
      case _ReadingSize.extraLarge:
        return 16.5;
    }
  }

  double get _bodyLineHeight {
    switch (_readingSize) {
      case _ReadingSize.normal:
        return 1.5;
      case _ReadingSize.large:
        return 1.7;
      case _ReadingSize.extraLarge:
        return 1.8;
    }
  }

  @override
  void initState() {
    super.initState();
    _currentLang = widget.lang;
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    if (widget.initialTab == 4) {
      _markChapterCompleted();
    }
    _tabController.addListener(() {
      if (_tabController.index == 4) {
        _markChapterCompleted();
      }
    });
  }

  void _markChapterCompleted() {
    final chapter = (widget.data['chapter'] as Map<String, dynamic>?) ?? widget.data;
    final rawCourseCode = widget.displayCourseCode ??
        (chapter['course_code'] as String?) ??
        (widget.data['course_code'] as String?) ??
        '';
    final dynamic rawChapNum = widget.displayChapterNumber ??
        chapter['chapter_number'] ??
        chapter['chapter_num'] ??
        widget.data['chapter_number'];
    final int chapterNum = (rawChapNum is num)
        ? rawChapNum.toInt()
        : (rawChapNum is String ? int.tryParse(rawChapNum) ?? 1 : 1);

    if (rawCourseCode.isNotEmpty) {
      EagleStateController.instance.markChapterCompleted(rawCourseCode, chapterNum);
    }
  }

  @override
  void didUpdateWidget(covariant ChapterLearningScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lang != widget.lang && _currentLang != widget.lang) {
      setState(() {
        _currentLang = widget.lang;
      });
    }
  }

  void _changeLang(EagleLang newLang) {
    if (_currentLang == newLang) return;
    setState(() {
      _currentLang = newLang;
    });
    widget.onLangChanged(newLang);
  }

  String _tr(Map<String, dynamic> map, String key) {
    final val = map[key];
    if (val is String) return val;
    if (val is Map) {
      final code = _currentLang == EagleLang.om
          ? 'om'
          : _currentLang == EagleLang.am
              ? 'am'
              : 'en';
      return (val[code] ?? val['en'] ?? '') as String;
    }
    return '';
  }

  Widget _bilingualBlock(Map<String, dynamic> map) {
    final en = (map['en']?.toString()) ?? '';
    final local = (_currentLang == EagleLang.om
        ? map['om']
        : _currentLang == EagleLang.am
            ? map['am']
            : null)?.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildFormattedText(
          en,
          style: TextStyle(
            color: Colors.white,
            fontSize: _englishBodyFontSize,
            height: _bodyLineHeight,
          ),
        ),
        if (local != null && local.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _currentLang == EagleLang.om
                    ? const Color(0xFF10B981)
                    : const Color(0xFFF59E0B),
              ),
            ),
            child: buildFormattedText(
              local,
              style: TextStyle(
                color: _currentLang == EagleLang.om
                    ? const Color(0xFF6EE7B7)
                    : const Color(0xFFFDE68A),
                fontSize: _localBodyFontSize,
                height: _bodyLineHeight,
              ),
              boldColor: _currentLang == EagleLang.om
                  ? const Color(0xFF34D399)
                  : const Color(0xFFFBBF24),
            ),
          ),
        ],
      ],
    );
  }

  Widget _langPill(String label, EagleLang value) {
    final active = _currentLang == value;
    return GestureDetector(
      onTap: () => _changeLang(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [Color(0xFF00F0FF), Color(0xFF7C3AED)],
                )
               : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white60,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  String _readingSizeLabel(_ReadingSize size) {
    switch (size) {
      case _ReadingSize.normal:
        return 'Normal';
      case _ReadingSize.large:
        return 'Large';
      case _ReadingSize.extraLarge:
        return 'Extra large';
    }
  }

  @override
  Widget build(BuildContext context) {
    final chapter = (widget.data['chapter'] as Map<String, dynamic>?) ?? widget.data;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1235),
        title: Text(
          widget.displayChapterNumber != null && chapter['title'] is Map
              ? _tr(chapter, 'title').replaceFirst(RegExp(r'Chapter \d+'), 'Chapter ${widget.displayChapterNumber}')
              : _tr(chapter, 'title'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Report a Bug (Beta QA)',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: const Icon(
              Icons.bug_report_rounded,
              color: Color(0xFFF87171),
              size: 20,
            ),
            onPressed: () {
              final courseCode = widget.displayCourseCode ?? (chapter['course_code']?.toString());
              final chNum = widget.displayChapterNumber ?? (chapter['chapter_number'] as int?);
              const activeTabNames = [
                'Lesson',
                'Tree',
                'Trap Destroyer',
                'Retrieval Practice',
                'HU Exam Arena',
              ];
              final tabName = _tabController.index < activeTabNames.length
                  ? activeTabNames[_tabController.index]
                  : 'Tab ${_tabController.index}';
              BetaBugReporter.openReportSheet(
                context,
                screenName: 'ChapterLearningScreen',
                courseCode: courseCode,
                chapterNumber: chNum,
                activeTab: tabName,
              );
            },
          ),
          PopupMenuButton<_ReadingSize>(
            tooltip: 'Reading size',
            icon: const Icon(Icons.text_fields_rounded, color: Colors.white70),
            onSelected: (size) => setState(() => _readingSize = size),
            itemBuilder: (_) => _ReadingSize.values
                .map(
                  (size) => PopupMenuItem<_ReadingSize>(
                    value: size,
                    child: Row(
                      children: [
                        if (_readingSize == size)
                          const Icon(Icons.check, size: 18)
                        else
                          const SizedBox(width: 18),
                        const SizedBox(width: 8),
                        Text(_readingSizeLabel(size)),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xFF0B102E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _langPill('EN', EagleLang.en),
                    _langPill('+OM', EagleLang.om),
                    _langPill('+AM', EagleLang.am),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFF00F0FF),
          tabs: const [
            Tab(text: '🌱 1. Root & Tree'),
            Tab(text: '📚 2. 5 Lessons'),
            Tab(text: '🔥 3. Misconceptions'),
            Tab(text: '🧠 4. Retrieval'),
            Tab(text: '🪤 5. HU Exam Traps'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRootAndTreeTab(chapter),
          _buildLessonsTab(chapter),
          _buildMisconceptionsTab(chapter),
          _buildRetrievalTab(chapter),
          _buildExamTrapsTab(chapter),
        ],
      ),
    );
  }

  Widget _buildRootAndTreeTab(Map<String, dynamic> chapter) {
    final preTest = chapter['pre_test'] as Map<String, dynamic>?;
    final knowledgeTree = (chapter['knowledge_tree'] as List?) ?? [];

    final rawCourseCode = (chapter['course_code'] as String?) ??
        (chapter['course_id'] as String?) ??
        (widget.data['course_code'] as String?) ??
        (widget.data['course_id'] as String?) ??
        '';
    final courseCode = rawCourseCode.replaceAll('_', ' ').trim().toUpperCase();
    String foundationTitle = '🌱 Root-First Foundation';
    if (courseCode.contains('MATH')) {
      foundationTitle = '🌱 Root-First Foundation (Why Mathematics Exists)';
    } else if (courseCode.contains('PSYC')) {
      foundationTitle = '🌱 Root-First Foundation (Why Psychology Exists)';
    } else if (courseCode.contains('GEES')) {
      foundationTitle = '🌱 Root-First Foundation (Why Geography Exists)';
    } else if (courseCode.contains('PHIL')) {
      foundationTitle = '🌱 Root-First Foundation (Why Philosophy Exists)';
    }

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        if (chapter['mission'] is Map) ...[
          _sectionCard(
            '🦅 Chapter Mission',
            _bilingualBlock(chapter['mission'] as Map<String, dynamic>),
          ),
          const SizedBox(height: 16),
        ],
        if (chapter['root_foundation'] is Map) ...[
          _sectionCard(
            foundationTitle,
            _bilingualBlock(chapter['root_foundation'] as Map<String, dynamic>),
          ),
          const SizedBox(height: 16),
        ],
        _sectionCard(
          '🌳 Visual Knowledge Tree',
          Column(
            children: knowledgeTree.map((node) {
              final n = (node as Map<String, dynamic>?) ?? {};
              return ListTile(
                leading: Text(
                  (n['icon'] as String?) ?? '',
                  style: const TextStyle(fontSize: 24),
                ),
                title: buildFormattedText(
                  (n['title_en'] as String?) ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                subtitle: _currentLang != EagleLang.en
                    ? buildFormattedText(
                        ((_currentLang == EagleLang.om
                                ? n['title_om']
                                : n['title_am']) as String?) ??
                            '',
                        style: const TextStyle(color: Color(0xFF00F0FF)),
                      )
                    : null,
              );
            }).toList(),
          ),
        ),
        if (preTest != null) ...[
          const SizedBox(height: 16),
          _sectionCard(
            (preTest['badge'] as String?) ?? 'Pre-Test',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (preTest['question'] is Map) ...[
                  _bilingualBlock(preTest['question'] as Map<String, dynamic>),
                  const SizedBox(height: 12),
                ],
                ...((preTest['options'] as List?) ?? []).asMap().entries.map((e) {
                  final selected = _preTestSelected == e.key;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: selected
                            ? const Color(0xFF2563EB).withValues(alpha: 0.3)
                            : null,
                        side: BorderSide(
                          color: selected
                              ? const Color(0xFF00F0FF)
                              : Colors.white24,
                        ),
                      ),
                      onPressed: () => setState(() => _preTestSelected = e.key),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: buildFormattedText(
                            e.value?.toString() ?? '',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                if (_preTestSelected != null && preTest['hook_reveal'] is Map) ...[
                  const SizedBox(height: 10),
                  _bilingualBlock(preTest['hook_reveal'] as Map<String, dynamic>),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLessonsTab(Map<String, dynamic> chapter) {
    final lessons = (chapter['lessons'] as List?) ?? [];
    final rawCourseCode = widget.displayCourseCode ??
        (chapter['course_code'] as String?) ??
        (chapter['course_id'] as String?) ??
        (widget.data['course_code'] as String?) ??
        (widget.data['course_id'] as String?) ??
        'PHIL 1011';
    final courseCode = rawCourseCode.replaceAll('_', ' ').trim();
    final effectiveChapNum = widget.displayChapterNumber ??
        (chapter['chapter_number'] as int?) ?? 1;

    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: lessons.length,
      itemBuilder: (_, idx) {
        final lesson = (lessons[idx] as Map<String, dynamic>?) ?? {};
        final points = (lesson['key_points'] as List?) ?? [];
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF151B4A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF00F0FF).withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildFormattedText(
                _tr(lesson, 'title'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF00F0FF),
                ),
              ),
              if (lesson['real_life_hook'] is Map) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF311042),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFEC4899)),
                  ),
                  child: _bilingualBlock(
                    lesson['real_life_hook'] as Map<String, dynamic>,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              LessonMultimediaSection(
                courseCode: courseCode,
                chapterNumber: effectiveChapNum,
                lessonIndex: idx,
                lang: _currentLang,
                lessonTitle: (lesson['title'] is Map)
                    ? ((lesson['title'] as Map<String, dynamic>)['en'] as String? ?? '')
                    : '',
                videoUrl: (lesson['video_url'] as String?) ?? (chapter['video_url'] as String?),
                audioAsset: (lesson['audio_asset'] as String?) ?? (chapter['audio_asset'] as String?),
              ),
              ...points.map((pt) {
                final p = (pt as Map<String, dynamic>?) ?? {};
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (p['badge'] != null)
                        Chip(
                          backgroundColor: const Color(0xFF1E3A8A),
                          label: buildFormattedText(
                            p['badge'] as String? ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      _bilingualBlock(p),
                    ],
                  ),
                );
              }),
              if (lesson['eagle_tip'] is Map) ...[
                const Divider(color: Colors.white24),
                _bilingualBlock(lesson['eagle_tip'] as Map<String, dynamic>),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildMisconceptionsTab(Map<String, dynamic> chapter) {
    final misconceptions = (chapter['misconception_destroyer'] as List?) ?? [];
    if (misconceptions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF14183E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00F0FF).withValues(alpha: 0.35)),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt_rounded, size: 44, color: Color(0xFF00F0FF)),
                SizedBox(height: 12),
                Text(
                  'Misconceptions Coming Soon',
                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Focus on the Deep Dive Lessons & Haramaya Past Exam Traps for this chapter!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: misconceptions.length,
      itemBuilder: (_, idx) {
        final item = misconceptions[idx];
        final m = (item as Map<String, dynamic>?) ?? {};
        final id = (m['id'] as String?) ?? '$idx';
        final chosen = _miscSelected[id];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _sectionCard(
            '⚡ Misconception Destroyer',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (m['claim'] is Map)
                  _bilingualBlock(m['claim'] as Map<String, dynamic>),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (!_miscSelected.containsKey(id)) {
                            EagleStateController.instance.recordMisconceptionCompleted(id);
                          }
                          setState(() => _miscSelected[id] = 'TRUE');
                        },
                        child: const Text('I Believe This (True)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E),
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () {
                          if (!_miscSelected.containsKey(id)) {
                            widget.onEarnEis(10);
                            EagleStateController.instance.recordMisconceptionCompleted(id);
                          }
                          setState(() => _miscSelected[id] = 'FALSE');
                        },
                        child: const Text('Trap! (False)'),
                      ),
                    ),
                  ],
                ),
                if (chosen != null && m['destruction'] is Map) ...[
                  const SizedBox(height: 14),
                  _bilingualBlock(m['destruction'] as Map<String, dynamic>),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRetrievalTab(Map<String, dynamic> chapter) {
    final retrievalPrompts = (chapter['retrieval_prompts'] as List?) ?? [];
    if (retrievalPrompts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF14183E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.35)),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.psychology_rounded, size: 44, color: Color(0xFFA855F7)),
                SizedBox(height: 12),
                Text(
                  'Active Retrieval Coming Soon',
                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Focus on the Deep Dive Lessons & Haramaya Past Exam Traps for this chapter!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: retrievalPrompts.length,
      itemBuilder: (_, idx) {
        final r = (retrievalPrompts[idx] as Map<String, dynamic>?) ?? {};
        final revealed = _revealedRetrievals.contains(idx);
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _sectionCard(
            (r['badge'] as String?) ?? 'Prompt #${idx + 1}',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (r['prompt'] is Map)
                  _bilingualBlock(r['prompt'] as Map<String, dynamic>),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        if (!revealed) {
                          widget.onEarnEis(15);
                          final promptId = (r['id'] as String?) ??
                              'prompt_${widget.displayChapterNumber ?? chapter['chapter_number']}_$idx';
                          EagleStateController.instance.recordRetrievalCompleted(promptId);
                        }
                        setState(() => _revealedRetrievals.add(idx));
                      },
                      icon: const Icon(Icons.visibility),
                      label: const Text('Reveal Answer (+15 EIS)'),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Skip for Now →'),
                    ),
                  ],
                ),
                if (revealed && r['ideal_answer'] is Map) ...[
                  const SizedBox(height: 12),
                  _bilingualBlock(r['ideal_answer'] as Map<String, dynamic>),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExamTrapsTab(Map<String, dynamic> chapter) {
    final mergedChapterData = Map<String, dynamic>.from(widget.data);
    final chMap = Map<String, dynamic>.from(chapter);
    if (widget.displayChapterNumber != null) {
      chMap['chapter_number'] = widget.displayChapterNumber!;
      mergedChapterData['chapter_number'] = widget.displayChapterNumber!;
    }
    if (widget.displayCourseCode != null) {
      chMap['course_code'] = widget.displayCourseCode!;
      mergedChapterData['course_code'] = widget.displayCourseCode!;
    } else if (!mergedChapterData.containsKey('course_code') && chapter.containsKey('course_code')) {
      mergedChapterData['course_code'] = chapter['course_code'];
    }
    mergedChapterData['chapter'] = chMap;

    return HuExamArena(
      chapterData: mergedChapterData,
      lang: _currentLang,
      onEarnEis: widget.onEarnEis,
    );
  }

  Widget _sectionCard(String badge, Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF151B4A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00F0FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildFormattedText(
            badge,
            style: const TextStyle(
              color: Color(0xFF00F0FF),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
