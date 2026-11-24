import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eagle_app/main.dart';
import 'package:eagle_app/screens/chapter_learning_screen.dart';

void main() {
  testWidgets(
    'representative chapters render all tabs and languages without exceptions',
    (tester) async {
      final assets = _representativeChapterAssets();
      expect(assets, isNotEmpty);

      for (final asset in assets) {
        final data = jsonDecode(File(asset).readAsStringSync())
            as Map<String, dynamic>;

        for (final lang in EagleLang.values) {
          for (var tabIndex = 0; tabIndex < 5; tabIndex++) {
            await tester.pumpWidget(
              MaterialApp(
                home: ChapterLearningScreen(
                  data: data,
                  lang: lang,
                  onLangChanged: (_) {},
                  onEarnEis: (_) {},
                  initialTab: tabIndex,
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: '$asset, language=$lang, tab=$tabIndex',
            );
          }
        }
      }
    },
  );
}

List<String> _representativeChapterAssets() {
  final files = Directory('assets/data')
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('_chapter_1_trilingual.json'))
      .map((file) => file.path)
      .toList()
    ..sort();

  final selected = <String>[];
  for (final file in files) {
    final name = file.replaceAll('\\', '/').split('/').last;
    if (name.startsWith('math_') ||
        name.startsWith('phys_') ||
        name.startsWith('logic_') ||
        name.startsWith('gees_') ||
        name.startsWith('psyc_') ||
        name.startsWith('incl_') ||
        name.startsWith('econ_') ||
        name.startsWith('engl_') ||
        name.startsWith('civics_') ||
        name.startsWith('hist_') ||
        name.startsWith('anth_')) {
      selected.add(file);
    }
  }
  return selected;
}
