import 'package:flutter/material.dart';
import '../services/eagle_state_controller.dart';
import '../theme/eagle_theme.dart';
import '../utils/course_catalog.dart';
import '../widgets/beta_bug_reporter.dart';
import '../widgets/eagle_glass.dart';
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
  final String? assetPath;

  const ChapterLearningScreen({
    super.key,
    required this.data,
    required this.lang,
    required this.onLangChanged,
    required this.onEarnEis,
    this.initialTab = 0,
    this.displayChapterNumber,
    this.displayCourseCode,
    this.assetPath,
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _recordChapterOpened();
      }
    });
    if (widget.initialTab == 4) {
      _markChapterCompleted();
    }
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _recordChapterOpened();
      }
      if (_tabController.index == 4) {
        _markChapterCompleted();
      }
    });
  }

  void _recordChapterOpened() {
    final chapter =
        (widget.data['chapter'] as Map<String, dynamic>?) ?? widget.data;
    final rawCourseCode = (widget.displayCourseCode ??
            (chapter['course_code'] as String?) ??
            (widget.data['course_code'] as String?) ??
            '')
        .trim();
    if (rawCourseCode.isEmpty) return;
    final dynamic rawChapNum = widget.displayChapterNumber ??
        chapter['chapter_number'] ??
        chapter['chapter_num'] ??
        widget.data['chapter_number'];
    final int chapterNum = (rawChapNum is num)
        ? rawChapNum.toInt()
        : (rawChapNum is String ? int.tryParse(rawChapNum) ?? 1 : 1);

    final meta = CourseCatalog.findCourse(rawCourseCode);
    final rawTitle = chapter['title_en'] ??
        chapter['chapter_title'] ??
        chapter['title'] ??
        'Chapter $chapterNum';
    final chapterTitle = rawTitle is Map
        ? (rawTitle['en'] ?? 'Chapter $chapterNum').toString()
        : rawTitle.toString();
    final asset = widget.assetPath ??
        CourseCatalog.resolveChapterAssetPath(rawCourseCode, chapterNum);
    final progress = ((_tabController.index + 1) / 5.0).clamp(0.2, 1.0);

    EagleStateController.instance.recordChapterOpened(
      courseCode: meta.code,
      courseTitle: meta.shortTitle,
      chapterNumber: chapterNum,
      chapterTitle: chapterTitle,
      assetPath: asset,
      chapterProgress: progress,
    );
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
    final c = EagleColors.of(context);
    final en = (map['en']?.toString()) ?? '';
    final local = (_currentLang == EagleLang.om
        ? map['om']
        : _currentLang == EagleLang.am
            ? map['am']
            : null)?.toString();

    final isAo = _currentLang == EagleLang.om;
    final localFill = isAo ? c.aoFill : c.amFill;
    final localBorder = isAo ? c.aoBorder : c.amBorder;
    final localText = isAo ? c.aoText : c.amText;
    final localBold = isAo ? c.aoBold : c.amBold;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EagleFormattedContent(
          rawText: en,
          style: TextStyle(
            color: c.textPrimary,
            fontSize: _englishBodyFontSize,
            height: _bodyLineHeight,
          ),
          accentColor: c.accentCyan,
        ),
        if (local != null && local.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: localFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: localBorder),
            ),
            child: EagleFormattedContent(
              rawText: local,
              style: TextStyle(
                color: localText,
                fontSize: _localBodyFontSize,
                height: _bodyLineHeight,
              ),
              boldColor: localBold,
              accentColor: localBold,
            ),
          ),
        ],
      ],
    );
  }

  Widget _langPill(String label, EagleLang value) {
    final c = EagleColors.of(context);
    final active = _currentLang == value;
    return GestureDetector(
      onTap: () => _changeLang(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          gradient: active
              ? LinearGradient(
                  colors: [c.accentCyan, c.accentPurple],
                )
              : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : c.textSecondary,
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

  void _openReadingSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final c = EagleColors.of(ctx);
          final isLight = c.isLight;
          return EagleGlassModal(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            accentColor: c.accentCyan,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.divider,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Reading & Display Settings',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Text Size',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: _ReadingSize.values.map((size) {
                    final selected = _readingSize == size;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: size == _ReadingSize.extraLarge ? 0 : 8,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            setState(() => _readingSize = size);
                            setSheetState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? c.accentCyan.withValues(alpha: c.isLight ? 0.16 : 0.24)
                                  : c.chipBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected ? c.accentCyan : c.borderSubtle,
                                width: selected ? 1.5 : 1.0,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _readingSizeLabel(size),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                                  color: selected ? c.accentCyan : c.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Divider(color: c.divider, height: 1),
                const SizedBox(height: 14),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    EagleStateController.instance.setLightMode(!isLight);
                    setSheetState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: c.chipBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isLight ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          color: isLight ? c.accentGold : c.accentCyan,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isLight ? 'Light Mode (Daylight Glass)' : 'Dark Mode (Dorm Night Glass)',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: c.textPrimary,
                                ),
                              ),
                              Text(
                                'Tap to switch to ${isLight ? 'Dark' : 'Light'} Mode',
                                style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isLight ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                          color: c.accentCyan,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final chapter = (widget.data['chapter'] as Map<String, dynamic>?) ?? widget.data;
    return EagleAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: c.appBarBg,
          foregroundColor: c.textPrimary,
          elevation: 0,
        title: Text(
          widget.displayChapterNumber != null && chapter['title'] is Map
              ? _tr(chapter, 'title').replaceFirst(RegExp(r'Chapter \d+'), 'Chapter ${widget.displayChapterNumber}')
              : _tr(chapter, 'title'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: c.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Report a Bug (Beta QA)',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: Icon(
              Icons.bug_report_rounded,
              color: c.accentDanger,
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
          IconButton(
            tooltip: 'Reading & Theme Settings',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: Icon(Icons.text_fields_rounded, color: c.textSecondary),
            onPressed: _openReadingSettingsSheet,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: c.chipBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: c.accentCyan.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _langPill('EN', EagleLang.en),
                    _langPill('+AO', EagleLang.om),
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
          indicatorColor: c.accentCyan,
          labelColor: c.accentCyan,
          unselectedLabelColor: c.textSecondary,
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
          Builder(
            builder: (ctx) {
              final c = EagleColors.of(ctx);
              return Column(
                children: knowledgeTree.map((node) {
                  final n = (node as Map<String, dynamic>?) ?? {};
                  return ListTile(
                    leading: Text(
                      (n['icon'] as String?) ?? '',
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: buildFormattedText(
                      (n['title_en'] as String?) ?? '',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: c.textPrimary,
                      ),
                    ),
                    subtitle: _currentLang != EagleLang.en
                        ? buildFormattedText(
                            ((_currentLang == EagleLang.om
                                    ? n['title_om']
                                    : n['title_am']) as String?) ??
                                '',
                            style: TextStyle(
                              color: _currentLang == EagleLang.om
                                  ? c.aoBold
                                  : c.amBold,
                            ),
                          )
                        : null,
                  );
                }).toList(),
              );
            },
          ),
        ),
        if (preTest != null) ...[
          const SizedBox(height: 16),
          _sectionCard(
            (preTest['badge'] as String?) ?? 'Pre-Test',
            Builder(
              builder: (ctx) {
                final c = EagleColors.of(ctx);
                return Column(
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
                                ? c.accentCyan.withValues(alpha: c.isLight ? 0.14 : 0.22)
                                : c.optionBg,
                            side: BorderSide(
                              color: selected ? c.accentCyan : c.borderSubtle,
                              width: selected ? 1.5 : 1.0,
                            ),
                          ),
                          onPressed: () => setState(() => _preTestSelected = e.key),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: buildFormattedText(
                                e.value?.toString() ?? '',
                                style: TextStyle(color: c.textPrimary),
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
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLessonsTab(Map<String, dynamic> chapter) {
    final c = EagleColors.of(context);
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
        return EagleGlassCard(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(18),
          borderRadius: 20,
          accentColor: c.accentCyan,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildFormattedText(
                _tr(lesson, 'title'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: c.accentCyan,
                ),
              ),
              if (lesson['real_life_hook'] is Map) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.hookBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.hookBorder),
                  ),
                  child: _bilingualBlock(
                    lesson['real_life_hook'] as Map<String, dynamic>,
                  ),
                ),
              ],
              const SizedBox(height: 16),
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
              const SizedBox(height: 8),
              ...points.map((pt) {
                final p = (pt as Map<String, dynamic>?) ?? {};
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (p['badge'] != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: c.badgeBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: c.badgeBorder),
                          ),
                          child: buildFormattedText(
                            p['badge'] as String? ?? '',
                            maxLines: 3,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              height: 1.35,
                              color: c.badgeText,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _bilingualBlock(p),
                    ],
                  ),
                );
              }),
              if (lesson['eagle_tip'] is Map) ...[
                Divider(color: c.divider),
                const SizedBox(height: 8),
                _bilingualBlock(lesson['eagle_tip'] as Map<String, dynamic>),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildMisconceptionsTab(Map<String, dynamic> chapter) {
    final c = EagleColors.of(context);
    final misconceptions = (chapter['misconception_destroyer'] as List?) ?? [];
    if (misconceptions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: EagleGlassCard(
            padding: const EdgeInsets.all(22),
            borderRadius: 20,
            accentColor: c.accentCyan,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt_rounded, size: 44, color: c.accentCyan),
                const SizedBox(height: 12),
                Text(
                  'Misconceptions Coming Soon',
                  style: TextStyle(color: c.textPrimary, fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Focus on the Deep Dive Lessons & Haramaya Past Exam Traps for this chapter!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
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
    final c = EagleColors.of(context);
    final retrievalPrompts = (chapter['retrieval_prompts'] as List?) ?? [];
    if (retrievalPrompts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: EagleGlassCard(
            padding: const EdgeInsets.all(22),
            borderRadius: 20,
            accentColor: c.accentPurple,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.psychology_rounded, size: 44, color: c.accentPurple),
                const SizedBox(height: 12),
                Text(
                  'Active Retrieval Coming Soon',
                  style: TextStyle(color: c.textPrimary, fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Focus on the Deep Dive Lessons & Haramaya Past Exam Traps for this chapter!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.35),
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
    final c = EagleColors.of(context);
    return EagleGlassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      borderRadius: 20,
      accentColor: c.accentCyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildFormattedText(
            badge,
            style: TextStyle(
              color: c.accentCyan,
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
