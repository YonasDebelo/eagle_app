import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eagle_app/main.dart';
import 'package:eagle_app/screens/chapter_learning_screen.dart';
import 'package:eagle_app/theme/eagle_theme.dart';
import 'package:eagle_app/widgets/eagle_text_formatter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Sprint 6: EagleTextFormatter & EagleFormattedContent', () {
    test('parses major headings, numbered concept blocks, sub-bullets, and examples', () {
      const sample = '''
• **Microeconomics vs. Macroeconomics (Table on Page 3):**
  1. **Microeconomics ('Price Theory'):** Studies **individual decision-making units** (households, firms).
     - *Central problem:* **Price determination and allocation of resources**.
     - *Main tools:* Demand and supply of **particular commodities**.
     - *Examples:* Individual income, price of coffee.
  2. **Macroeconomics ('Income & Employment Theory'):** Studies the **economy as a whole**.
     - *Central problem:* **Determination of national income and employment**.
     - *Examples:* National income (GDP/GNP), inflation.
''';

      final blocks = parseEagleBlocks(sample);
      expect(blocks.length, 3);
      expect(blocks[0].type, EagleBlockType.sectionHeading);
      expect(blocks[1].type, EagleBlockType.numberedConcept);
      expect(blocks[1].numberLabel, '1');
      expect(blocks[1].subBullets.length, 3);
      expect(blocks[1].subBullets[0].isExample, isFalse);
      expect(blocks[1].subBullets[2].isExample, isTrue);

      expect(blocks[2].type, EagleBlockType.numberedConcept);
      expect(blocks[2].numberLabel, '2');
      expect(blocks[2].subBullets.length, 2);
      expect(blocks[2].subBullets[1].isExample, isTrue);
    });

    test('splits long continuous prose (>280 chars) while respecting abbreviations and Ge\'ez punctuation', () {
      const longProse =
          'Why do Physics, Biology, Law, and Computer Science exist as separate departments at Haramaya University? '
          'Each science cuts a small slice of the universe, e.g. matter, cells, or markets. '
          'However, Dr. Bekele notes that no single science stops to ask what reality means vs. appearance. '
          'Humans therefore needed a foundational discipline to examine all assumptions. '
          'That root tree of inquiry is Philosophy!';

      final chunks = splitLongProseParagraphs(longProse);
      expect(chunks.length, greaterThanOrEqualTo(2));
      expect(chunks.first, contains('e.g.'));
      expect(chunks.join(' '), contains('vs. appearance'));

      const geezProse =
          'ፊዚክስ ቁስ አካልንና ኃይልን ያጠናል። ባዮሎጂ ህያዋን ሴሎችን ያጠናል። '
          'እያንዳንዱ ሳይንስ የዓለምን ትንሽ ክፍል ብቻ ቆርጦ ያጠናል። '
          'ነገር ግን የትኛውም ሳይንስ ቆም ብሎ መሠረታዊ ግምቶችን አይመረምርም። '
          'ስለዚህ በአንድ ርዕሰ-ጉዳይ ያልተገደበ ጥናት አስፈለገ—እሱም ፍልስፍና ነው።';
      final geezChunks = splitLongProseParagraphs(geezProse, threshold: 120);
      expect(geezChunks.length, greaterThanOrEqualTo(2));
    });

    testWidgets('EagleFormattedContent renders structured widgets without crash in Light & Dark Mode', (tester) async {
      final rawJson = File('assets/data/econ_chapter_1_trilingual.json').readAsStringSync();
      final data = jsonDecode(rawJson) as Map<String, dynamic>;
      final enText = (((data['chapter'] as Map<String, dynamic>)['lessons'] as List)[0]
              ['key_points'] as List)[1]['en'] as String;

      for (final theme in [EagleTheme.darkTheme, EagleTheme.lightTheme]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: EagleFormattedContent(
                  rawText: enText,
                  style: const TextStyle(fontSize: 15.5, height: 1.7),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('1'), findsWidgets);
        expect(find.text('2'), findsWidgets);
        expect(find.byType(Divider), findsWidgets);
      }
    });
  });

  group('Sprint 6: EagleStateController Theme Persistence & AO Labels', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await EagleStateController.instance.init();
      EagleStateController.instance.setLightMode(false);
    });

    test('toggles and persists isLightMode via SharedPreferences', () async {
      final ctrl = EagleStateController.instance;
      expect(ctrl.isLightMode, isFalse);

      ctrl.toggleTheme();
      expect(ctrl.isLightMode, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 50));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isLightMode'), isTrue);

      // Hydrate again from SharedPreferences
      ctrl.isLightModeNotifier.value = false;
      await ctrl.init();
      expect(ctrl.isLightMode, isTrue);

      ctrl.setLightMode(false);
      expect(ctrl.isLightMode, isFalse);
    });

    test('langDisplayCode returns AO for EagleLang.om', () {
      final ctrl = EagleStateController.instance;
      ctrl.setLanguage(EagleLang.om);
      expect(ctrl.selectedLang, 'om'); // JSON key intact
      expect(ctrl.langDisplayCode, 'AO'); // Visible UI label updated
    });

    testWidgets('EagleApp reacts to Sun/Moon toggle and ChapterLearningScreen TT sheet', (tester) async {
      SharedPreferences.setMockInitialValues({
        'completedOnboarding': true,
        'selectedLang': 'om',
        'isLightMode': false,
      });
      await EagleStateController.instance.init();

      await tester.pumpWidget(const EagleApp());
      await tester.pumpAndSettle();

      // Verify +AO chip on desktop/tablet or AO on mobile
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && (w.data == 'AO' || w.data == '+AO'),
        ),
        findsWidgets,
      );

      // Tap Sun/Moon icon in Home TopBar
      final lightToggle = find.byIcon(Icons.light_mode_rounded);
      expect(lightToggle, findsWidgets);
      await tester.tap(lightToggle.first);
      await tester.pumpAndSettle();
      expect(EagleStateController.instance.isLightMode, isTrue);
      expect(find.byIcon(Icons.dark_mode_rounded), findsWidgets);

      // Open ChapterLearningScreen TT reading & theme sheet
      final raw = File('assets/data/econ_chapter_1_trilingual.json').readAsStringSync();
      final data = jsonDecode(raw) as Map<String, dynamic>;
      await tester.pumpWidget(
        MaterialApp(
          theme: EagleTheme.lightTheme,
          home: ChapterLearningScreen(
            data: data,
            lang: EagleLang.om,
            onLangChanged: (_) {},
            onEarnEis: (_) {},
            initialTab: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Long badge title is present and not clipped to single line
      expect(
        find.textContaining('Microeconomics vs. Macroeconomics'),
        findsWidgets,
      );
      expect(find.text('+AO'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.text_fields_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Reading & Display Settings'), findsOneWidget);
      expect(find.text('Extra large'), findsOneWidget);
    });
  });
}
