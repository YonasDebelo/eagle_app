import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum EagleLang { en, om, am }

class LearningStrengthMetrics {
  final int overall;
  final int understanding;
  final int retrieving;
  final int application;
  final int consistency;

  const LearningStrengthMetrics({
    required this.overall,
    required this.understanding,
    required this.retrieving,
    required this.application,
    required this.consistency,
  });
}

class LastOpenedChapter {
  final String courseCode;
  final String courseTitle;
  final int chapterNumber;
  final String chapterTitle;
  final String assetPath;
  final double chapterProgress;

  const LastOpenedChapter({
    required this.courseCode,
    required this.courseTitle,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.assetPath,
    this.chapterProgress = 0.0,
  });

  Map<String, dynamic> toJson() => {
        'courseCode': courseCode,
        'courseTitle': courseTitle,
        'chapterNumber': chapterNumber,
        'chapterTitle': chapterTitle,
        'assetPath': assetPath,
        'chapterProgress': chapterProgress,
      };

  factory LastOpenedChapter.fromJson(Map<String, dynamic> map) {
    return LastOpenedChapter(
      courseCode: (map['courseCode'] as String?) ?? 'PHIL 1011',
      courseTitle: (map['courseTitle'] as String?) ?? 'Logic and Critical Thinking',
      chapterNumber: (map['chapterNumber'] as num?)?.toInt() ?? 1,
      chapterTitle: (map['chapterTitle'] as String?) ?? 'Introducing Philosophy',
      assetPath: (map['assetPath'] as String?) ?? 'assets/data/logic_chapter_1_trilingual.json',
      chapterProgress: ((map['chapterProgress'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0),
    );
  }
}

/// Global State Controller & Offline Persistence Manager for EAGLE.
/// Decouples frequent state updates (EIS points, language, streak, chapter completions)
/// from the root MaterialApp widget tree.
class EagleStateController extends ChangeNotifier {
  static final EagleStateController instance = EagleStateController._internal();
  factory EagleStateController() => instance;
  EagleStateController._internal();

  static const List<String> naturalScienceDepartments = [
    'Medicine',
    'Pharmacy',
    'Public Health',
    'Nursing',
    'Other Health',
    'Software Engineering',
    'Computer Science (CS)',
    'Information Technology (IT)',
    'Information Systems (IS)',
    'Civil Engineering',
    'Other',
  ];

  static const List<String> socialScienceDepartments = [
    'Law',
    'Economics',
    'Accounting & Finance',
    'Management',
    'Information Systems (IS)',
    'Other',
  ];

  static List<String> departmentsForStream(String stream) {
    if (stream.toLowerCase().contains('social')) {
      return socialScienceDepartments;
    }
    return naturalScienceDepartments;
  }

  static String defaultDepartmentForStream(String stream) {
    if (stream.toLowerCase().contains('social')) {
      return 'Law';
    }
    return 'Software Engineering';
  }

  // Granular Notifiers for zero-rebuild leaf widget reactivity
  final ValueNotifier<int> eisScoreNotifier = ValueNotifier<int>(0);
  final ValueNotifier<EagleLang> langNotifier = ValueNotifier<EagleLang>(EagleLang.om);
  final ValueNotifier<int> streakDaysNotifier = ValueNotifier<int>(0);
  final ValueNotifier<bool> isPremiumNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isLightModeNotifier = ValueNotifier<bool>(false);

  // Persisted fields — strictly fresh-install defaults
  bool completedOnboarding = false;
  String userName = 'Yonas Debelo';
  String selectedStream = 'Natural Science';
  String targetDepartment = 'Software Engineering';
  String? lastStudyDateIso;
  Set<String> completedChapters = {};
  Map<String, bool> answeredExamIds = {};
  Set<String> completedRetrievalIds = {};
  Set<String> completedMisconceptionIds = {};
  LastOpenedChapter? lastOpenedChapter;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  // Convenient property getters
  int get eisScore => eisScoreNotifier.value;
  EagleLang get lang => langNotifier.value;
  int get streakDays => streakDaysNotifier.value;
  bool get isPremiumUnlocked => isPremiumNotifier.value;
  bool get isLightMode => isLightModeNotifier.value;
  String get selectedLang => langNotifier.value == EagleLang.en
      ? 'en'
      : (langNotifier.value == EagleLang.am ? 'am' : 'om');
  String get langDisplayCode => langNotifier.value == EagleLang.en
      ? 'EN'
      : (langNotifier.value == EagleLang.am ? 'AM' : 'AO');

  /// Initialize controller and hydrate from SharedPreferences
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      completedOnboarding = prefs.getBool('completedOnboarding') ?? false;
      userName = prefs.getString('userName') ?? 'Yonas Debelo';
      selectedStream = prefs.getString('selectedStream') ?? 'Natural Science';
      targetDepartment = prefs.getString('targetDepartment') ??
          defaultDepartmentForStream(selectedStream);

      final savedLang = prefs.getString('selectedLang');
      if (savedLang == 'en') {
        langNotifier.value = EagleLang.en;
      } else if (savedLang == 'am') {
        langNotifier.value = EagleLang.am;
      } else {
        langNotifier.value = EagleLang.om;
      }

      eisScoreNotifier.value = prefs.getInt('eisScore') ?? 0;
      isPremiumNotifier.value = prefs.getBool('isPremiumUnlocked') ?? false;
      isLightModeNotifier.value = prefs.getBool('isLightMode') ?? false;

      final savedStreak = prefs.getInt('streakDays') ?? 0;
      lastStudyDateIso = prefs.getString('lastStudyDateIso');
      _updateDailyStreak(savedStreak, prefs);

      final chaptersList = prefs.getStringList('completedChapters');
      completedChapters = chaptersList != null ? chaptersList.toSet() : {};

      answeredExamIds = {};
      final examsJson = prefs.getString('answeredExamIds');
      if (examsJson != null && examsJson.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(examsJson);
          answeredExamIds = decoded.map((k, v) => MapEntry(k, v as bool));
        } catch (_) {}
      }

      final retrievalList = prefs.getStringList('completedRetrievalIds');
      completedRetrievalIds = retrievalList != null ? retrievalList.toSet() : {};

      final miscList = prefs.getStringList('completedMisconceptionIds');
      completedMisconceptionIds = miscList != null ? miscList.toSet() : {};

      lastOpenedChapter = null;
      final lastOpenedJson = prefs.getString('lastOpenedChapter');
      if (lastOpenedJson != null && lastOpenedJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(lastOpenedJson) as Map<String, dynamic>;
          lastOpenedChapter = LastOpenedChapter.fromJson(decoded);
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('EagleStateController init error: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  String _todayIso() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  void _updateDailyStreak(int currentStreak, SharedPreferences prefs) {
    if (lastStudyDateIso == null || currentStreak <= 0) {
      streakDaysNotifier.value = currentStreak.clamp(0, 3650);
      return;
    }

    final now = DateTime.now();
    final todayStr = _todayIso();
    final lastDate = DateTime.tryParse(lastStudyDateIso!);
    if (lastDate == null) {
      streakDaysNotifier.value = currentStreak;
      return;
    }

    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(lastDate.year, lastDate.month, lastDate.day))
        .inDays;

    if (diff == 1) {
      final newStreak = currentStreak + 1;
      streakDaysNotifier.value = newStreak;
      lastStudyDateIso = todayStr;
      prefs.setString('lastStudyDateIso', todayStr);
      prefs.setInt('streakDays', newStreak);
    } else if (diff > 1) {
      streakDaysNotifier.value = 1;
      lastStudyDateIso = todayStr;
      prefs.setString('lastStudyDateIso', todayStr);
      prefs.setInt('streakDays', 1);
    } else {
      streakDaysNotifier.value = currentStreak;
    }
  }

  void _recordStudyActivityToday() {
    final todayStr = _todayIso();
    if (lastStudyDateIso == null || streakDaysNotifier.value <= 0) {
      streakDaysNotifier.value = 1;
      lastStudyDateIso = todayStr;
      _saveInt('streakDays', 1);
      _saveString('lastStudyDateIso', todayStr);
      return;
    }

    if (lastStudyDateIso != todayStr) {
      final lastDate = DateTime.tryParse(lastStudyDateIso!);
      final now = DateTime.now();
      if (lastDate != null) {
        final diff = DateTime(now.year, now.month, now.day)
            .difference(DateTime(lastDate.year, lastDate.month, lastDate.day))
            .inDays;
        if (diff == 1) {
          streakDaysNotifier.value += 1;
        } else if (diff > 1) {
          streakDaysNotifier.value = 1;
        }
      } else {
        streakDaysNotifier.value = 1;
      }
      lastStudyDateIso = todayStr;
      _saveInt('streakDays', streakDaysNotifier.value);
      _saveString('lastStudyDateIso', todayStr);
    }
  }

  /// Adds EIS points without rebuilding MaterialApp
  void addEisPoints(int pts) {
    eisScoreNotifier.value += pts;
    _saveInt('eisScore', eisScoreNotifier.value);
    notifyListeners();
  }

  /// Toggles language without rebuilding MaterialApp
  void setLanguage(EagleLang newLang) {
    if (langNotifier.value == newLang) return;
    langNotifier.value = newLang;
    _saveString('selectedLang', selectedLang);
    notifyListeners();
  }

  /// Sets Light/Dark theme mode and persists via SharedPreferences
  void setLightMode(bool value) {
    if (isLightModeNotifier.value == value) return;
    isLightModeNotifier.value = value;
    _saveBool('isLightMode', value);
    notifyListeners();
  }

  /// Toggles between Light Mode and Dark Mode
  void toggleTheme() => setLightMode(!isLightModeNotifier.value);

  /// Unlocks premium offline & persists
  void unlockPremium() {
    isPremiumNotifier.value = true;
    _saveBool('isPremiumUnlocked', true);
    notifyListeners();
  }

  /// Sets onboarding completion & preferences
  void completeOnboarding({
    required EagleLang lang,
    required String stream,
    required String dreamDept,
  }) {
    langNotifier.value = lang;
    selectedStream = stream;
    targetDepartment = dreamDept;
    completedOnboarding = true;
    eisScoreNotifier.value += 50;
    _recordStudyActivityToday();

    _saveBool('completedOnboarding', true);
    _saveString('selectedStream', stream);
    _saveString('targetDepartment', dreamDept);
    _saveString('selectedLang', selectedLang);
    _saveInt('eisScore', eisScoreNotifier.value);
    notifyListeners();
  }

  /// Updates Stream & Dream Department from Profile Settings
  void updateAcademicGps({
    required String stream,
    required String dreamDept,
  }) {
    selectedStream = stream;
    targetDepartment = dreamDept;
    _saveString('selectedStream', stream);
    _saveString('targetDepartment', dreamDept);
    notifyListeners();
  }

  /// Reset onboarding for replay
  void resetOnboarding() {
    completedOnboarding = false;
    _saveBool('completedOnboarding', false);
    notifyListeners();
  }

  String _normalizeKeyPrefix(String courseCode) {
    return courseCode.toUpperCase().replaceAll(' ', '_').replaceAll('-', '_').trim();
  }

  bool isChapterCompleted(String courseCode, int chapterNum) {
    final norm = _normalizeKeyPrefix(courseCode);
    return completedChapters.contains('${norm}_ch$chapterNum');
  }

  /// Records last opened chapter for dynamic Home Continue Learning card
  void recordChapterOpened({
    required String courseCode,
    required String courseTitle,
    required int chapterNumber,
    required String chapterTitle,
    required String assetPath,
    double? chapterProgress,
  }) {
    final completed = isChapterCompleted(courseCode, chapterNumber);
    final existingSame = lastOpenedChapter != null &&
        lastOpenedChapter!.courseCode == courseCode &&
        lastOpenedChapter!.chapterNumber == chapterNumber;
    final computedProgress = completed
        ? 1.0
        : (chapterProgress ?? (existingSame ? lastOpenedChapter!.chapterProgress : 0.2));

    lastOpenedChapter = LastOpenedChapter(
      courseCode: courseCode,
      courseTitle: courseTitle,
      chapterNumber: chapterNumber,
      chapterTitle: chapterTitle,
      assetPath: assetPath,
      chapterProgress: computedProgress.clamp(0.0, 1.0),
    );
    _saveString('lastOpenedChapter', jsonEncode(lastOpenedChapter!.toJson()));
    notifyListeners();
  }

  /// Marks a course chapter completed
  void markChapterCompleted(String courseCode, int chapterNum) {
    final norm = _normalizeKeyPrefix(courseCode);
    final key = '${norm}_ch$chapterNum';
    var changed = false;
    if (!completedChapters.contains(key)) {
      completedChapters.add(key);
      _saveStringList('completedChapters', completedChapters.toList());
      _recordStudyActivityToday();
      changed = true;
    }
    if (lastOpenedChapter != null &&
        _normalizeKeyPrefix(lastOpenedChapter!.courseCode) == norm &&
        lastOpenedChapter!.chapterNumber == chapterNum &&
        lastOpenedChapter!.chapterProgress < 1.0) {
      lastOpenedChapter = LastOpenedChapter(
        courseCode: lastOpenedChapter!.courseCode,
        courseTitle: lastOpenedChapter!.courseTitle,
        chapterNumber: lastOpenedChapter!.chapterNumber,
        chapterTitle: lastOpenedChapter!.chapterTitle,
        assetPath: lastOpenedChapter!.assetPath,
        chapterProgress: 1.0,
      );
      _saveString('lastOpenedChapter', jsonEncode(lastOpenedChapter!.toJson()));
      changed = true;
    }
    if (changed) notifyListeners();
  }

  /// Records an answered exam question (correct or incorrect)
  void recordExamAnswer(String questionId, bool isCorrect) {
    answeredExamIds[questionId] = isCorrect;
    _recordStudyActivityToday();
    _saveString('answeredExamIds', jsonEncode(answeredExamIds));
    notifyListeners();
  }

  /// Records a completed retrieval prompt and persists
  void recordRetrievalCompleted(String promptId) {
    if (!completedRetrievalIds.contains(promptId)) {
      completedRetrievalIds.add(promptId);
      _recordStudyActivityToday();
      _saveStringList('completedRetrievalIds', completedRetrievalIds.toList());
      notifyListeners();
    }
  }

  /// Records a completed misconception destroyer check and persists
  void recordMisconceptionCompleted(String misconceptionId) {
    if (!completedMisconceptionIds.contains(misconceptionId)) {
      completedMisconceptionIds.add(misconceptionId);
      _recordStudyActivityToday();
      _saveStringList('completedMisconceptionIds', completedMisconceptionIds.toList());
      notifyListeners();
    }
  }

  // --- Computed Getters for Dashboard Metrics ---

  /// Computes dynamic course progress based on completed chapters (0% when untouched)
  double courseProgress(String courseCode, int totalChapters) {
    if (totalChapters <= 0) return 0.0;
    final norm = _normalizeKeyPrefix(courseCode);
    final completed = completedChapters.where((c) => c.startsWith('${norm}_ch')).length;
    if (completed == 0) return 0.0;
    return (completed / totalChapters).clamp(0.0, 1.0);
  }

  /// Computes honest 0%–100% understanding, retrieving, application, and consistency metrics
  LearningStrengthMetrics get learningStrengthMetrics {
    final chCount = completedChapters.length;
    final miscCount = completedMisconceptionIds.length;
    final understanding = (chCount * 10 + miscCount * 5).clamp(0, 100);

    final retrievalCount = completedRetrievalIds.length;
    final retrieving = (retrievalCount * 8).clamp(0, 100);

    final totalAnswered = answeredExamIds.length;
    final correctCount = answeredExamIds.values.where((v) => v).length;
    final int application;
    if (totalAnswered == 0) {
      application = 0;
    } else {
      final accuracy = correctCount / totalAnswered;
      final volumeWeight = (totalAnswered / 10.0).clamp(0.0, 1.0);
      application = (accuracy * volumeWeight * 100).round().clamp(0, 100);
    }

    final consistency = ((streakDaysNotifier.value / 7.0) * 100).round().clamp(0, 100);
    final overall = ((understanding + retrieving + application + consistency) / 4).round();

    return LearningStrengthMetrics(
      overall: overall,
      understanding: understanding,
      retrieving: retrieving,
      application: application,
      consistency: consistency,
    );
  }

  /// Computes COC Exam readiness percentage dynamically (0% when untouched)
  int get cocReadinessPercent {
    final total = answeredExamIds.length;
    if (completedChapters.isEmpty && total == 0) return 0;
    final chCoverage = (completedChapters.length / 12.0).clamp(0.0, 1.0);
    final correctCount = answeredExamIds.values.where((v) => v).length;
    final accuracy = total > 0
        ? (correctCount / total) * (total / 10.0).clamp(0.0, 1.0)
        : 0.0;
    return ((chCoverage * 0.45 + accuracy * 0.55) * 100).round().clamp(0, 100);
  }

  // Helper SharedPreferences async writers
  void _saveString(String key, String value) {
    SharedPreferences.getInstance().then((p) => p.setString(key, value)).catchError((_) => false);
  }

  void _saveInt(String key, int value) {
    SharedPreferences.getInstance().then((p) => p.setInt(key, value)).catchError((_) => false);
  }

  void _saveBool(String key, bool value) {
    SharedPreferences.getInstance().then((p) => p.setBool(key, value)).catchError((_) => false);
  }

  void _saveStringList(String key, List<String> value) {
    SharedPreferences.getInstance().then((p) => p.setStringList(key, value)).catchError((_) => false);
  }
}
