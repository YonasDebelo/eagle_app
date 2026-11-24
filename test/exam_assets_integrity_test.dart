import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Verify all 12 course exam JSON files in assets/exams/ are valid UTF-8 and structurally intact', () {
    final dir = Directory('assets/exams');
    expect(dir.existsSync(), isTrue);

    final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
    expect(files.length, equals(12));

    var totalQuestions = 0;
    var totalChapters = 0;
    final allIds = <String>{};

    for (final file in files) {
      final raw = file.readAsStringSync(encoding: utf8);
      expect(raw.isNotEmpty, isTrue);

      final Map<String, dynamic> data = jsonDecode(raw) as Map<String, dynamic>;
      expect(data.containsKey('course_code'), isTrue);
      expect(data.containsKey('chapters'), isTrue);

      final chapters = data['chapters'] as Map<String, dynamic>;
      expect(chapters.isNotEmpty, isTrue);

      for (final entry in chapters.entries) {
        totalChapters++;
        final qList = entry.value as List<dynamic>;
        expect(qList.isNotEmpty, isTrue);

        for (final q in qList) {
          totalQuestions++;
          final map = q as Map<String, dynamic>;
          expect(map.containsKey('id'), isTrue);
          expect(map.containsKey('q'), isTrue);
          expect(map.containsKey('options'), isTrue);
          expect(map.containsKey('ans'), isTrue);
          expect(map.containsKey('exp_en'), isTrue);

          final id = map['id'] as String;
          allIds.add(id);

          final options = map['options'] as List<dynamic>;
          expect(options.length, greaterThanOrEqualTo(2));
          final ans = map['ans'] as int;
          expect(ans, greaterThanOrEqualTo(0));
          expect(ans, lessThan(options.length));
        }
      }
    }

    // Validation summary:
    // Files: 12, Chapters: 72, Questions: 798, Unique Question IDs: 774

    expect(files.length, equals(12));
    expect(totalChapters, equals(72));
    expect(totalQuestions, equals(798));
    expect(allIds.length, equals(774));
  });
}
