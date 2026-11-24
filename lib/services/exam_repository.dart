import 'dart:collection';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'exam_loader_stub.dart'
    if (dart.library.io) 'exam_loader_mobile.dart' as loader;

/// Top-level decoder function required for Flutter isolate `compute`.
Map<String, dynamic> _decodeExamFile(String raw) {
  return jsonDecode(raw) as Map<String, dynamic>;
}

/// Resolves various course code aliases to the canonical JSON asset path.
String? resolveExamAssetPath(String courseCode) {
  final norm = courseCode.toUpperCase().replaceAll('_', ' ').replaceAll('-', ' ').trim();
  if (norm.contains('MATH') && norm.contains('SS')) {
    return 'assets/exams/math_1011_ss.json';
  }
  if (norm.contains('PHIL')) return 'assets/exams/phil_1011.json';
  if (norm.contains('PSYC')) return 'assets/exams/psyc_1011.json';
  if (norm.contains('GEES')) return 'assets/exams/gees_1011.json';
  if (norm.contains('MATH')) return 'assets/exams/math_1011.json';
  if (norm.contains('PHYS')) return 'assets/exams/phys_1011.json';
  if (norm.contains('ECON')) return 'assets/exams/econ_1011.json';
  if (norm.contains('FLEN') || norm.contains('ENGL')) return 'assets/exams/flen_1011.json';
  if (norm.contains('MCED') || norm.contains('MCIE') || norm.contains('CIVI') || norm.contains('MORA')) {
    return 'assets/exams/civics_1011.json';
  }
  if (norm.contains('HIST')) return 'assets/exams/hist_1012.json';
  if (norm.contains('ANTH')) return 'assets/exams/anth_1012.json';
  if (norm.contains('SNIE') || norm.contains('INCL')) return 'assets/exams/incl_1012.json';
  return null;
}

/// High-performance, off-main-thread Exam Repository with LRU cache.
///
/// Keeps at most 2 decoded course files in memory at a time to prevent OOM
/// on low-end 2GB RAM Android phones, while avoiding repeated UI stutter.
class ExamRepository {
  ExamRepository._();

  static final ExamRepository instance = ExamRepository._();

  static const int _maxCacheSize = 2;
  final LinkedHashMap<String, Map<String, dynamic>> _cache = LinkedHashMap();
  final Map<String, Future<Map<String, dynamic>>> _inFlight = {};

  /// Loads questions for a given [courseCode] and [chapterNumber].
  /// Returns an empty list if course or chapter is not found.
  Future<List<Map<String, dynamic>>> loadQuestions(
    String courseCode,
    int chapterNumber,
  ) async {
    final assetPath = resolveExamAssetPath(courseCode);
    if (assetPath == null) return const [];

    final courseData = await loadCourseExamFile(assetPath);
    final chapters = courseData['chapters'] as Map<String, dynamic>?;
    if (chapters == null) return const [];

    final qList = chapters['$chapterNumber'] as List<dynamic>?;
    if (qList == null) return const [];

    return qList.cast<Map<String, dynamic>>();
  }

  /// Loads, parses, and LRU-caches an entire course exam file.
  Future<Map<String, dynamic>> loadCourseExamFile(String assetPath) async {
    if (_cache.containsKey(assetPath)) {
      final cached = _cache.remove(assetPath)!;
      _cache[assetPath] = cached;
      return cached;
    }

    if (_inFlight.containsKey(assetPath)) {
      return _inFlight[assetPath]!;
    }

    final future = _loadAndDecode(assetPath);
    _inFlight[assetPath] = future;

    try {
      final decoded = await future;
      _cache[assetPath] = decoded;
      if (_cache.length > _maxCacheSize) {
        _cache.remove(_cache.keys.first);
      }
      return decoded;
    } finally {
      _inFlight.remove(assetPath);
    }
  }

  Future<Map<String, dynamic>> _loadAndDecode(String assetPath) async {
    final isTest = ServicesBinding.instance.runtimeType.toString().contains('Test');
    String? raw;
    if (isTest) {
      raw = loader.readAssetFileIfTest(assetPath);
    }
    raw ??= await rootBundle.loadString(assetPath);

    if (isTest) {
      return _decodeExamFile(raw);
    }
    return compute(_decodeExamFile, raw);
  }

  /// Clears in-memory cache (primarily for tests or memory pressure).
  void clearCache() {
    _cache.clear();
    _inFlight.clear();
  }

  /// Current number of course files cached in memory.
  int get cachedCoursesCount => _cache.length;
}
