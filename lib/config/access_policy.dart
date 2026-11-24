/// Centralized Access Policy for EAGLE Haramaya.
///
/// Controls free vs. locked content boundaries for midterms, finals,
/// exam vaults, and community links.
class AccessPolicy {
  AccessPolicy._();

  /// Maximum chapter number available for 100% free midterm access per course.
  /// Chapters up to this limit are fully unlocked for all students.
  /// Chapters beyond this require the Final & COC Semester Pass.
  static const Map<String, int> maxFreeMidtermChapter = {
    'PHIL 1011': 3,
    'PHYS 1011': 3,
    'PSYC 1011': 4,
    'GEES 1011': 4,
    'MATH 1011': 2,
    'MATH 1011 SS': 2,
    'ECON 1011': 3,
    'FLEN 1011': 2,
    'MCED 1011': 2,
    'HIST 1012': 3,
    'ANTH 1012': 3,
    'INCL 1012': 3,
  };

  /// Public Telegram Community & Resource links.
  static const String publicTelegramChannelUrl = 'https://t.me/EagleHaramaya';
  static const String publicTelegramGroupUrl = 'https://t.me/EagleHaramayaGroup';
  static const String supportTelegramUrl = 'https://t.me/EagleSupportHU';
  static const String vipTelegramInfoText =
      'Includes Private VIP Final & 30% COC Telegram Group';

  /// Standard premium upgrade value proposition copy.
  static const String premiumModalCopy =
      'All Midterm chapters are 100% FREE to prove how EAGLE works! '
      'Unlock all Final Exam chapters, the Full HU Final & 30% Placement COC Vault, '
      'Timed Mock Simulators, and the Private VIP Telegram Group with the Final & COC Semester Pass.';

  /// Normalizes any variation of course code (dashes, underscores, aliases)
  /// to the canonical key used in [maxFreeMidtermChapter].
  static String normalizeCourseCode(String courseCode) {
    final norm = courseCode.toUpperCase().replaceAll('_', ' ').replaceAll('-', ' ').trim();
    if (norm.contains('MATH') && norm.contains('SS')) return 'MATH 1011 SS';
    if (norm.contains('PHIL')) return 'PHIL 1011';
    if (norm.contains('PSYC')) return 'PSYC 1011';
    if (norm.contains('GEES')) return 'GEES 1011';
    if (norm.contains('MATH')) return 'MATH 1011';
    if (norm.contains('PHYS')) return 'PHYS 1011';
    if (norm.contains('ECON')) return 'ECON 1011';
    if (norm.contains('FLEN') || norm.contains('ENGL')) return 'FLEN 1011';
    if (norm.contains('MCED') ||
        norm.contains('MCIE') ||
        norm.contains('CIVI') ||
        norm.contains('MORA')) {
      return 'MCED 1011';
    }
    if (norm.contains('HIST')) return 'HIST 1012';
    if (norm.contains('ANTH')) return 'ANTH 1012';
    if (norm.contains('SNIE') || norm.contains('INCL')) return 'INCL 1012';
    return norm;
  }

  /// Returns true if [chapterNumber] is within the 100% free midterm threshold.
  static bool isChapterFree(String courseCode, int chapterNumber) {
    if (chapterNumber <= 0) return true;
    final code = normalizeCourseCode(courseCode);
    final maxFree = maxFreeMidtermChapter[code] ?? 1;
    return chapterNumber <= maxFree;
  }

  /// Returns true if the student can open and study [chapterNumber].
  static bool canAccessChapter(String courseCode, int chapterNumber, bool isPremium) {
    if (isPremium) return true;
    return isChapterFree(courseCode, chapterNumber);
  }

  /// Returns the UI badge string for a chapter card:
  /// - `'FREE MIDTERM'` for free midterm chapters
  /// - `'OPEN ▶'` if unlocked via Premium Semester Pass
  /// - `'🔒 FINAL PASS'` if locked for non-premium students
  static String badgeLabel(String courseCode, int chapterNumber, bool isPremium) {
    if (isChapterFree(courseCode, chapterNumber)) {
      return 'FREE MIDTERM';
    }
    if (isPremium) {
      return 'OPEN ▶';
    }
    return '🔒 FINAL PASS';
  }
}
