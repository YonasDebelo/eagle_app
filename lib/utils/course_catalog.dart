import 'package:flutter/material.dart';
import '../config/access_policy.dart';

class CourseMeta {
  final int index;
  final String code;
  final String shortTitle;
  final String fullTitle;
  final String emoji;
  final int totalChapters;
  final Color accentColor;
  final bool isNatural;
  final bool isSocial;

  const CourseMeta({
    required this.index,
    required this.code,
    required this.shortTitle,
    required this.fullTitle,
    required this.emoji,
    required this.totalChapters,
    required this.accentColor,
    required this.isNatural,
    required this.isSocial,
  });
}

class CourseCatalog {
  CourseCatalog._();

  static const List<CourseMeta> allCourses = [
    CourseMeta(
      index: 0,
      code: 'PHIL 1011',
      shortTitle: 'Logic & Critical Thinking',
      fullTitle: 'Logic & Critical Thinking (PHIL 1011)',
      emoji: '🧠',
      totalChapters: 6,
      accentColor: Color(0xFF00D4FF),
      isNatural: true,
      isSocial: false,
    ),
    CourseMeta(
      index: 1,
      code: 'PSYC 1011',
      shortTitle: 'General Psychology',
      fullTitle: 'General Psychology (PSYC 1011)',
      emoji: '🧬',
      totalChapters: 8,
      accentColor: Color(0xFFA855F7),
      isNatural: true,
      isSocial: false,
    ),
    CourseMeta(
      index: 2,
      code: 'GEES 1011',
      shortTitle: 'Geography of Ethiopia & the Horn',
      fullTitle: 'Geography of Ethiopia & the Horn (GEES 1011)',
      emoji: '🗺️',
      totalChapters: 8,
      accentColor: Color(0xFF10B981),
      isNatural: true,
      isSocial: false,
    ),
    CourseMeta(
      index: 3,
      code: 'MATH 1011',
      shortTitle: 'Mathematics for Natural Sciences',
      fullTitle: 'Mathematics for Natural Sciences (MATH 1011)',
      emoji: '📐',
      totalChapters: 4,
      accentColor: Color(0xFF38BDF8),
      isNatural: true,
      isSocial: false,
    ),
    CourseMeta(
      index: 3,
      code: 'MATH 1011-SS',
      shortTitle: 'Mathematics for Social Sciences',
      fullTitle: 'Mathematics for Social Sciences (MATH 1011-SS)',
      emoji: '📐',
      totalChapters: 4,
      accentColor: Color(0xFF0284C7),
      isNatural: false,
      isSocial: true,
    ),
    CourseMeta(
      index: 4,
      code: 'PHYS 1011',
      shortTitle: 'General Physics',
      fullTitle: 'General Physics (PHYS 1011)',
      emoji: '⚛️',
      totalChapters: 7,
      accentColor: Color(0xFF8B5CF6),
      isNatural: true,
      isSocial: false,
    ),
    CourseMeta(
      index: 6,
      code: 'FLEN 1011',
      shortTitle: 'Communicative English I',
      fullTitle: 'Communicative English Language Skills I (FLEN 1011)',
      emoji: '🇬🇧',
      totalChapters: 5,
      accentColor: Color(0xFF3B82F6),
      isNatural: true,
      isSocial: true,
    ),
    CourseMeta(
      index: 5,
      code: 'ECON 1011',
      shortTitle: 'Introduction to Economics',
      fullTitle: 'Introduction to Economics (ECON 1011)',
      emoji: '📈',
      totalChapters: 6,
      accentColor: Color(0xFF10B981),
      isNatural: false,
      isSocial: true,
    ),
    CourseMeta(
      index: 7,
      code: 'MCED 1011',
      shortTitle: 'Moral & Citizenship Education',
      fullTitle: 'Moral and Citizenship Education (MCED 1011 / MCIE 1012)',
      emoji: '⚖️',
      totalChapters: 4,
      accentColor: Color(0xFFF59E0B),
      isNatural: false,
      isSocial: true,
    ),
    CourseMeta(
      index: 8,
      code: 'HIST 1012',
      shortTitle: 'History of Ethiopia & the Horn',
      fullTitle: 'History of Ethiopia and the Horn (HIST 1012)',
      emoji: '📜',
      totalChapters: 7,
      accentColor: Color(0xFFD97706),
      isNatural: false,
      isSocial: true,
    ),
    CourseMeta(
      index: 9,
      code: 'ANTH 1012',
      shortTitle: 'Social Anthropology',
      fullTitle: 'Social Anthropology (ANTH 1012)',
      emoji: '🌍',
      totalChapters: 7,
      accentColor: Color(0xFF14B8A6),
      isNatural: false,
      isSocial: true,
    ),
    CourseMeta(
      index: 10,
      code: 'SNIE 1012',
      shortTitle: 'Inclusiveness',
      fullTitle: 'Inclusiveness (SNIE 1012)',
      emoji: '🤝',
      totalChapters: 6,
      accentColor: Color(0xFF6366F1),
      isNatural: false,
      isSocial: true,
    ),
  ];

  static CourseMeta findCourse(String courseCode) {
    final norm = AccessPolicy.normalizeCourseCode(courseCode);
    for (final c in allCourses) {
      if (AccessPolicy.normalizeCourseCode(c.code) == norm) {
        return c;
      }
    }
    return allCourses.first;
  }

  static int totalChaptersForCourse(String courseCode) {
    return findCourse(courseCode).totalChapters;
  }

  static List<CourseMeta> coursesForStream(String stream) {
    final isSocial = stream.toLowerCase().contains('social');
    if (isSocial) {
      return allCourses.where((c) => c.isSocial).toList(growable: false);
    }
    return allCourses.where((c) => c.isNatural).toList(growable: false);
  }

  /// Returns the 6 core freshman placement courses for the given [stream]
  /// used in the 30-question 30% Haramaya Placement COC Simulator.
  static List<CourseMeta> placementCoursesForStream(String stream) {
    final isSocial = stream.toLowerCase().contains('social');
    if (isSocial) {
      return [
        findCourse('FLEN 1011'),
        findCourse('MATH 1011-SS'),
        findCourse('ECON 1011'),
        findCourse('MCED 1011'),
        findCourse('HIST 1012'),
        findCourse('ANTH 1012'),
      ];
    }
    return [
      findCourse('PHIL 1011'),
      findCourse('PSYC 1011'),
      findCourse('GEES 1011'),
      findCourse('MATH 1011'),
      findCourse('PHYS 1011'),
      findCourse('FLEN 1011'),
    ];
  }

  static String resolveChapterAssetPath(String courseCode, int chapterNumber) {
    final norm = AccessPolicy.normalizeCourseCode(courseCode);
    switch (norm) {
      case 'PHIL 1011':
        return 'assets/data/logic_chapter_${chapterNumber}_trilingual.json';
      case 'PSYC 1011':
        return 'assets/data/psyc_chapter_${chapterNumber}_trilingual.json';
      case 'GEES 1011':
        return 'assets/data/gees_chapter_${chapterNumber}_trilingual.json';
      case 'MATH 1011':
        return 'assets/data/math_chapter_${chapterNumber}_trilingual.json';
      case 'MATH 1011 SS':
        if (chapterNumber == 1) {
          return 'assets/data/math_chapter_1_trilingual.json';
        }
        if (chapterNumber == 2) {
          return 'assets/data/math_chapter_3_trilingual.json';
        }
        if (chapterNumber == 3) {
          return 'assets/data/math_ss_chapter_3_trilingual.json';
        }
        return 'assets/data/math_ss_chapter_4_trilingual.json';
      case 'PHYS 1011':
        return 'assets/data/phys_chapter_${chapterNumber}_trilingual.json';
      case 'ECON 1011':
        return 'assets/data/econ_chapter_${chapterNumber}_trilingual.json';
      case 'FLEN 1011':
        return 'assets/data/engl_chapter_${chapterNumber}_trilingual.json';
      case 'MCED 1011':
        return 'assets/data/civics_chapter_${chapterNumber}_trilingual.json';
      case 'HIST 1012':
        return 'assets/data/hist_chapter_${chapterNumber}_trilingual.json';
      case 'ANTH 1012':
        return 'assets/data/anth_chapter_${chapterNumber}_trilingual.json';
      case 'INCL 1012':
        return 'assets/data/incl_chapter_${chapterNumber}_trilingual.json';
      default:
        return 'assets/data/logic_chapter_${chapterNumber}_trilingual.json';
    }
  }
}
