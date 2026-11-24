import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eagle_app/main.dart';
import 'package:eagle_app/screens/chapter_learning_screen.dart';

void main() {
  testWidgets(
    'all chapter lesson views render at a mobile viewport without exceptions',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final assets = Directory('assets/data')
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('_trilingual.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

      for (final asset in assets) {
        final data =
            jsonDecode(asset.readAsStringSync()) as Map<String, dynamic>;
        final chapter = data['chapter'];
        if (chapter is! Map<String, dynamic> ||
            chapter['lessons'] is! List ||
            (chapter['lessons'] as List).isEmpty) {
          continue;
        }

        await tester.pumpWidget(
          MaterialApp(
            home: ChapterLearningScreen(
              data: data,
              lang: EagleLang.en,
              onLangChanged: (_) {},
              onEarnEis: (_) {},
              initialTab: 1,
            ),
          ),
        );
        final errors = <FlutterErrorDetails>[];
        final previousErrorHandler = FlutterError.onError;
        FlutterError.onError = errors.add;
        await tester.pumpAndSettle();
        FlutterError.onError = previousErrorHandler;
        final overflowingRows = <String>[];
        for (final element in find.byType(Row).evaluate()) {
          final renderObject = element.renderObject;
          if (renderObject is RenderFlex &&
              renderObject.toStringDeep().contains('OVERFLOWING')) {
            overflowingRows.add(renderObject.toStringDeep());
          }
        }
        expect(
          overflowingRows,
          isEmpty,
          reason: overflowingRows.join('\n'),
        );
        if (errors.isNotEmpty) {
          FlutterError.presentError(errors.first);
        }
        final exception = tester.takeException();
        if (errors.isNotEmpty) {
          expect(errors, isEmpty, reason: errors.first.toString());
        }
        expect(
          exception,
          isNull,
          reason: exception is FlutterError
              ? '${asset.path}\n${exception.diagnostics}'
              : asset.path,
        );
      }
    },
  );
}
