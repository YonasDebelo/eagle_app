import 'package:flutter/material.dart';
import 'services/eagle_state_controller.dart';
import 'services/chapter_repository.dart';
import 'theme/eagle_theme.dart';
import 'widgets/eagle_painters.dart';
import 'screens/course_detail_screen.dart';
import 'screens/psychology_course_screen.dart';
import 'screens/geography_course_screen.dart';
import 'screens/math_course_screen.dart';
import 'screens/physics_course_screen.dart';
import 'screens/economics_course_screen.dart';
import 'screens/english_course_screen.dart';
import 'screens/civics_course_screen.dart';
import 'screens/history_course_screen.dart';
import 'screens/anthropology_course_screen.dart';
import 'screens/inclusiveness_course_screen.dart';
import 'screens/chapter_learning_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/universal_mock_exam_screen.dart';
import 'utils/course_catalog.dart';
import 'widgets/telegram_community_card.dart';
import 'widgets/beta_bug_reporter.dart';
import 'widgets/eagle_glass.dart';

export 'services/eagle_state_controller.dart' show EagleLang, EagleStateController;
export 'services/chapter_repository.dart';
export 'services/exam_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EagleStateController.instance.init();
  runApp(const EagleApp());
}

class EagleApp extends StatelessWidget {
  const EagleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: EagleStateController.instance.isLightModeNotifier,
      builder: (context, isLight, _) {
        return MaterialApp(
          title: 'EAGLE — Haramaya University',
          debugShowCheckedModeBanner: false,
          theme: EagleTheme.lightTheme,
          darkTheme: EagleTheme.darkTheme,
          themeMode: isLight ? ThemeMode.light : ThemeMode.dark,
          home: ListenableBuilder(
            listenable: EagleStateController.instance,
            builder: (context, _) {
              final controller = EagleStateController.instance;
              if (!controller.completedOnboarding) {
                return OnboardingScreen(
                  initialLang: controller.lang,
                  initialStream: controller.selectedStream,
                  initialDreamDept: controller.targetDepartment,
                  onComplete: (lang, stream, dreamDept) {
                    controller.completeOnboarding(
                      lang: lang,
                      stream: stream,
                      dreamDept: dreamDept,
                    );
                  },
                );
              }
              return MainShell(
                lang: controller.lang,
                onLangChanged: controller.setLanguage,
                isPremium: controller.isPremiumUnlocked,
                onUnlockPremium: controller.unlockPremium,
                eisScore: controller.eisScore,
                onAddEis: controller.addEisPoints,
                stream: controller.selectedStream,
                dreamDept: controller.targetDepartment,
                onReplayOrientation: controller.resetOnboarding,
              );
            },
          ),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final EagleLang lang;
  final ValueChanged<EagleLang> onLangChanged;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final int eisScore;
  final ValueChanged<int> onAddEis;
  final Map<String, dynamic>? chapterData;
  final Map<String, dynamic>? chapter2Data;
  final Map<String, dynamic>? chapter3Data;
  final Map<String, dynamic>? chapter4Data;
  final Map<String, dynamic>? chapter5Data;
  final Map<String, dynamic>? chapter6Data;
  final String stream;
  final String dreamDept;
  final VoidCallback onReplayOrientation;

  const MainShell({
    super.key,
    required this.lang,
    required this.onLangChanged,
    required this.isPremium,
    required this.onUnlockPremium,
    required this.eisScore,
    required this.onAddEis,
    this.chapterData,
    this.chapter2Data,
    this.chapter3Data,
    this.chapter4Data,
    this.chapter5Data,
    this.chapter6Data,
    required this.stream,
    required this.dreamDept,
    required this.onReplayOrientation,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int? _selectedCourseIndex; // null = vertical course list, 0..7 = course chapter drill-down
  String _selectedStreamFilter = 'ALL'; // 'ALL', 'NATURAL', 'SOCIAL'
  bool _compactConceptView = true; // Matches concept image proportions
  late AnimationController _eagleFlightController;

  @override
  void initState() {
    super.initState();
    _eagleFlightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _eagleFlightController.dispose();
    super.dispose();
  }

  void _switchTab(int idx) {
    if (idx == 0) {
      _eagleFlightController.forward(from: 0.0);
    }
    if (idx == 2) {
      _showEagleCenterHowToLearnModal();
      return;
    }
    if (idx == 1 && _currentIndex == 1 && _selectedCourseIndex != null) {
      setState(() => _selectedCourseIndex = null);
      return;
    }
    setState(() => _currentIndex = idx);
  }

  void _openChapter1({int initialTab = 0}) async {
    try {
      final data = await ChapterRepository.instance.loadChapter('assets/data/logic_chapter_1_trilingual.json');
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChapterLearningScreen(
              data: data,
              lang: EagleStateController.instance.lang,
              onLangChanged: EagleStateController.instance.setLanguage,
              onEarnEis: EagleStateController.instance.addEisPoints,
              initialTab: initialTab,
              displayCourseCode: 'PHIL 1011',
              displayChapterNumber: 1,
              assetPath: 'assets/data/logic_chapter_1_trilingual.json',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error loading Chapter 1: $e');
    }
  }

  Future<void> _openLastChapter(LastOpenedChapter last) async {
    try {
      final data = await ChapterRepository.instance.loadChapter(last.assetPath);
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChapterLearningScreen(
              data: data,
              lang: EagleStateController.instance.lang,
              onLangChanged: EagleStateController.instance.setLanguage,
              onEarnEis: EagleStateController.instance.addEisPoints,
              initialTab: 0,
              displayCourseCode: last.courseCode,
              displayChapterNumber: last.chapterNumber,
              assetPath: last.assetPath,
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error loading chapter ${last.assetPath}: $e');
    }
  }

  void _openCoc30Simulator() {
    final ctrl = EagleStateController.instance;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UniversalMockExamScreen(
          mode: UniversalMockMode.coc30,
          courseCode: 'HU COC 30%',
          courseTitle: 'Haramaya Freshman Placement Exam Simulator',
          lang: widget.lang,
          isPremium: widget.isPremium,
          stream: ctrl.selectedStream,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
        ),
      ),
    );
  }

  void _showOfflineDownloadModal() {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        final c = EagleColors.of(dialogCtx);
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: EagleGlassModal(
              accentColor: c.accentCyan,
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.cloud_download_rounded, color: c.accentCyan),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Offline Dorm Pack Manager',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Study in your Haramaya dorm or library with zero Wi-Fi or mobile data.',
                    style: TextStyle(color: c.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.check_circle, color: c.accentSuccess),
                    title: Text('Chapter 1: Introducing Philosophy',
                        style: TextStyle(color: c.textPrimary)),
                    subtitle: Text(
                      'Trilingual Notes + 5 HU Exam Traps • Downloaded (2.4 MB)',
                      style: TextStyle(color: c.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.accentCyan,
                        foregroundColor: c.isLight ? Colors.white : Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEagleCenterHowToLearnModal() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final c = EagleColors.of(sheetCtx);
        return EagleGlassModal(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          padding: EdgeInsets.zero,
          accentColor: c.accentCyan,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.82,
            builder: (_, controller) => ListView(
              controller: controller,
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: c.divider,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '🦅 EAGLE CENTER: Why Smart Students Fail',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: c.accentCyan,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The problem is NEVER your intelligence. It is the learning strategy nobody taught you.',
                  style: TextStyle(color: c.textSecondary, fontSize: 15),
                ),
                const SizedBox(height: 20),
                _buildHowToLearnCard(
                  '1️⃣ The Illusion of Competence (Why Rereading Fails)',
                  'Staying awake until 3:00 AM rereading the same handout creates familiarity, NOT mastery. When you close the book and retrieve from memory, your brain builds permanent neural pathways.',
                  'Re-reading ≠ Learning. Retrieval = Mastery.',
                ),
                _buildHowToLearnCard(
                  '2️⃣ Root-First Learning (The Knowledge Tree)',
                  'Never memorize isolated definitions. Always ask WHY a chapter exists and what problem it solves first. Every concept is a branch connected to one root.',
                  'Understand the Root before memorizing the Leaves.',
                ),
                _buildHowToLearnCard(
                  '3️⃣ Forensic Exam Psychology (Teacher Traps)',
                  'University professors design distractors to catch passive memorizers. When you study WHY wrong choices were written, you see the exam through the instructor\'s eyes.',
                  'See What Other Students Miss.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHowToLearnCard(String title, String body, String rule) {
    final c = EagleColors.of(context);
    return EagleGlassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      borderRadius: 18,
      accentColor: c.accentCyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(body, style: TextStyle(color: c.textSecondary, height: 1.4)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: c.accentGold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '⚡ Law: $rule',
              style: TextStyle(
                color: c.accentGoldText,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final showConceptFrame = _compactConceptView && !isMobile;

    final innerShell = EagleAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _buildTopBar(),
        body: IndexedStack(
          index: _currentIndex > 2 ? _currentIndex - 1 : _currentIndex,
          children: [
            _buildHomeDashboard(),
            _buildCoursesTab(),
            _buildProgressScreen(),
            _buildProfileScreen(),
          ],
        ),
        bottomNavigationBar: _buildConceptBottomNav(),
      ),
    );

    if (!showConceptFrame) {
      return innerShell;
    }

    return Scaffold(
      backgroundColor: c.scaffoldBase,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: c.scaffoldBase,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: c.accentCyan.withValues(alpha: 0.35),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: c.accentCyan.withValues(alpha: 0.14),
                  blurRadius: 36,
                  spreadRadius: 4,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: innerShell,
          ),
        ),
      ),
    );
  }

  Widget _buildCoursesTab() {
    if (_selectedCourseIndex == null) {
      return _buildVerticalCourseList();
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() => _selectedCourseIndex = null);
      },
      child: _buildSelectedCourseScreen(),
    );
  }

  int _courseChapterCount(String code) {
    return CourseCatalog.totalChaptersForCourse(code);
  }

  Widget _buildSelectedCourseScreen() {
    void backToCourses() => setState(() => _selectedCourseIndex = null);
    switch (_selectedCourseIndex) {
      case 0:
        return CourseDetailScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onOpenChapter1: () => _openChapter1(initialTab: 0),
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 1:
        return PsychologyCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 2:
        return GeographyCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 3:
        return MathCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 4:
        return PhysicsCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 5:
        return EconomicsCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 6:
        return EnglishCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 7:
        return CivicsCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 8:
        return HistoryCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 9:
        return AnthropologyCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      case 10:
        return InclusivenessCourseScreen(
          lang: widget.lang,
          isPremium: widget.isPremium,
          onUnlockPremium: widget.onUnlockPremium,
          onEarnEis: widget.onAddEis,
          onLangChanged: widget.onLangChanged,
          onBack: backToCourses,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStreamFilterChip({
    required String label,
    required String streamId,
    required Color activeColor,
  }) {
    final c = EagleColors.of(context);
    final isSelected = _selectedStreamFilter == streamId;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _selectedStreamFilter = streamId),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: c.isLight ? 0.16 : 0.22)
              : c.chipBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : c.borderSubtle,
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: c.isLight ? 0.18 : 0.32),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected
                      ? (c.isLight ? c.textPrimary : Colors.white)
                      : c.textSecondary,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalCourseList() {
    final List<Map<String, dynamic>> displayedCourses;
    if (_selectedStreamFilter == 'NATURAL') {
      displayedCourses = [
        {
          'index': 0,
          'code': 'PHIL 1011',
          'icon': '🧠',
          'title': 'Logic & Critical Thinking',
          'fullTitle': 'Logic & Critical Thinking (PHIL 1011)',
          'stream': 'Common Course • 6 Chapters • Mid, Final & COC',
          'tag': '🔬 NATURAL SCIENCE',
          'gradient': const [Color(0xFF2563EB), Color(0xFF7C3AED)],
          'progress': 0.65,
        },
        {
          'index': 1,
          'code': 'PSYC 1011',
          'icon': '🏛️',
          'title': 'General Psychology',
          'fullTitle': 'General Psychology (PSYC 1011)',
          'stream': 'Common Course • 8 Chapters • Mid & Final',
          'tag': '🔬 NATURAL SCIENCE',
          'gradient': const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
          'progress': 0.20,
        },
        {
          'index': 2,
          'code': 'GEES 1011',
          'icon': '🌍',
          'title': 'Geography of Ethiopia and the Horn',
          'fullTitle': 'Geography of Ethiopia and the Horn (GEES 1011)',
          'stream': 'Common Course • 8 Chapters • Mid & Final',
          'tag': '🔬 NATURAL SCIENCE',
          'gradient': const [Color(0xFF059669), Color(0xFF0D9488)],
          'progress': 0.15,
        },
        {
          'index': 3,
          'code': 'MATH 1011',
          'icon': '📐',
          'title': 'Mathematics for Natural Sciences',
          'fullTitle': 'Mathematics for Natural Sciences (MATH 1011)',
          'stream': 'Natural Science Stream • 4 Calculus & Matrix Chapters',
          'tag': '🔬 NATURAL SCIENCE',
          'gradient': const [Color(0xFF0284C7), Color(0xFF0369A1)],
          'progress': 0.25,
        },
        {
          'index': 4,
          'code': 'PHYS 1011',
          'icon': '⚡',
          'title': 'General Physics',
          'fullTitle': 'General Physics (PHYS 1011)',
          'stream': 'Natural Science Stream • 7 Chapters • Mid & Final',
          'tag': '⚡ NATURAL SCIENCE',
          'gradient': const [Color(0xFFD97706), Color(0xFFEA580C)],
          'progress': 0.10,
        },
        {
          'index': 6,
          'code': 'FLEN 1011',
          'icon': '🇬🇧',
          'title': 'Communicative English Language Skills I',
          'fullTitle': 'Communicative English Language Skills I (FLEN 1011)',
          'stream': 'Common Course • 5 Units • 4 Verbatim HU Exams',
          'tag': '🔬 NATURAL SCIENCE',
          'gradient': const [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          'progress': 0.40,
        },
      ];
    } else if (_selectedStreamFilter == 'SOCIAL') {
      displayedCourses = [
        {
          'index': 6,
          'code': 'FLEN 1011',
          'icon': '🇬🇧',
          'title': 'Communicative English Language Skills I',
          'fullTitle': 'Communicative English Language Skills I (FLEN 1011)',
          'stream': 'Common Course • 5 Units • 4 Verbatim HU Exams',
          'tag': '⚖️ SOCIAL SCIENCE',
          'gradient': const [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          'progress': 0.40,
        },
        {
          'index': 3,
          'code': 'MATH 1011-SS',
          'icon': '📐',
          'title': 'Mathematics for Social Sciences',
          'fullTitle': 'Mathematics for Social Sciences (MATH 1011-SS)',
          'stream': 'Social Science Stream • 4 Dedicated Chapters',
          'tag': '⚖️ SOCIAL SCIENCE',
          'gradient': const [Color(0xFF0284C7), Color(0xFF0369A1)],
          'progress': 0.25,
        },
        {
          'index': 5,
          'code': 'ECON 1011',
          'icon': '📈',
          'title': 'Introduction to Economics',
          'fullTitle': 'Introduction to Economics (ECON 1011)',
          'stream': 'Social Science Stream • 6 Chapters • Mid & Final',
          'tag': '⚖️ SOCIAL SCIENCE',
          'gradient': const [Color(0xFF059669), Color(0xFF10B981)],
          'progress': 0.10,
        },
        {
          'index': 7,
          'code': 'MCED 1011',
          'icon': '⚖️',
          'title': 'Moral & Citizenship Education',
          'fullTitle': 'Moral and Citizenship Education (MCED 1011 / MCIE 1012)',
          'stream': 'Social Science Stream • 4 Chapters • Mid & Final Papers',
          'tag': '⚖️ SOCIAL SCIENCE',
          'gradient': const [Color(0xFF854D0E), Color(0xFFD97706)],
          'progress': 0.20,
        },
        {
          'index': 8,
          'code': 'HIST 1012',
          'icon': '📜',
          'title': 'History of Ethiopia & the Horn',
          'fullTitle': 'History of Ethiopia and the Horn (HIST 1012)',
          'stream': 'Social Science Stream • 7 Units • Midterm & Final',
          'tag': '⚖️ SOCIAL SCIENCE',
          'gradient': const [Color(0xFF78350F), Color(0xFFB45309)],
          'progress': 0.15,
        },
        {
          'index': 9,
          'code': 'ANTH 1012',
          'icon': '🌍',
          'title': 'Social Anthropology',
          'fullTitle': 'Social Anthropology (ANTH 1012)',
          'stream': 'Social Science Stream • 7 Units • Midterm & Final',
          'tag': '⚖️ SOCIAL SCIENCE',
          'gradient': const [Color(0xFF0F766E), Color(0xFF14B8A6)],
          'progress': 0.15,
        },
        {
          'index': 10,
          'code': 'SNIE 1012',
          'icon': '🤝',
          'title': 'Inclusiveness',
          'fullTitle': 'Inclusiveness (SNIE 1012)',
          'stream': 'Social Science Stream • 6 Chapters • Mid & Final Exams',
          'tag': '⚖️ SOCIAL SCIENCE',
          'gradient': const [Color(0xFF4338CA), Color(0xFF6D28D9)],
          'progress': 0.15,
        },
      ];
    } else {
      displayedCourses = [
        {
          'index': 0,
          'code': 'PHIL 1011',
          'icon': '🧠',
          'title': 'Logic & Critical Thinking',
          'fullTitle': 'Logic & Critical Thinking (PHIL 1011)',
          'stream': 'Common Course • 6 Chapters • Mid, Final & COC',
          'tag': '🏛️ COMMON COURSE',
          'gradient': const [Color(0xFF2563EB), Color(0xFF7C3AED)],
          'progress': 0.65,
        },
        {
          'index': 1,
          'code': 'PSYC 1011',
          'icon': '🏛️',
          'title': 'General Psychology',
          'fullTitle': 'General Psychology (PSYC 1011)',
          'stream': 'Common Course • 8 Chapters • Mid & Final',
          'tag': '🏛️ COMMON COURSE',
          'gradient': const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
          'progress': 0.20,
        },
        {
          'index': 2,
          'code': 'GEES 1011',
          'icon': '🌍',
          'title': 'Geography of Ethiopia and the Horn',
          'fullTitle': 'Geography of Ethiopia and the Horn (GEES 1011)',
          'stream': 'Common Course • 8 Chapters • Mid & Final',
          'tag': '🏛️ COMMON COURSE',
          'gradient': const [Color(0xFF059669), Color(0xFF0D9488)],
          'progress': 0.15,
        },
        {
          'index': 3,
          'code': 'MATH 1011',
          'icon': '📐',
          'title': 'Mathematics for Natural & Social Sciences',
          'fullTitle': 'Mathematics for Natural & Social Sciences (MATH 1011)',
          'stream': 'Both Streams • 4 NS + 4 SS Chapters',
          'tag': '📐 BOTH STREAMS',
          'gradient': const [Color(0xFF0284C7), Color(0xFF0369A1)],
          'progress': 0.25,
        },
        {
          'index': 4,
          'code': 'PHYS 1011',
          'icon': '⚡',
          'title': 'General Physics',
          'fullTitle': 'General Physics (PHYS 1011)',
          'stream': 'Natural Science Stream • 7 Chapters • Mid & Final',
          'tag': '⚡ NATURAL SCIENCE',
          'gradient': const [Color(0xFFD97706), Color(0xFFEA580C)],
          'progress': 0.10,
        },
        {
          'index': 5,
          'code': 'ECON 1011',
          'icon': '📈',
          'title': 'Introduction to Economics',
          'fullTitle': 'Introduction to Economics (ECON 1011)',
          'stream': 'Social Science Stream • 6 Chapters • Mid & Final',
          'tag': '📈 SOCIAL SCIENCE',
          'gradient': const [Color(0xFF059669), Color(0xFF10B981)],
          'progress': 0.10,
        },
        {
          'index': 6,
          'code': 'FLEN 1011',
          'icon': '🇬🇧',
          'title': 'Communicative English Language Skills I',
          'fullTitle': 'Communicative English Language Skills I (FLEN 1011)',
          'stream': 'Common Course • 5 Units • 4 Verbatim HU Exams',
          'tag': '🇬🇧 COMMON COURSE',
          'gradient': const [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          'progress': 0.40,
        },
        {
          'index': 7,
          'code': 'MCED 1011',
          'icon': '⚖️',
          'title': 'Moral & Citizenship Education',
          'fullTitle': 'Moral and Citizenship Education (MCED 1011 / MCIE 1012)',
          'stream': 'Social Science Stream • 4 Chapters • Mid & Final Papers',
          'tag': '⚖️ SOCIAL SCIENCE',
          'gradient': const [Color(0xFF854D0E), Color(0xFFD97706)],
          'progress': 0.20,
        },
        {
          'index': 8,
          'code': 'HIST 1012',
          'icon': '📜',
          'title': 'History of Ethiopia & the Horn',
          'fullTitle': 'History of Ethiopia and the Horn (HIST 1012)',
          'stream': 'Social Science Stream • 7 Units • Midterm & Final',
          'tag': '📜 SOCIAL SCIENCE',
          'gradient': const [Color(0xFF78350F), Color(0xFFB45309)],
          'progress': 0.15,
        },
        {
          'index': 9,
          'code': 'ANTH 1012',
          'icon': '🌍',
          'title': 'Social Anthropology',
          'fullTitle': 'Social Anthropology (ANTH 1012)',
          'stream': 'Social Science Stream • 7 Units • Midterm & Final',
          'tag': '🌍 SOCIAL SCIENCE',
          'gradient': const [Color(0xFF0F766E), Color(0xFF14B8A6)],
          'progress': 0.15,
        },
        {
          'index': 10,
          'code': 'SNIE 1012',
          'icon': '🤝',
          'title': 'Inclusiveness',
          'fullTitle': 'Inclusiveness (SNIE 1012)',
          'stream': 'Social Science Stream • 6 Chapters • Mid & Final Exams',
          'tag': '🤝 SOCIAL SCIENCE',
          'gradient': const [Color(0xFF4338CA), Color(0xFF6D28D9)],
          'progress': 0.15,
        },
      ];
    }

    final themeColors = EagleColors.of(context);
    final ctrl = EagleStateController.instance;
    for (final c in displayedCourses) {
      final code = c['code'] as String;
      c['progress'] = ctrl.courseProgress(code, _courseChapterCount(code));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        // Header Banner
        EagleGlassCard(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(18),
          borderRadius: 20,
          enableBlur: true,
          accentColor: _selectedStreamFilter == 'NATURAL'
              ? themeColors.accentSuccess
              : (_selectedStreamFilter == 'SOCIAL'
                  ? themeColors.accentGold
                  : themeColors.accentCyan),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.school_rounded,
                    color: _selectedStreamFilter == 'SOCIAL'
                        ? themeColors.accentGoldText
                        : themeColors.accentCyan,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selectedStreamFilter == 'NATURAL'
                          ? (widget.lang == EagleLang.om
                              ? '🔬 Saayinsii Uumamaa • Sem 1 (${displayedCourses.length})'
                              : (widget.lang == EagleLang.am
                                  ? '🔬 የተፈጥሮ ሳይንስ ዘርፍ • ሴም 1 (${displayedCourses.length})'
                                  : '🔬 Natural Science Stream • Sem 1 (${displayedCourses.length})'))
                          : (_selectedStreamFilter == 'SOCIAL'
                              ? (widget.lang == EagleLang.om
                                  ? '⚖️ Saayinsii Hawaasaa • Sem 1 (${displayedCourses.length})'
                                  : (widget.lang == EagleLang.am
                                      ? '⚖️ የማህበራዊ ሳይንስ ዘርፍ • ሴም 1 (${displayedCourses.length})'
                                      : '⚖️ Social Science Stream • Sem 1 (${displayedCourses.length})'))
                              : (widget.lang == EagleLang.om
                                  ? '🦅 Koorsiiwwan Yuunivarsiitii Haramaayaa (${displayedCourses.length})'
                                  : (widget.lang == EagleLang.am
                                      ? '🦅 የሐረማያ ዩኒቨርሲቲ የትምህርት ኮርሶች (${displayedCourses.length})'
                                      : '🦅 Haramaya University Courses (${displayedCourses.length})'))),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _selectedStreamFilter == 'SOCIAL'
                            ? themeColors.accentGoldText
                            : themeColors.accentCyan,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                widget.lang == EagleLang.om
                    ? 'Koorsiiwwan Semisteera 1ffaa — Boqonnaalee Baradhu'
                    : (widget.lang == EagleLang.am
                        ? 'የመጀመሪያ ሴሚስተር ኮርሶች — ምዕራፎችን ይማሩ'
                        : 'Freshman Semester I — Tap any Course to Drill Down'),
                style: TextStyle(
                  color: themeColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.lang == EagleLang.om
                    ? 'Qormaata darbaniin, hubannoo dhugaan fi qabxii olaanaaf kan qophaa\'e.'
                    : (widget.lang == EagleLang.am
                        ? 'የተረጋገጡ ያለፉ ፈተናዎች፣ ጥልቅ ማብራሪያዎች እና ከፍተኛ ውጤት ለማስመዝገብ የተዘጋጀ።'
                        : 'Complete with root-first explanations, verified HU exam banks & interactive tools.'),
                style: TextStyle(color: themeColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),

        // Stream Filter Selector
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildStreamFilterChip(
                label: '🌟 All Courses (11)',
                streamId: 'ALL',
                activeColor: themeColors.accentCyan,
              ),
              _buildStreamFilterChip(
                label: '🔬 Natural Science Stream • Sem 1',
                streamId: 'NATURAL',
                activeColor: themeColors.accentSuccess,
              ),
              _buildStreamFilterChip(
                label: '⚖️ Social Science Stream • Sem 1',
                streamId: 'SOCIAL',
                activeColor: themeColors.accentGold,
              ),
            ],
          ),
        ),

        // 30% HU Placement COC Simulator Banner
        EagleGlassCard(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          borderRadius: 18,
          accentColor: themeColors.accentGold,
          onTap: _openCoc30Simulator,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: themeColors.accentGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.emoji_events_rounded,
                  color: themeColors.accentGoldText,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '30% HU Placement COC Simulator',
                      style: TextStyle(
                        color: themeColors.textPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '30 Questions • 60 Min Timed Mock across your 6 ${ctrl.selectedStream} courses',
                      style: TextStyle(
                        color: themeColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.play_circle_fill_rounded,
                color: themeColors.accentGold,
                size: 28,
              ),
            ],
          ),
        ),

        // Vertical List of Courses
        ...displayedCourses.map((c) {
          final idx = c['index'] as int;
          final colors = c['gradient'] as List<Color>;
          final progress = c['progress'] as double;

          return EagleGlassCard(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(15),
            borderRadius: 18,
            accentColor: colors[0],
            onTap: () => setState(() => _selectedCourseIndex = idx),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 3D-styled Icon Emblem
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: colors[0].withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      c['icon'] as String,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Info Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: colors[0].withValues(alpha: themeColors.isLight ? 0.14 : 0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: colors[0].withValues(alpha: 0.6),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              c['code'] as String,
                              style: TextStyle(
                                color: themeColors.isLight ? colors[0] : colors[1],
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              c['tag'] as String,
                              style: TextStyle(
                                color: themeColors.textMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        c['title'] as String,
                        style: TextStyle(
                          color: themeColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        c['stream'] as String,
                        style: TextStyle(
                          color: themeColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Progress Bar
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 5,
                                backgroundColor: themeColors.divider.withValues(alpha: 0.4),
                                valueColor: AlwaysStoppedAnimation<Color>(colors[0]),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${(progress * 100).toInt()}%',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: themeColors.textSecondary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors[0].withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: themeColors.accentCyan,
                    size: 14,
                  ),
                ),
              ],
            ),
          );
        }),
        const TelegramCommunityCard(),
        const SizedBox(height: 24),
      ],
    );
  }

  PreferredSizeWidget _buildTopBar() {
    final c = EagleColors.of(context);
    return PreferredSize(
      preferredSize: const Size.fromHeight(66),
      child: Container(
        decoration: BoxDecoration(
          color: c.appBarBg,
          border: Border(
            bottom: BorderSide(
              color: c.borderSubtle,
              width: 0.8,
            ),
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 560;
              final isVeryNarrow = constraints.maxWidth < 420;

              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isVeryNarrow ? 8 : 14,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                      onPressed: _showEagleCenterHowToLearnModal,
                      icon: Icon(Icons.menu_rounded, color: c.textPrimary, size: 24),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'EAGLE',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.6,
                                fontSize: isVeryNarrow ? 18 : 20,
                                color: c.textPrimary,
                                height: 1.0,
                              ),
                            ),
                          ),
                          if (!isVeryNarrow) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Learn Smart. Soar Higher.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                color: c.textSecondary,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    _buildLanguageSelector(compact: isMobile),
                    const SizedBox(width: 2),
                    IconButton(
                      tooltip: c.isLight ? 'Switch to Dark Mode' : 'Switch to Light Mode',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 34),
                      onPressed: () =>
                          EagleStateController.instance.setLightMode(!c.isLight),
                      icon: Icon(
                        c.isLight
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: c.isLight ? c.accentPurple : c.accentGoldText,
                        size: 20,
                      ),
                    ),
                    if (!isMobile) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Toggle Concept Frame / Full Width',
                        onPressed: () =>
                            setState(() => _compactConceptView = !_compactConceptView),
                        icon: Icon(
                          _compactConceptView
                              ? Icons.stay_current_portrait_rounded
                              : Icons.desktop_windows_rounded,
                          color: c.accentCyan,
                          size: 20,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Replay Orientation (Onboarding)',
                        onPressed: widget.onReplayOrientation,
                        icon: Icon(
                          Icons.explore_rounded,
                          color: c.accentCyan,
                          size: 22,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Offline Downloads',
                        onPressed: _showOfflineDownloadModal,
                        icon: Icon(
                          Icons.cloud_download_outlined,
                          color: c.textSecondary,
                          size: 22,
                        ),
                      ),
                    ] else ...[
                      SizedBox(
                        width: 32,
                        height: 34,
                        child: PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          icon: Icon(Icons.more_vert_rounded, color: c.textSecondary, size: 21),
                          color: c.isLight ? Colors.white : const Color(0xFF14183E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: c.accentCyan, width: 0.8),
                          ),
                          onSelected: (val) {
                            if (val == 'orientation') widget.onReplayOrientation();
                            if (val == 'offline') _showOfflineDownloadModal();
                            if (val == 'how_to_learn') _showEagleCenterHowToLearnModal();
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'orientation',
                              child: Row(
                                children: [
                                  Icon(Icons.explore_rounded, color: c.accentCyan, size: 18),
                                  const SizedBox(width: 10),
                                  Text('Replay Orientation', style: TextStyle(fontSize: 13, color: c.textPrimary)),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'offline',
                              child: Row(
                                children: [
                                  Icon(Icons.cloud_download_outlined, color: c.textSecondary, size: 18),
                                  const SizedBox(width: 10),
                                  Text('Offline Downloads', style: TextStyle(fontSize: 13, color: c.textPrimary)),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'how_to_learn',
                              child: Row(
                                children: [
                                  Icon(Icons.psychology_rounded, color: c.accentGoldText, size: 18),
                                  const SizedBox(width: 10),
                                  Text('Eagle Center Principles', style: TextStyle(fontSize: 13, color: c.textPrimary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (!isVeryNarrow) ...[
                      const SizedBox(width: 4),
                      Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Icon(
                              Icons.notifications_none_rounded,
                              color: c.textSecondary,
                              size: 22,
                            ),
                          ),
                          Positioned(
                            right: 5,
                            top: 5,
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: c.accentDanger,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [c.accentCyan, c.accentPurple],
                          ),
                          border: Border.all(color: Colors.white, width: 1.4),
                        ),
                        child: const Center(
                          child: Text(
                            '🧑🏾‍🎓',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector({bool compact = false}) {
    final c = EagleColors.of(context);
    if (compact) {
      final code = widget.lang == EagleLang.om
          ? 'AO'
          : widget.lang == EagleLang.am
              ? 'AM'
              : 'EN';
      return PopupMenuButton<EagleLang>(
        initialValue: widget.lang,
        onSelected: widget.onLangChanged,
        color: c.isLight ? Colors.white : const Color(0xFF0B102E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.accentCyan, width: 1.0),
        ),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: EagleLang.en,
            child: Text('🇬🇧 English (EN)', style: TextStyle(color: c.textPrimary)),
          ),
          PopupMenuItem(
            value: EagleLang.om,
            child: Text('🌳 Afaan Oromoo (AO)', style: TextStyle(color: c.textPrimary)),
          ),
          PopupMenuItem(
            value: EagleLang.am,
            child: Text('🇪🇹 Amharic (AM)', style: TextStyle(color: c.textPrimary)),
          ),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: c.chipBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.accentCyan.withValues(alpha: 0.6)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🌐', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 4),
              Text(
                code,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: c.accentCyan,
                ),
              ),
              Icon(Icons.arrow_drop_down, color: c.accentCyan, size: 16),
            ],
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.chipBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _langChip('EN', EagleLang.en),
          _langChip('+AO', EagleLang.om),
          _langChip('+AM', EagleLang.am),
        ],
      ),
    );
  }

  Widget _langChip(String label, EagleLang value) {
    final c = EagleColors.of(context);
    final active = widget.lang == value;
    return GestureDetector(
      onTap: () => widget.onLangChanged(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: active ? Colors.white : c.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildHomeDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        children: [
          _buildSunsetMountainHero(),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 620) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 11, child: _buildLearningStrengthCard()),
                    const SizedBox(width: 14),
                    Expanded(flex: 10, child: _buildCourseProgressCard()),
                  ],
                );
              }
              return Column(
                children: [
                  _buildLearningStrengthCard(),
                  const SizedBox(height: 14),
                  _buildCourseProgressCard(),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          _buildThreeColumnActionRow(),
          const SizedBox(height: 14),
          _buildBottomInsightAndGridRow(),
        ],
      ),
    );
  }

  /// HERO SECTION: Mountain Sunrise + Glowing Crystal Eagle Pedestal + Soaring Eagle + 15 Day Streak Card
  Widget _buildSunsetMountainHero() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        if (isMobile) {
          return _buildMobileHero();
        }
        return _buildDesktopHero(constraints.maxWidth);
      },
    );
  }
Widget _buildMobileHero() {
    return SizedBox(
      height: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const RepaintBoundary(
              child: CustomPaint(painter: SunsetMountainScenePainter()),
            ),

            // 1. Left Cliff Glowing Cyan Crystal Pedestal
            Positioned(
              left: 12,
              bottom: 14,
              child: Column(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00F0FF).withValues(alpha: 0.6),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const RepaintBoundary(
                      child: CustomPaint(painter: CrystalEaglePainter()),
                    ),
                  ),
                  Container(
                    width: 46,
                    height: 11,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0EA5E9), Color(0xFF1E293B), Color(0xFF0EA5E9)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF00F0FF), width: 1.2),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Top-Left Greeting & Quote
            Positioned(
              left: 14,
              top: 14,
              right: 150, // Keeps text strictly away from the streak card
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Good Evening, Yoni! 👋',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.lang == EagleLang.om
                        ? 'Risaa simbirroota biroo waliin hin dorgomu. Ofii isaa fooyyessuu qofa irratti xiyyeeffata.'
                        : widget.lang == EagleLang.am
                            ? 'ንስር ከሌሎች ወፎች ጋር አይፎካከርም፤ የተሻለ የራሱ ማንነት መሆን ላይ ብቻ ያተኩራል።'
                            : 'The eagle does not compete with the birds. It focuses on becoming the best version of itself.',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFFDE68A),
                      fontSize: 11,
                      height: 1.3,
                      fontWeight: FontWeight.w500,
                      shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
                    ),
                  ),
                ],
              ),
            ),

            // 3. Right Compact Streak Card (Wrapped in FittedBox to stop right overflow)
            Positioned(
              right: 10,
              top: 12,
              bottom: 12,
              width: 130,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF282466).withValues(alpha: 0.9),
                      const Color(0xFF171849).withValues(alpha: 0.94),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.65), width: 1.3),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          const Text('🔥', style: TextStyle(fontSize: 22)),
                          const SizedBox(width: 4),
                          Text('${EagleStateController.instance.streakDays} ', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
                          const Text('Day Streak', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const Text(
                      'Keep it up! Consistency\nmakes champions.',
                      style: TextStyle(color: Colors.white70, fontSize: 9.5, height: 1.25),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].asMap().entries.map((e) {
                          final done = e.key < 6;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Column(
                              children: [
                                Text(e.value, style: const TextStyle(color: Colors.white60, fontSize: 9, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 3),
                                Container(
                                  width: 15,
                                  height: 15,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: done ? const Color(0xFF00F0FF) : Colors.transparent,
                                    border: Border.all(color: done ? const Color(0xFF00F0FF) : Colors.white24),
                                  ),
                                  child: done ? const Icon(Icons.check, size: 10, color: Colors.black) : null,
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 4. Soaring Eagle (Moved safely to the bottom-middle so it NEVER overlaps text)
            Positioned(
              left: 75,
              bottom: 15, 
              child: IgnorePointer(
                child: SizedBox(
                  width: 75,
                  height: 65,
                  child: const RepaintBoundary(
                    child: CustomPaint(painter: SoaringEaglePainter()),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  /// DESKTOP HERO SECTION: Mountain Sunrise + Glowing Crystal Eagle Pedestal + Soaring Eagle + 15 Day Streak Card
  Widget _buildDesktopHero(double maxWidth) {
    return SizedBox(
      height: 225,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Custom Painted Sunset Sky, Sun, Mountains & Cliff Ledge
            const RepaintBoundary(
              child: CustomPaint(painter: SunsetMountainScenePainter()),
            ),

            // 2. Left Cliff Glowing Cyan Crystal Eagle Pedestal
            Positioned(
              left: 16,
              bottom: 18,
              child: Column(
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00F0FF).withValues(alpha: 0.65),
                          blurRadius: 28,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const RepaintBoundary(
                      child: CustomPaint(painter: CrystalEaglePainter()),
                    ),
                  ),
                  Container(
                    width: 64,
                    height: 16,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF0EA5E9),
                          Color(0xFF1E293B),
                          Color(0xFF0EA5E9),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF00F0FF),
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00F0FF).withValues(alpha: 0.5),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 3. Greeting & Quote
            Positioned(
              left: 102,
              top: 18,
              right: 360,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Good Evening, Yoni! 👋',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: Colors.black54, blurRadius: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.lang == EagleLang.om
                        ? 'Risaa simbirroota biroo waliin hin dorgomu. Ofii isaa fooyyessuu qofa irratti xiyyeeffata.'
                        : widget.lang == EagleLang.am
                            ? 'ንስር ከሌሎች ወፎች ጋር አይፎካከርም፤ የተሻለ የራሱ ማንነት መሆን ላይ ብቻ ያተኩራል።'
                            : 'The eagle does not compete with the birds. It simply focuses on becoming the best version of itself.',
                    style: const TextStyle(
                      color: Color(0xFFFDE68A),
                      fontSize: 12.5,
                      height: 1.38,
                      fontWeight: FontWeight.w500,
                      shadows: [
                        Shadow(color: Colors.black87, blurRadius: 8),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 4. Center-Right Soaring 3D Eagle Illustration
            Positioned(
              right: 225,
              top: 10,
              child: AnimatedBuilder(
                animation: _eagleFlightController,
                builder: (_, child) {
                  final t = Curves.easeOutBack.transform(
                    _eagleFlightController.value.clamp(0.0, 1.0),
                  );
                  return Transform.translate(
                    offset: Offset((1 - t) * -40, (1 - t) * 15),
                    child: Transform.scale(
                      scale: 0.8 + 0.2 * t,
                      child: child,
                    ),
                  );
                },
                child: SizedBox(
                  width: 130,
                  height: 120,
                  child: const RepaintBoundary(
                    child: CustomPaint(painter: SoaringEaglePainter()),
                  ),
                ),
              ),
            ),

            // 5. Right Glass Card — 15 Day Streak
            Positioned(
              right: 14,
              top: 14,
              bottom: 14,
              width: 205,
              child: _buildStreakCard(isCompact: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard({required bool isCompact}) {
    if (isCompact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF282466).withValues(alpha: 0.88),
              const Color(0xFF171849).withValues(alpha: 0.92),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFA855F7).withValues(alpha: 0.65),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 6),
                  Text(
                    '${EagleStateController.instance.streakDays}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Day Streak',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .asMap()
                    .entries
                    .map((e) {
                  final done = e.key < 6;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          e.value,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 15,
                          height: 15,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: done
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF38BDF8),
                                      Color(0xFF2563EB),
                                    ],
                                  )
                                : null,
                            border: Border.all(
                              color: done ? const Color(0xFF00F0FF) : Colors.white24,
                              width: 1.0,
                            ),
                          ),
                          child: done
                              ? const Icon(
                                  Icons.check,
                                  size: 9,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF282466).withValues(alpha: 0.88),
            const Color(0xFF171849).withValues(alpha: 0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFA855F7).withValues(alpha: 0.65),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 16,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFF59E0B).withValues(alpha: 0.45),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: const Center(
                  child: Text('🔥', style: TextStyle(fontSize: 34)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${EagleStateController.instance.streakDays}',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      const Text(
                        'Day Streak',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Text(
            'Keep it up! Consistency\nmakes champions.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11.5,
              height: 1.3,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .asMap()
                .entries
                .map((e) {
              final done = e.key < 6;
              return Column(
                children: [
                  Text(
                    e.value,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 19,
                    height: 19,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: done
                          ? const LinearGradient(
                              colors: [
                                Color(0xFF38BDF8),
                                Color(0xFF2563EB),
                              ],
                            )
                          : null,
                      border: Border.all(
                        color: done ? const Color(0xFF00F0FF) : Colors.white24,
                        width: 1.2,
                      ),
                    ),
                    child: done
                        ? const Icon(
                            Icons.check,
                            size: 12,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// MIDDLE LEFT: 3D Learning Strength Donut Card
  Widget _buildLearningStrengthCard() {
    final c = EagleColors.of(context);
    final metrics = EagleStateController.instance.learningStrengthMetrics;
    return EagleGlassCard(
      constraints: const BoxConstraints(minHeight: 275),
      padding: const EdgeInsets.all(18),
      borderRadius: 22,
      enableBlur: true,
      accentColor: c.accentCyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  'Learning Strength',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.divider.withValues(alpha: 0.4),
                ),
                child: Center(
                  child: Text(
                    'i',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 145,
                height: 145,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: Beveled3DDonutPainter(
                      understanding: metrics.understanding.toDouble(),
                      retrieving: metrics.retrieving.toDouble(),
                      application: metrics.application.toDouble(),
                      consistency: metrics.consistency.toDouble(),
                      isLight: c.isLight,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Overall',
                            style: TextStyle(color: c.textSecondary, fontSize: 12),
                          ),
                          Text(
                            '${metrics.overall}%',
                            style: TextStyle(
                              color: c.textPrimary,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _strength3DRow(
                      Icons.psychology_rounded,
                      const Color(0xFF38BDF8),
                      'Understanding',
                      '${metrics.understanding}%',
                    ),
                    const SizedBox(height: 8),
                    _strength3DRow(
                      Icons.sync_rounded,
                      const Color(0xFFA855F7),
                      'Retrieving',
                      '${metrics.retrieving}%',
                    ),
                    const SizedBox(height: 8),
                    _strength3DRow(
                      Icons.view_in_ar_rounded,
                      const Color(0xFFF59E0B),
                      'Application',
                      '${metrics.application}%',
                    ),
                    const SizedBox(height: 8),
                    _strength3DRow(
                      Icons.track_changes_rounded,
                      const Color(0xFF4ADE80),
                      'Consistency',
                      '${metrics.consistency}%',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.auto_awesome, color: c.accentGoldText, size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'You are improving every day! Focus today, transform tomorrow.',
                  style: TextStyle(color: c.textSecondary, fontSize: 11.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _strength3DRow(
    IconData icon,
    Color color,
    String title,
    String value,
  ) {
    final c = EagleColors.of(context);
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.6)),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 6),
            ],
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: c.textSecondary, fontSize: 11),
              ),
              Text(
                value,
                style: TextStyle(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// MIDDLE RIGHT: Stream-Filtered Course Progress Card
  Widget _buildCourseProgressCard() {
    final c = EagleColors.of(context);
    final ctrl = EagleStateController.instance;
    final streamCourses = CourseCatalog.coursesForStream(ctrl.selectedStream);

    return EagleGlassCard(
      constraints: const BoxConstraints(minHeight: 275),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      borderRadius: 22,
      enableBlur: true,
      accentColor: c.accentGold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Course Progress',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      '${ctrl.selectedStream} (${streamCourses.length})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedStreamFilter = 'ALL';
                    _selectedCourseIndex = null;
                    _switchTab(1);
                  });
                },
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: c.accentCyan,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(streamCourses.length, (i) {
            final meta = streamCourses[i];
            return Padding(
              padding: EdgeInsets.only(bottom: i == streamCourses.length - 1 ? 0 : 8),
              child: _course3DTile(
                iconText: meta.emoji,
                boxColor: meta.accentColor,
                title: meta.fullTitle,
                progress: ctrl.courseProgress(meta.code, meta.totalChapters),
                onTap: () {
                  setState(() {
                    _selectedCourseIndex = meta.index;
                    _switchTab(1);
                  });
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _course3DTile({
    required String iconText,
    required Color boxColor,
    required String title,
    required double progress,
    VoidCallback? onTap,
  }) {
    final c = EagleColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: c.optionBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    boxColor.withValues(alpha: 0.85),
                    boxColor.withValues(alpha: 0.45),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: boxColor, width: 1.2),
                boxShadow: [
                  BoxShadow(color: boxColor.withValues(alpha: 0.25), blurRadius: 8),
                ],
              ),
              child: Center(
                child: Text(
                  iconText,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: c.divider.withValues(alpha: 0.45),
                      valueColor: AlwaysStoppedAnimation<Color>(boxColor),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${(progress * 100).toInt()}%',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  color: c.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3-COLUMN ACTION ROW: Continue Learning | Daily Challenge (3D Target) | Top Eagles This Week
  Widget _buildThreeColumnActionRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 680) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 11, child: _buildContinueLearningCard()),
              const SizedBox(width: 12),
              Expanded(flex: 9, child: _buildDailyChallengeCard()),
              const SizedBox(width: 12),
              Expanded(flex: 10, child: _buildTopEaglesCard()),
            ],
          );
        }
        return Column(
          children: [
            _buildContinueLearningCard(),
            const SizedBox(height: 12),
            _buildDailyChallengeCard(),
            const SizedBox(height: 12),
            _buildTopEaglesCard(),
          ],
        );
      },
    );
  }

  Widget _buildContinueLearningCard() {
    final c = EagleColors.of(context);
    final ctrl = EagleStateController.instance;
    final last = ctrl.lastOpenedChapter;
    final emoji = last != null
        ? CourseCatalog.findCourse(last.courseCode).emoji
        : '🧠';
    final pillLabel =
        last != null ? 'Chapter ${last.chapterNumber}' : 'Chapter 1';
    final chapterTitle =
        last != null ? last.chapterTitle : 'Introducing Philosophy';
    final courseTitle =
        last != null ? last.courseTitle : 'Logic and Critical Thinking';
    final double progress = last != null
        ? last.chapterProgress.clamp(0.0, 1.0)
        : (ctrl.isChapterCompleted('PHIL 1011', 1) ? 1.0 : 0.0);
    final pct = (progress * 100).round();

    return EagleGlassCard(
      constraints: const BoxConstraints(minHeight: 220),
      padding: const EdgeInsets.all(16),
      borderRadius: 22,
      accentColor: c.accentCyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: c.accentCyan, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Continue Learning',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Glowing 3D Course Card Thumbnail with Chapter Pill
              Container(
                width: 96,
                height: 82,
                decoration: BoxDecoration(
                  gradient: const RadialGradient(
                    colors: [Color(0xFF0284C7), Color(0xFF0F172A)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF00F0FF).withValues(alpha: 0.6),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00F0FF).withValues(alpha: 0.25),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 8,
                      child: Text(emoji, style: const TextStyle(fontSize: 38)),
                    ),
                    Positioned(
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEC4899), Color(0xFFA855F7)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          pillLabel,
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapterTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      courseTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: c.textMuted, fontSize: 11),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$pct% Completed',
                      style: TextStyle(color: c.textSecondary, fontSize: 10.5),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: c.divider.withValues(alpha: 0.45),
                        valueColor: AlwaysStoppedAnimation<Color>(c.accentCyan),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => last != null
                ? _openLastChapter(last)
                : _openChapter1(initialTab: 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF00C6FF)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F0FF).withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Continue',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyChallengeCard() {
    final c = EagleColors.of(context);
    return EagleGlassCard(
      constraints: const BoxConstraints(minHeight: 220),
      padding: const EdgeInsets.all(16),
      borderRadius: 22,
      accentColor: c.accentGold,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎯', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Daily Challenge',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Test your understanding\ntoday and earn 20 XP!',
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 11, height: 1.25),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 74,
            height: 74,
            child: const RepaintBoundary(
              child: CustomPaint(painter: Target3DPainter()),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _openChapter1(initialTab: 4),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFEC4899)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEC4899).withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'Start Challenge',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopEaglesCard() {
    final c = EagleColors.of(context);
    final ranks = [
      {'rank': '1', 'id': 'Eagle-7F3A', 'xp': '${EagleStateController.instance.eisScore} XP', 'medal': const Color(0xFFFBBF24)},
      {'rank': '2', 'id': 'Eagle-2B9D', 'xp': '1280 XP', 'medal': const Color(0xFFCBD5E1)},
      {'rank': '3', 'id': 'Eagle-9C1E', 'xp': '1120 XP', 'medal': const Color(0xFFD97706)},
      {'rank': '4', 'id': 'Eagle-4K7M', 'xp': '980 XP', 'medal': null},
      {'rank': '5', 'id': 'Eagle-8N2P', 'xp': '870 XP', 'medal': null},
    ];

    return EagleGlassCard(
      constraints: const BoxConstraints(minHeight: 220),
      padding: const EdgeInsets.all(14),
      borderRadius: 22,
      accentColor: c.accentGold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.leaderboard_rounded, color: c.accentCyan, size: 17),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Top Eagles This Week',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            children: ranks.map((r) {
              final medal = r['medal'] as Color?;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      child: medal != null
                          ? CircleAvatar(
                              radius: 8,
                              backgroundColor: medal,
                              child: Text(
                                r['rank'] as String,
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                r['rank'] as String,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: c.textMuted,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        r['id'] as String,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: r['rank'] == '1'
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: r['rank'] == '1' ? c.accentGoldText : c.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      r['xp'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        color: c.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                'See Full Leaderboard',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// BOTTOM ROW: Eagle Insight (with 3D Glowing Eagle Book) + 2x2 Quick Action Grid
  Widget _buildBottomInsightAndGridRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 620) {
          return Row(
            children: [
              Expanded(flex: 12, child: _buildEagleInsightBookCard()),
              const SizedBox(width: 14),
              Expanded(flex: 9, child: _buildQuickAction2x2Grid()),
            ],
          );
        }
        return Column(
          children: [
            _buildEagleInsightBookCard(),
            const SizedBox(height: 14),
            _buildQuickAction2x2Grid(),
          ],
        );
      },
    );
  }

  Widget _buildEagleInsightBookCard() {
    final c = EagleColors.of(context);
    return EagleGlassCard(
      constraints: const BoxConstraints(minHeight: 148),
      padding: const EdgeInsets.all(18),
      borderRadius: 22,
      accentColor: c.accentGold,
      topColor: c.isLight ? null : const Color(0xFF23195A).withValues(alpha: 0.74),
      bottomColor: c.isLight ? null : EagleGlassColors.surfaceBottom.withValues(alpha: 0.84),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Eagle Insight',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.lang == EagleLang.om
                      ? 'Irra deddeebi\'anii dubbisuun miira barachuu sobaa uuma.\nDhugumaan hubachuuf of-gaafadhu (Retrieve)!'
                      : widget.lang == EagleLang.am
                          ? 'ደጋግሞ ማንበብ የማወቅ የውሸት ስሜትን ይፈጥራል።\nበትክክል ለመረዳት ራስን መጠየቅ (Retrieve) ተለማመድ!'
                          : 'Re-reading gives you a feeling of familiarity, not real understanding.\nRetrieve to truly learn.',
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 12,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // 3D Tilted Glowing Neon Eagle Book
          Transform.rotate(
            angle: -0.18,
            child: Container(
              width: 86,
              height: 102,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF00F0FF),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F0FF).withValues(alpha: 0.45),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const RepaintBoundary(
                child: CustomPaint(painter: CrystalEaglePainter()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction2x2Grid() {
    return SizedBox(
      height: 196,
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _quickActionTile(
                    icon: Icons.cloud_download_rounded,
                    color: const Color(0xFF38BDF8),
                    label: 'Download\nContent',
                    onTap: _showOfflineDownloadModal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickActionTile(
                    icon: Icons.school_rounded,
                    color: const Color(0xFFA855F7),
                    label: 'How to Learn\n(Principles)',
                    onTap: _showEagleCenterHowToLearnModal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _quickActionTile(
                    icon: Icons.shield_rounded,
                    color: const Color(0xFF00F0FF),
                    label: 'Exam Intelligence\n/ Mock Arena',
                    onTap: _openCoc30Simulator,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickActionTile(
                    icon: Icons.menu_book_rounded,
                    color: const Color(0xFFF59E0B),
                    label: 'Chapter 1\nModules',
                    onTap: () => _openChapter1(initialTab: 1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActionTile({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    final c = EagleColors.of(context);
    return EagleGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      borderRadius: 16,
      accentColor: color,
      onTap: onTap,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: c.textPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// CONCEPT BOTTOM NAVIGATION BAR: Frosted Glass + Glowing Active Neon Pill + Raised 3D Center Eagle Emblem
  Widget _buildConceptBottomNav() {
    return EagleGlassBottomNavBar(
      height: 78,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 450;
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isNarrow ? 4 : 14,
              vertical: isNarrow ? 4 : 8,
            ),
            child: Row(
              children: [
                Expanded(child: _navItem(0, Icons.home_rounded, 'Home', isNarrow: isNarrow)),
                Expanded(child: _navItem(1, Icons.menu_book_rounded, 'Courses', isNarrow: isNarrow)),
                // Center Raised 3D Eagle Emblem
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      onTap: () => _switchTab(2),
                      child: Container(
                        width: isNarrow ? 48 : 58,
                        height: isNarrow ? 48 : 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF0F172A)],
                          ),
                          border: Border.all(color: const Color(0xFF00F0FF), width: 2.2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00F0FF).withValues(alpha: 0.55),
                              blurRadius: 16,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '🦅',
                            style: TextStyle(fontSize: isNarrow ? 22 : 28),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(child: _navItem(3, Icons.bar_chart_rounded, 'Progress', isNarrow: isNarrow)),
                Expanded(child: _navItem(4, Icons.person_rounded, 'Profile', isNarrow: isNarrow)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _navItem(int idx, IconData icon, String label, {bool isNarrow = false}) {
    final c = EagleColors.of(context);
    final active = _currentIndex == idx;
    return GestureDetector(
      onTap: () => _switchTab(idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(
          horizontal: active ? (isNarrow ? 6 : 22) : (isNarrow ? 2 : 12),
          vertical: isNarrow ? 3 : 6,
        ),
        decoration: BoxDecoration(
          gradient: active
              ? LinearGradient(
                  colors: [
                    c.accentCyan.withValues(alpha: c.isLight ? 0.16 : 0.35),
                    c.accentPurple.withValues(alpha: c.isLight ? 0.12 : 0.45),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(24),
          border: active
              ? Border.all(color: c.accentCyan, width: 1.4)
              : null,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: c.accentCyan.withValues(alpha: c.isLight ? 0.16 : 0.35),
                    blurRadius: 14,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? c.accentCyan : c.textSecondary,
              size: isNarrow ? 20 : 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: isNarrow ? 9.5 : 11,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                color: active ? c.textPrimary : c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressScreen() {
    final c = EagleColors.of(context);
    final ctrl = EagleStateController.instance;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: EagleGlassCard(
            padding: const EdgeInsets.all(24),
            borderRadius: 24,
            enableBlur: true,
            accentColor: c.accentGold,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🦅', style: TextStyle(fontSize: 56)),
                const SizedBox(height: 12),
                Text(
                  'Eagle Intelligence Score (EIS): ${ctrl.eisScore} XP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Stage: Explorer → Navigator • Haramaya ${widget.dreamDept} Readiness: ${ctrl.cocReadinessPercent}%',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textSecondary),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        decoration: BoxDecoration(
                          color: c.accentCyan.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: c.accentCyan.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'STREAK',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: c.accentCyan,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${ctrl.streakDays} Days',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: c.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        decoration: BoxDecoration(
                          color: c.accentGold.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: c.accentGold.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'COC READINESS',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: c.accentGoldText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${ctrl.cocReadinessPercent}%',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: c.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileScreen() {
    final c = EagleColors.of(context);
    final isLight = c.isLight;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        EagleGlassCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 20,
          enableBlur: true,
          accentColor: c.accentCyan,
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: c.accentCyan.withValues(alpha: 0.25),
                  child: const Text('🧑🏾‍🎓', style: TextStyle(fontSize: 24)),
                ),
                title: Text(
                  'Yonas Debelo (Eagle-7F3A)',
                  style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary),
                ),
                subtitle: Text(
                  'Haramaya University • ${widget.stream} Stream • Target: ${widget.dreamDept}',
                  style: TextStyle(color: c.textSecondary),
                ),
              ),
              Divider(color: c.divider),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                leading: Icon(Icons.verified_user, color: c.accentSuccess),
                title: Text('Semester Pass Status', style: TextStyle(color: c.textPrimary)),
                subtitle: Text(
                  widget.isPremium
                      ? '✅ PREMIUM UNLOCKED (All Chapters & HU COC Vault Active)'
                      : '🔓 Free Midterm Mode (All Midterm Chapters 100% Free)',
                  style: TextStyle(color: c.textSecondary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        EagleGlassCard(
          padding: EdgeInsets.zero,
          borderRadius: 16,
          accentColor: isLight ? c.accentGold : c.accentCyan,
          child: SwitchListTile(
            value: isLight,
            onChanged: (val) => EagleStateController.instance.setLightMode(val),
            activeThumbColor: c.accentGold,
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isLight ? c.accentGold : c.accentCyan).withValues(alpha: 0.16),
              ),
              child: Icon(
                isLight ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: isLight ? c.accentGoldText : c.accentCyan,
              ),
            ),
            title: Text(
              'Appearance (Light / Dark Mode)',
              style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary),
            ),
            subtitle: Text(
              isLight
                  ? 'Daylight Glass / W3Schools Comfort active'
                  : 'Dorm Night Glass active',
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
          ),
        ),
        const SizedBox(height: 10),
        EagleGlassCard(
          margin: const EdgeInsets.only(top: 2),
          padding: EdgeInsets.zero,
          borderRadius: 16,
          accentColor: c.accentPurple,
          onTap: _showAcademicGpsSheet,
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.accentPurple.withValues(alpha: 0.15),
              ),
              child: Icon(Icons.explore_rounded, color: c.accentPurple),
            ),
            title: Text(
              'Academic GPS (Stream & Dream Department)',
              style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary),
            ),
            subtitle: Text(
              '${widget.stream} • Target: ${widget.dreamDept}',
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
            trailing: Icon(
              Icons.tune_rounded,
              size: 18,
              color: c.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 10),
        EagleGlassCard(
          margin: const EdgeInsets.only(top: 2),
          padding: EdgeInsets.zero,
          borderRadius: 16,
          accentColor: c.accentCyan,
          onTap: widget.onReplayOrientation,
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.accentCyan.withValues(alpha: 0.15),
              ),
              child: Icon(Icons.replay_rounded, color: c.accentCyan),
            ),
            title: Text(
              'Replay Welcome Orientation',
              style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary),
            ),
            subtitle: Text(
              'Test the 3-step onboarding flow anytime',
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
            trailing: Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: c.textMuted,
            ),
          ),
        ),
        EagleGlassCard(
          margin: const EdgeInsets.only(top: 10),
          padding: EdgeInsets.zero,
          borderRadius: 16,
          accentColor: c.accentDanger,
          onTap: () => BetaBugReporter.openReportSheet(
            context,
            screenName: 'ProfileScreen',
          ),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.accentDanger.withValues(alpha: 0.15),
              ),
              child: Icon(
                Icons.bug_report_rounded,
                color: c.accentDanger,
              ),
            ),
            title: Text(
              'Report a Bug (Beta QA)',
              style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary),
            ),
            subtitle: Text(
              'Send 1-tap diagnostic snapshot to Telegram QA',
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
            trailing: Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: c.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 12),
        const TelegramCommunityCard(),
      ],
    );
  }

  void _showAcademicGpsSheet() {
    String selectedStream = widget.stream;
    String selectedDept = widget.dreamDept;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final c = EagleColors.of(sheetCtx);
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final depts =
                EagleStateController.departmentsForStream(selectedStream);
            if (!depts.contains(selectedDept)) {
              selectedDept = depts.first;
            }
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: EagleGlassCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 22,
                  accentColor: c.accentPurple,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.explore_rounded, color: c.accentPurple),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Academic GPS Target',
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(sheetCtx).pop(),
                              icon: Icon(Icons.close, color: c.textMuted),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Freshman Stream',
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ['Natural Science', 'Social Science'].map((s) {
                            final active = selectedStream == s;
                            return ChoiceChip(
                              label: Text(
                                s,
                                style: TextStyle(
                                  color: active ? Colors.black : c.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              selected: active,
                              selectedColor: c.accentCyan,
                              backgroundColor: c.chipBg,
                              onSelected: (_) {
                                setSheetState(() {
                                  selectedStream = s;
                                  final list = EagleStateController
                                      .departmentsForStream(s);
                                  if (!list.contains(selectedDept)) {
                                    selectedDept = list.first;
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Dream Department Target ($selectedStream)',
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: depts.map((dept) {
                            final active = selectedDept == dept;
                            return ChoiceChip(
                              label: Text(
                                dept,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: active ? Colors.black : c.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              selected: active,
                              selectedColor: c.accentGold,
                              backgroundColor: c.chipBg,
                              onSelected: (_) {
                                setSheetState(() => selectedDept = dept);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              EagleStateController.instance.updateAcademicGps(
                                stream: selectedStream,
                                dreamDept: selectedDept,
                              );
                              Navigator.of(sheetCtx).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: c.accentCyan,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Save Academic GPS',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
