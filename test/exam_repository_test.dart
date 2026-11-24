import 'package:flutter_test/flutter_test.dart';
import 'package:eagle_app/services/exam_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ExamRepository Tests', () {
    setUp(() {
      ExamRepository.instance.clearCache();
    });

    test('resolveExamAssetPath maps aliases correctly', () {
      expect(resolveExamAssetPath('PHIL 1011'), 'assets/exams/phil_1011.json');
      expect(resolveExamAssetPath('PHIL_1011'), 'assets/exams/phil_1011.json');
      expect(resolveExamAssetPath('psyc 1011'), 'assets/exams/psyc_1011.json');
      expect(resolveExamAssetPath('GEES_1011'), 'assets/exams/gees_1011.json');
      expect(resolveExamAssetPath('MATH 1011'), 'assets/exams/math_1011.json');
      expect(resolveExamAssetPath('MATH 1011-SS'), 'assets/exams/math_1011_ss.json');
      expect(resolveExamAssetPath('MATH_1011_SS'), 'assets/exams/math_1011_ss.json');
      expect(resolveExamAssetPath('MATH 1011 SS'), 'assets/exams/math_1011_ss.json');
      expect(resolveExamAssetPath('PHYS 1011'), 'assets/exams/phys_1011.json');
      expect(resolveExamAssetPath('ECON 1011'), 'assets/exams/econ_1011.json');
      expect(resolveExamAssetPath('FLEN 1011'), 'assets/exams/flen_1011.json');
      expect(resolveExamAssetPath('ENGL 1011'), 'assets/exams/flen_1011.json');
      expect(resolveExamAssetPath('MCED 1011'), 'assets/exams/civics_1011.json');
      expect(resolveExamAssetPath('MCED 1011'), isNot(equals('assets/exams/phil_1011.json')));
      expect(resolveExamAssetPath('MCIE 1012'), 'assets/exams/civics_1011.json');
      expect(resolveExamAssetPath('CIVICS 1011'), 'assets/exams/civics_1011.json');
      expect(resolveExamAssetPath('MORAL 1011'), 'assets/exams/civics_1011.json');
      expect(resolveExamAssetPath('HIST 1012'), 'assets/exams/hist_1012.json');
      expect(resolveExamAssetPath('ANTH 1012'), 'assets/exams/anth_1012.json');
      expect(resolveExamAssetPath('ANTH 101'), 'assets/exams/anth_1012.json');
      expect(resolveExamAssetPath('SNIE 1012'), 'assets/exams/incl_1012.json');
      expect(resolveExamAssetPath('INCLUSIVENESS'), 'assets/exams/incl_1012.json');
      expect(resolveExamAssetPath('UNKNOWN_COURSE'), isNull);
    });

    test('every canonical course code maps to its own distinct asset with zero cross-course collisions', () {
      final canonicalCourses = {
        'PHIL 1011': 'assets/exams/phil_1011.json',
        'PSYC 1011': 'assets/exams/psyc_1011.json',
        'GEES 1011': 'assets/exams/gees_1011.json',
        'MATH 1011': 'assets/exams/math_1011.json',
        'MATH 1011 SS': 'assets/exams/math_1011_ss.json',
        'PHYS 1011': 'assets/exams/phys_1011.json',
        'ECON 1011': 'assets/exams/econ_1011.json',
        'FLEN 1011': 'assets/exams/flen_1011.json',
        'MCED 1011': 'assets/exams/civics_1011.json',
        'HIST 1012': 'assets/exams/hist_1012.json',
        'ANTH 1012': 'assets/exams/anth_1012.json',
        'INCL 1012': 'assets/exams/incl_1012.json',
      };

      final mappedAssets = <String>{};
      for (final entry in canonicalCourses.entries) {
        final path = resolveExamAssetPath(entry.key);
        expect(path, equals(entry.value), reason: 'Course ${entry.key} must map to ${entry.value}');
        expect(mappedAssets.contains(path), isFalse, reason: 'Duplicate target file $path for ${entry.key}');
        mappedAssets.add(path!);
      }
      expect(mappedAssets.length, equals(12));
    });

    test('loadQuestions loads questions and enforces LRU cache limit of 2', () async {
      // 1. Load Logic Ch 1
      final philQ = await ExamRepository.instance.loadQuestions('PHIL 1011', 1);
      expect(philQ.isNotEmpty, isTrue);
      expect(ExamRepository.instance.cachedCoursesCount, equals(1));

      // 2. Load Psychology Ch 1
      final psycQ = await ExamRepository.instance.loadQuestions('PSYC 1011', 1);
      expect(psycQ.isNotEmpty, isTrue);
      expect(ExamRepository.instance.cachedCoursesCount, equals(2));

      // 3. Load Geography Ch 1 -> should evict the oldest (phil_1011.json)
      final geesQ = await ExamRepository.instance.loadQuestions('GEES 1011', 1);
      expect(geesQ.isNotEmpty, isTrue);
      expect(ExamRepository.instance.cachedCoursesCount, equals(2));

      // 4. Unknown chapter returns empty list
      final emptyQ = await ExamRepository.instance.loadQuestions('PHIL 1011', 99);
      expect(emptyQ, isEmpty);

      // 5. Unknown course returns empty list
      final unknownCourseQ = await ExamRepository.instance.loadQuestions('FUTURE 9999', 1);
      expect(unknownCourseQ, isEmpty);
    });
  });
}
