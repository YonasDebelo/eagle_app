import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eagle_app/main.dart';
import 'package:eagle_app/widgets/hu_exam_arena.dart';

void main() {
  testWidgets('HuExamArena safely extracts PSYC 1011 when wrapped in data["chapter"]', (tester) async {
    final psycData = {
      'chapter': {
        'chapter_number': 1,
        'course_code': 'PSYC 1011',
      },
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HuExamArena(
            chapterData: psycData,
            lang: EagleLang.en,
            onEarnEis: (_) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify it displays PSYC 1011 Exam Bank header and not PHIL 1011
    expect(find.textContaining('PSYC 1011'), findsWidgets);
    expect(find.textContaining('Wilhelm Wundt'), findsWidgets);
  });

  testWidgets('HuExamArena loads PSYC Chapter 2 questions when chapter_number is 2 in data["chapter"]', (tester) async {
    final psycCh2Data = {
      'chapter': {
        'chapter_number': 2,
        'course_code': 'PSYC 1011',
      },
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HuExamArena(
            chapterData: psycCh2Data,
            lang: EagleLang.en,
            onEarnEis: (_) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('PSYC 1011'), findsWidgets);
    expect(find.textContaining('Classical Conditioning'), findsWidgets);
  });

  testWidgets('HuExamArena safely extracts flat chapterData without "chapter" wrapper', (tester) async {
    final flatPsycData = {
      'chapter_number': 1,
      'course_code': 'PSYC 1011',
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HuExamArena(
            chapterData: flatPsycData,
            lang: EagleLang.en,
            onEarnEis: (_) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('PSYC 1011'), findsWidgets);
    expect(find.textContaining('Wilhelm Wundt'), findsWidgets);
  });

  testWidgets('HuExamArena safely loads PHIL 1011 with course_id at root', (tester) async {
    final logic1Data = {
      'course_id': 'PHIL_1011',
      'chapter': {
        'chapter_number': 1,
      },
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HuExamArena(
            chapterData: logic1Data,
            lang: EagleLang.en,
            onEarnEis: (_) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('PSYC 1011'), findsNothing);
    expect(find.textContaining('Verified Haramaya Past Exam Bank (Ch. 1)'), findsWidgets);
  });

  testWidgets('HuExamArena does not collide on future unmapped course chapters', (tester) async {
    final futureCourseData = {
      'chapter': {
        'chapter_number': 99,
        'course_code': 'MATH 1011',
      },
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HuExamArena(
            chapterData: futureCourseData,
            lang: EagleLang.en,
            onEarnEis: (_) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Registry returns empty list, so no questions are displayed (0 questions found)
    expect(find.textContaining('🔥 All (0)'), findsWidgets);
  });

  testWidgets('HuExamArena safely loads MCED 1011 Chapters 1 to 4 with verified questions', (tester) async {
    for (int ch = 1; ch <= 4; ch++) {
      final civicsData = {
        'chapter': {
          'chapter_number': ch,
          'course_code': 'MCED 1011',
        },
      };

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HuExamArena(
              chapterData: civicsData,
              lang: EagleLang.en,
              onEarnEis: (_) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check header displays MCED 1011
      expect(find.textContaining('MCED 1011 Moral and Citizenship Education Exam Bank'), findsWidgets);
      // Check 12 verified questions are loaded for each chapter
      expect(find.textContaining('🔥 All (12)'), findsWidgets);
    }
  });

  test('All canonical course files in assets/exams/ load valid questions with zero missing keys', () async {
    final canonicalCourses = [
      'PHIL 1011',
      'PSYC 1011',
      'GEES 1011',
      'MATH 1011',
      'MATH 1011 SS',
      'PHYS 1011',
      'ECON 1011',
      'FLEN 1011',
      'MCED 1011',
      'HIST 1012',
      'ANTH 1012',
      'SNIE 1012',
    ];

    for (final course in canonicalCourses) {
      final qs = await ExamRepository.instance.loadQuestions(course, 1);
      expect(qs, isNotEmpty, reason: 'Course $course chapter 1 should have verified questions');

      for (final q in qs) {
        expect(q.containsKey('id'), isTrue);
        expect(q.containsKey('q'), isTrue);
        expect(q.containsKey('options'), isTrue);
        expect(q.containsKey('ans'), isTrue);
        expect(q.containsKey('exp_en'), isTrue);
        expect(q['options'], isA<List>());
        expect((q['options'] as List).isNotEmpty, isTrue);
      }
    }
  });
}
