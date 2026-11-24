import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all trilingual course assets are valid and structurally usable', () {
    final assetDirectory = Directory('assets/data');
    final files = assetDirectory
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('_trilingual.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    expect(files, isNotEmpty);

    for (final file in files) {
      final name = file.uri.pathSegments.last;
      final decoded = jsonDecode(file.readAsStringSync());
      expect(decoded, isA<Map<String, dynamic>>(), reason: name);

      final data = decoded as Map<String, dynamic>;
      final chapter = data['chapter'];
      if (chapter != null) {
        expect(chapter, isA<Map<String, dynamic>>(), reason: name);
        final chapterMap = chapter as Map<String, dynamic>;
        expect(chapterMap['chapter_number'], isA<int>(), reason: name);
        final courseCode = chapterMap['course_code'] ?? data['course_id'];
        expect(courseCode, isA<String>(), reason: name);
        expect(chapterMap['title'], isA<Map<String, dynamic>>(), reason: name);
        expect(chapterMap['lessons'], isA<List>(), reason: name);
      } else {
        expect(data['course_id'], isA<String>(), reason: name);
        expect(data['course_title'], isA<Map<String, dynamic>>(), reason: name);
      }
    }
  });
}
