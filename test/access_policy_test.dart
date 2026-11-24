import 'package:flutter_test/flutter_test.dart';
import 'package:eagle_app/config/access_policy.dart';

void main() {
  group('AccessPolicy Midterm & Final Boundaries', () {
    test('contains exact canonical courses with correct free limits', () {
      expect(AccessPolicy.maxFreeMidtermChapter['PHIL 1011'], 3);
      expect(AccessPolicy.maxFreeMidtermChapter['PHYS 1011'], 3);
      expect(AccessPolicy.maxFreeMidtermChapter['PSYC 1011'], 4);
      expect(AccessPolicy.maxFreeMidtermChapter['GEES 1011'], 4);
      expect(AccessPolicy.maxFreeMidtermChapter['MATH 1011'], 2);
      expect(AccessPolicy.maxFreeMidtermChapter['MATH 1011 SS'], 2);
      expect(AccessPolicy.maxFreeMidtermChapter['ECON 1011'], 3);
      expect(AccessPolicy.maxFreeMidtermChapter['FLEN 1011'], 2);
      expect(AccessPolicy.maxFreeMidtermChapter['MCED 1011'], 2);
      expect(AccessPolicy.maxFreeMidtermChapter['HIST 1012'], 3);
      expect(AccessPolicy.maxFreeMidtermChapter['ANTH 1012'], 3);
      expect(AccessPolicy.maxFreeMidtermChapter['INCL 1012'], 3);
    });

    test('isChapterFree accurately identifies free midterm chapters', () {
      // Logic: 1-3 free, 4-6 locked
      expect(AccessPolicy.isChapterFree('PHIL 1011', 1), isTrue);
      expect(AccessPolicy.isChapterFree('PHIL 1011', 2), isTrue);
      expect(AccessPolicy.isChapterFree('PHIL 1011', 3), isTrue);
      expect(AccessPolicy.isChapterFree('PHIL 1011', 4), isFalse);
      expect(AccessPolicy.isChapterFree('PHIL 1011', 5), isFalse);
      expect(AccessPolicy.isChapterFree('PHIL 1011', 6), isFalse);

      // Physics: 1-3 free, 4-7 locked
      expect(AccessPolicy.isChapterFree('PHYS 1011', 1), isTrue);
      expect(AccessPolicy.isChapterFree('PHYS 1011', 3), isTrue);
      expect(AccessPolicy.isChapterFree('PHYS 1011', 4), isFalse);
      expect(AccessPolicy.isChapterFree('PHYS 1011', 7), isFalse);

      // Psychology: 1-4 free, 5-10 locked
      expect(AccessPolicy.isChapterFree('PSYC 1011', 1), isTrue);
      expect(AccessPolicy.isChapterFree('PSYC 1011', 4), isTrue);
      expect(AccessPolicy.isChapterFree('PSYC 1011', 5), isFalse);
      expect(AccessPolicy.isChapterFree('PSYC 1011', 10), isFalse);

      // Math (Natural & Social): 1-2 free, 3-4 locked
      expect(AccessPolicy.isChapterFree('MATH 1011', 1), isTrue);
      expect(AccessPolicy.isChapterFree('MATH 1011', 2), isTrue);
      expect(AccessPolicy.isChapterFree('MATH 1011', 3), isFalse);
      expect(AccessPolicy.isChapterFree('MATH 1011 SS', 2), isTrue);
      expect(AccessPolicy.isChapterFree('MATH 1011 SS', 3), isFalse);

      // English: 1-2 free, 3-5 locked
      expect(AccessPolicy.isChapterFree('FLEN 1011', 2), isTrue);
      expect(AccessPolicy.isChapterFree('FLEN 1011', 3), isFalse);

      // Civics: 1-2 free, 3-4 locked
      expect(AccessPolicy.isChapterFree('MCED 1011', 2), isTrue);
      expect(AccessPolicy.isChapterFree('MCED 1011', 3), isFalse);

      // History: 1-3 free, 4-7 locked
      expect(AccessPolicy.isChapterFree('HIST 1012', 3), isTrue);
      expect(AccessPolicy.isChapterFree('HIST 1012', 4), isFalse);

      // Anthropology: 1-3 free, 4-7 locked
      expect(AccessPolicy.isChapterFree('ANTH 1012', 3), isTrue);
      expect(AccessPolicy.isChapterFree('ANTH 1012', 4), isFalse);

      // Inclusiveness: 1-3 free, 4-6 locked
      expect(AccessPolicy.isChapterFree('INCL 1012', 3), isTrue);
      expect(AccessPolicy.isChapterFree('INCL 1012', 4), isFalse);
    });

    test('canAccessChapter respects premium status', () {
      // Non-premium can only access free chapters
      expect(AccessPolicy.canAccessChapter('PHIL 1011', 3, false), isTrue);
      expect(AccessPolicy.canAccessChapter('PHIL 1011', 4, false), isFalse);

      // Premium unlocks all chapters
      expect(AccessPolicy.canAccessChapter('PHIL 1011', 4, true), isTrue);
      expect(AccessPolicy.canAccessChapter('PHIL 1011', 6, true), isTrue);
      expect(AccessPolicy.canAccessChapter('PHYS 1011', 7, true), isTrue);
      expect(AccessPolicy.canAccessChapter('PSYC 1011', 10, true), isTrue);
    });

    test('badgeLabel returns correct badge strings', () {
      // Free Midterm
      expect(AccessPolicy.badgeLabel('PHIL 1011', 1, false), 'FREE MIDTERM');
      expect(AccessPolicy.badgeLabel('PHIL 1011', 1, true), 'FREE MIDTERM');

      // Locked Final (Non-premium)
      expect(AccessPolicy.badgeLabel('PHIL 1011', 4, false), '🔒 FINAL PASS');

      // Unlocked Final (Premium)
      expect(AccessPolicy.badgeLabel('PHIL 1011', 4, true), 'OPEN ▶');
    });

    test('normalizes code variants and aliases', () {
      expect(AccessPolicy.normalizeCourseCode('phil_1011'), 'PHIL 1011');
      expect(AccessPolicy.normalizeCourseCode('PHIL-1011'), 'PHIL 1011');
      expect(AccessPolicy.normalizeCourseCode('mora-1011'), 'MCED 1011');
      expect(AccessPolicy.normalizeCourseCode('civi_1011'), 'MCED 1011');
      expect(AccessPolicy.normalizeCourseCode('mcie 1011'), 'MCED 1011');
      expect(AccessPolicy.normalizeCourseCode('engl 1011'), 'FLEN 1011');
      expect(AccessPolicy.normalizeCourseCode('snie 1012'), 'INCL 1012');
      expect(AccessPolicy.normalizeCourseCode('math_1011_ss'), 'MATH 1011 SS');
    });

    test('community constants and modal copy are well-formed', () {
      expect(AccessPolicy.publicTelegramChannelUrl, 'https://t.me/EagleHaramaya');
      expect(AccessPolicy.publicTelegramGroupUrl, 'https://t.me/EagleHaramayaGroup');
      expect(AccessPolicy.supportTelegramUrl, 'https://t.me/EagleSupportHU');
      expect(AccessPolicy.vipTelegramInfoText.isNotEmpty, isTrue);
      expect(AccessPolicy.premiumModalCopy, contains('100% FREE'));
      expect(AccessPolicy.premiumModalCopy, contains('Final Exam'));
    });
  });
}
