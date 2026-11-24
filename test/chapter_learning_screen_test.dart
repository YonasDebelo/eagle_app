import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eagle_app/main.dart';
import 'package:eagle_app/screens/chapter_learning_screen.dart';

void main() {
  testWidgets('ChapterLearningScreen loads civics_chapter_3_trilingual.json without throwing null subtype errors', (tester) async {
    final rawJson = File('assets/data/civics_chapter_3_trilingual.json').readAsStringSync();
    final data = json.decode(rawJson) as Map<String, dynamic>;

    for (int tabIndex = 0; tabIndex < 5; tabIndex++) {
      await tester.pumpWidget(
        MaterialApp(
          home: ChapterLearningScreen(
            data: data,
            lang: EagleLang.en,
            onLangChanged: (_) {},
            onEarnEis: (_) {},
            initialTab: tabIndex,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('ChapterLearningScreen loads civics_chapter_4_trilingual.json without throwing null subtype errors', (tester) async {
    final rawJson = File('assets/data/civics_chapter_4_trilingual.json').readAsStringSync();
    final data = json.decode(rawJson) as Map<String, dynamic>;

    for (int tabIndex = 0; tabIndex < 5; tabIndex++) {
      await tester.pumpWidget(
        MaterialApp(
          home: ChapterLearningScreen(
            data: data,
            lang: EagleLang.en,
            onLangChanged: (_) {},
            onEarnEis: (_) {},
            initialTab: tabIndex,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('ChapterLearningScreen safely handles completely empty chapter maps with null lists', (tester) async {
    final emptyData = {
      'chapter': <String, dynamic>{},
    };

    for (int tabIndex = 0; tabIndex < 5; tabIndex++) {
      await tester.pumpWidget(
        MaterialApp(
          home: ChapterLearningScreen(
            data: emptyData,
            lang: EagleLang.en,
            onLangChanged: (_) {},
            onEarnEis: (_) {},
            initialTab: tabIndex,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
