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

/// Global State Controller & Offline Persistence Manager for EAGLE.
/// Decouples frequent state updates (EIS points, language, streak, chapter completions)
/// from the root MaterialApp widget tree.
class EagleStateController extends ChangeNotifier {
  static final EagleStateController instance = EagleStateController._internal();
  factory EagleStateController() => instance;
  EagleStateController._internal();

  // Granular Notifiers for zero-rebuild leaf widget reactivity
  final ValueNotifier<int> eisScoreNotifier = ValueNotifier<int>(1450);
  final ValueNotifier<EagleLang> langNotifier = ValueNotifier<EagleLang>(EagleLang.om);
  final ValueNotifier<int> streakDaysNotifier = ValueNotifier<int>(1);
  final ValueNotifier<bool> isPremiumNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> isLightModeNotifier = ValueNotifier<bool>(false);

  // Persisted fields
  bool completedOnboarding = true;
  String userName = 'Yonas Debelo';
  String selectedStream = 'Natural Science';
  String targetDepartment = 'Software Engineering';
  String? lastStudyDateIso;
  Set<String> completedChapters = {'PHIL_1011_ch1'};
  Map<String, bool> answeredExamIds = {};
  Set<String> completedRetrievalIds = {};
  Set<String> completedMisconceptionIds = {};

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

      if (prefs.containsKey('completedOnboarding')) {
        completedOnboarding = prefs.getBool('completedOnboarding') ?? true;
      }
      userName = prefs.getString('userName') ?? 'Yonas Debelo';
      selectedStream = prefs.getString('selectedStream') ?? 'Natural Science';
      targetDepartment = prefs.getString('targetDepartment') ?? 'Software Engineering';

      final savedLang = prefs.getString('selectedLang');
      if (savedLang == 'en') {
        langNotifier.value = EagleLang.en;
      } else if (savedLang == 'am') {
        langNotifier.value = EagleLang.am;
      } else {
        langNotifier.value = EagleLang.om;
      }

      eisScoreNotifier.value = prefs.getInt('eisScore') ?? 1450;
      isPremiumNotifier.value = prefs.getBool('isPremiumUnlocked') ?? false;
      isLightModeNotifier.value = prefs.getBool('isLightMode') ?? false;

      final savedStreak = prefs.getInt('streakDays') ?? 1;
      lastStudyDateIso = prefs.getString('lastStudyDateIso');

      _updateDailyStreak(savedStreak, prefs);

      final chaptersList = prefs.getStringList('completedChapters');
      if (chaptersList != null && chaptersList.isNotEmpty) {
        completedChapters = chaptersList.toSet();
      }

      final examsJson = prefs.getString('answeredExamIds');
      if (examsJson != null && examsJson.isNotEmpty) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(examsJson);
          answeredExamIds = decoded.map((k, v) => MapEntry(k, v as bool));
        } catch (_) {}
      }

      final retrievalList = prefs.getStringList('completedRetrievalIds');
      if (retrievalList != null && retrievalList.isNotEmpty) {
        completedRetrievalIds = retrievalList.toSet();
      }

      final miscList = prefs.getStringList('completedMisconceptionIds');
      if (miscList != null && miscList.isNotEmpty) {
        completedMisconceptionIds = miscList.toSet();
      }
    } catch (e) {
      debugPrint('EagleStateController init error: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  void _updateDailyStreak(int currentStreak, SharedPreferences prefs) {
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    if (lastStudyDateIso == null) {
      streakDaysNotifier.value = currentStreak;
      lastStudyDateIso = todayStr;
      prefs.setString('lastStudyDateIso', todayStr);
      prefs.setInt('streakDays', currentStreak);
      return;
    }

    final lastDate = DateTime.tryParse(lastStudyDateIso!);
    if (lastDate == null) {
      streakDaysNotifier.value = currentStreak;
      lastStudyDateIso = todayStr;
      prefs.setString('lastStudyDateIso', todayStr);
      prefs.setInt('streakDays', currentStreak);
      return;
    }

    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(lastDate.year, lastDate.month, lastDate.day))
        .inDays;

    if (diff == 1) {
      // Studied yesterday: increment streak!
      final newStreak = currentStreak + 1;
      streakDaysNotifier.value = newStreak;
      lastStudyDateIso = todayStr;
      prefs.setString('lastStudyDateIso', todayStr);
      prefs.setInt('streakDays', newStreak);
    } else if (diff > 1) {
      // Missed at least one calendar day: reset streak to 1
      streakDaysNotifier.value = 1;
      lastStudyDateIso = todayStr;
      prefs.setString('lastStudyDateIso', todayStr);
      prefs.setInt('streakDays', 1);
    } else {
      // Studied earlier today: keep existing streak
      streakDaysNotifier.value = currentStreak;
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

    _saveBool('completedOnboarding', true);
    _saveString('selectedStream', stream);
    _saveString('targetDepartment', dreamDept);
    _saveString('selectedLang', selectedLang);
    _saveInt('eisScore', eisScoreNotifier.value);
    notifyListeners();
  }

  /// Reset onboarding for replay
  void resetOnboarding() {
    completedOnboarding = false;
    _saveBool('completedOnboarding', false);
    notifyListeners();
  }

  /// Marks a course chapter completed
  void markChapterCompleted(String courseCode, int chapterNum) {
    final norm = courseCode.replaceAll(' ', '_').replaceAll('-', '_');
    final key = '${norm}_ch$chapterNum';
    if (!completedChapters.contains(key)) {
      completedChapters.add(key);
      _saveStringList('completedChapters', completedChapters.toList());
      notifyListeners();
    }
  }

  /// Records an answered exam question (correct or incorrect)
  void recordExamAnswer(String questionId, bool isCorrect) {
    answeredExamIds[questionId] = isCorrect;
    _saveString('answeredExamIds', jsonEncode(answeredExamIds));
    notifyListeners();
  }

  /// Records a completed retrieval prompt and persists
  void recordRetrievalCompleted(String promptId) {
    if (!completedRetrievalIds.contains(promptId)) {
      completedRetrievalIds.add(promptId);
      _saveStringList('completedRetrievalIds', completedRetrievalIds.toList());
      notifyListeners();
    }
  }

  /// Records a completed misconception destroyer check and persists
  void recordMisconceptionCompleted(String misconceptionId) {
    if (!completedMisconceptionIds.contains(misconceptionId)) {
      completedMisconceptionIds.add(misconceptionId);
      _saveStringList('completedMisconceptionIds', completedMisconceptionIds.toList());
      notifyListeners();
    }
  }

  // --- Computed Getters for Dashboard Metrics ---

  /// Computes dynamic course progress based on completed chapters
  double courseProgress(String courseCode, int totalChapters) {
    if (totalChapters <= 0) return 0.0;
    final norm = courseCode.replaceAll(' ', '_').replaceAll('-', '_');
    final completed = completedChapters.where((c) => c.startsWith(norm)).length;
    if (completed == 0) {
      // Sensible initial baseline for logic ch 1 demo if present
      if (courseCode.contains('PHIL')) return 0.17;
      return 0.05;
    }
    return (completed / totalChapters).clamp(0.0, 1.0);
  }

  /// Computes real understanding, retrieving, application, and consistency metrics
  LearningStrengthMetrics get learningStrengthMetrics {
    final chCount = completedChapters.length;
    final miscCount = completedMisconceptionIds.length;
    final understanding = (chCount * 8 + miscCount * 4 + 45).clamp(45, 96);

    final retrievalCount = completedRetrievalIds.length;
    final totalAnswered = answeredExamIds.length;
    final retrieving = (retrievalCount * 5 + totalAnswered * 4 + 50).clamp(50, 94);

    final correctCount = answeredExamIds.values.where((v) => v).length;
    final accuracy = totalAnswered > 0 ? (correctCount / totalAnswered) : 0.75;
    final application = (accuracy * 100).round().clamp(40, 98);

    final consistency = (streakDaysNotifier.value * 15 + 40).clamp(40, 99);
    final overall = ((understanding + retrieving + application + consistency) / 4).round();

    return LearningStrengthMetrics(
      overall: overall,
      understanding: understanding,
      retrieving: retrieving,
      application: application,
      consistency: consistency,
    );
  }

  /// Computes COC Exam readiness percentage dynamically
  int get cocReadinessPercent {
    final chCoverage = (completedChapters.length / 12.0).clamp(0.15, 1.0);
    final correctCount = answeredExamIds.values.where((v) => v).length;
    final total = answeredExamIds.length;
    final accuracy = total > 0 ? (correctCount / total) : 0.72;
    return ((chCoverage * 0.45 + accuracy * 0.55) * 100).round().clamp(25, 99);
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
