import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Verify all 70 chapter JSON files in assets/data/ have 100% complete schema & trilingual content', () {
    final dir = Directory('assets/data');
    final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();

    expect(files.length, equals(70), reason: 'assets/data/ must contain exactly 70 chapter JSON files');

    int validatedCount = 0;

    for (final file in files) {
      final name = file.uri.pathSegments.last;
      final raw = file.readAsStringSync();
      expect(raw.isNotEmpty, isTrue, reason: '$name must not be empty');

      final dynamic decoded;
      try {
        decoded = jsonDecode(raw);
      } catch (e) {
        fail('$name is not valid JSON: $e');
      }

      expect(decoded is Map<String, dynamic>, isTrue, reason: '$name root must be a JSON map');
      final rootMap = decoded as Map<String, dynamic>;
      final ch = (rootMap['chapter'] as Map<String, dynamic>?) ?? rootMap;

      // 1. Chapter title
      final title = ch['title'];
      expect(title is Map, isTrue, reason: '$name must have trilingual chapter title');
      final titleMap = title as Map;
      expect((titleMap['en'] as String?)?.isNotEmpty, isTrue, reason: '$name title.en missing');
      expect((titleMap['om'] as String?)?.isNotEmpty, isTrue, reason: '$name title.om missing');
      expect((titleMap['am'] as String?)?.isNotEmpty, isTrue, reason: '$name title.am missing');

      // 2. Lessons
      final lessons = ch['lessons'];
      expect(lessons is List, isTrue, reason: '$name must have lessons list');
      final lessonList = lessons as List;
      expect(lessonList.isNotEmpty, isTrue, reason: '$name lessons must not be empty');

      for (int i = 0; i < lessonList.length; i++) {
        final l = lessonList[i];
        expect(l is Map, isTrue, reason: '$name lesson $i must be a map');
        final lm = l as Map;
        final lTitle = lm['title'];
        if (lTitle is Map) {
          expect((lTitle['en'] as String?)?.isNotEmpty, isTrue, reason: '$name lesson $i title.en missing');
          expect((lTitle['om'] as String?)?.isNotEmpty, isTrue, reason: '$name lesson $i title.om missing');
          expect((lTitle['am'] as String?)?.isNotEmpty, isTrue, reason: '$name lesson $i title.am missing');
        }
      }

      // 3. Misconception Destroyer
      final misc = ch['misconception_destroyer'];
      expect(misc is List, isTrue, reason: '$name must have misconception_destroyer list');
      final miscList = misc as List;
      expect(miscList.isNotEmpty, isTrue, reason: '$name misconception_destroyer must not be empty');

      for (int i = 0; i < miscList.length; i++) {
        final m = miscList[i];
        expect(m is Map, isTrue, reason: '$name misconception $i must be a map');
        final mm = m as Map;
        expect((mm['id'] as String?)?.isNotEmpty, isTrue, reason: '$name misconception $i id missing');

        final claim = mm['claim'];
        expect(claim is Map, isTrue, reason: '$name misconception $i claim must be a map');
        final claimMap = claim as Map;
        expect((claimMap['en'] as String?)?.isNotEmpty, isTrue, reason: '$name misconception $i claim.en missing');
        expect((claimMap['om'] as String?)?.isNotEmpty, isTrue, reason: '$name misconception $i claim.om missing');
        expect((claimMap['am'] as String?)?.isNotEmpty, isTrue, reason: '$name misconception $i claim.am missing');

        final destruction = mm['destruction'];
        expect(destruction is Map, isTrue, reason: '$name misconception $i destruction must be a map');
        final destructionMap = destruction as Map;
        expect((destructionMap['en'] as String?)?.isNotEmpty, isTrue, reason: '$name misconception $i destruction.en missing');
        expect((destructionMap['om'] as String?)?.isNotEmpty, isTrue, reason: '$name misconception $i destruction.om missing');
        expect((destructionMap['am'] as String?)?.isNotEmpty, isTrue, reason: '$name misconception $i destruction.am missing');
      }

      // 4. Retrieval Prompts
      final retrieval = ch['retrieval_prompts'];
      expect(retrieval is List, isTrue, reason: '$name must have retrieval_prompts list');
      final retrievalList = retrieval as List;
      expect(retrievalList.isNotEmpty, isTrue, reason: '$name retrieval_prompts must not be empty');

      for (int i = 0; i < retrievalList.length; i++) {
        final r = retrievalList[i];
        expect(r is Map, isTrue, reason: '$name retrieval $i must be a map');
        final rm = r as Map;

        final prompt = rm['prompt'];
        expect(prompt is Map, isTrue, reason: '$name retrieval $i prompt must be a map');
        final promptMap = prompt as Map;
        expect((promptMap['en'] as String?)?.isNotEmpty, isTrue, reason: '$name retrieval $i prompt.en missing');
        expect((promptMap['om'] as String?)?.isNotEmpty, isTrue, reason: '$name retrieval $i prompt.om missing');
        expect((promptMap['am'] as String?)?.isNotEmpty, isTrue, reason: '$name retrieval $i prompt.am missing');

        final ideal = rm['ideal_answer'];
        expect(ideal is Map, isTrue, reason: '$name retrieval $i ideal_answer must be a map');
        final idealMap = ideal as Map;
        expect((idealMap['en'] as String?)?.isNotEmpty, isTrue, reason: '$name retrieval $i ideal_answer.en missing');
        expect((idealMap['om'] as String?)?.isNotEmpty, isTrue, reason: '$name retrieval $i ideal_answer.om missing');
        expect((idealMap['am'] as String?)?.isNotEmpty, isTrue, reason: '$name retrieval $i ideal_answer.am missing');
      }

      validatedCount++;
    }

    expect(validatedCount, equals(70));
  });
}
