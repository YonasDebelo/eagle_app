import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eagle_app/main.dart';
import 'package:eagle_app/screens/onboarding_screen.dart';
import 'package:eagle_app/screens/course_detail_screen.dart';
import 'package:eagle_app/screens/math_course_screen.dart';
import 'package:eagle_app/screens/chapter_learning_screen.dart';
import 'package:eagle_app/screens/logic_cram_and_mock_screen.dart';
import 'package:eagle_app/theme/eagle_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithBudgetPhone(Widget child, {bool isLight = false}) {
  return MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 800),
      textScaler: TextScaler.linear(1.15),
    ),
    child: MaterialApp(
      theme: isLight ? EagleTheme.lightTheme : EagleTheme.darkTheme,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EagleStateController.instance.init();
  });

  for (final isLight in [false, true]) {
    final modeName = isLight ? 'Light Mode' : 'Dark Mode';
    group('360x800 Mobile Viewport Stress Tests (1.15x TextScaler) - $modeName', () {
      testWidgets('OnboardingScreen pumps through all steps without overflow ($modeName)', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _wrapWithBudgetPhone(
            OnboardingScreen(
              onComplete: (stream, dept, lang) {},
            ),
            isLight: isLight,
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Step 0: Welcome / University select + AO label check
        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.text('🌳 AO'), findsOneWidget);

        // Tap through Next buttons
        final nextFinder = find.widgetWithText(ElevatedButton, 'Next →');
        if (nextFinder.evaluate().isNotEmpty) {
          await tester.tap(nextFinder);
          await tester.pump(const Duration(milliseconds: 300));
        }

        final continueFinder = find.textContaining('Continue');
        if (continueFinder.evaluate().isNotEmpty) {
          await tester.tap(continueFinder.first);
          await tester.pump(const Duration(milliseconds: 300));
        }
      });

      testWidgets('MainShell pumps Dashboard, Courses, Progress, Profile tabs without overflow ($modeName)', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _wrapWithBudgetPhone(
            MainShell(
              lang: EagleLang.en,
              onLangChanged: (_) {},
              isPremium: false,
              onUnlockPremium: () {},
              eisScore: 250,
              onAddEis: (_) {},
              stream: 'Natural Science',
              dreamDept: 'Software Engineering',
              onReplayOrientation: () {},
            ),
            isLight: isLight,
          ),
        );
        await tester.pumpAndSettle();

        // Tab 0: Home / Dashboard
        expect(find.byType(MainShell), findsOneWidget);

        // Switch to Tab 1: Courses
        final coursesTab = find.text('Courses');
        if (coursesTab.evaluate().isNotEmpty) {
          await tester.tap(coursesTab.last);
          await tester.pumpAndSettle();
        }

        // Switch to Tab 3: Progress / Analytics
        final progressTab = find.text('Progress');
        if (progressTab.evaluate().isNotEmpty) {
          await tester.tap(progressTab.last);
          await tester.pumpAndSettle();
        }

        // Switch to Tab 4: Profile
        final profileTab = find.text('Profile');
        if (profileTab.evaluate().isNotEmpty) {
          await tester.tap(profileTab.last);
          await tester.pumpAndSettle();
          expect(find.text('Appearance (Light / Dark Mode)'), findsOneWidget);
        }
      });

      testWidgets('CourseDetailScreen (Logic) renders without overflow ($modeName)', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _wrapWithBudgetPhone(
            CourseDetailScreen(
              lang: EagleLang.en,
              isPremium: false,
              onUnlockPremium: () {},
            ),
            isLight: isLight,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CourseDetailScreen), findsOneWidget);
      });

      testWidgets('MathCourseScreen (Natural and Social science) toggles without overflow ($modeName)', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _wrapWithBudgetPhone(
            MathCourseScreen(
              lang: EagleLang.en,
              isPremium: false,
              onUnlockPremium: () {},
            ),
            isLight: isLight,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(MathCourseScreen), findsOneWidget);

        // Toggle to Social Science
        final socialToggle = find.textContaining('Social Science');
        if (socialToggle.evaluate().isNotEmpty) {
          await tester.tap(socialToggle.first);
          await tester.pumpAndSettle();
        }
      });

      testWidgets('ChapterLearningScreen renders all 5 tabs without overflow ($modeName)', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // Load Logic Chapter 1 data
        final raw = File('assets/data/logic_chapter_1_trilingual.json').readAsStringSync();
        final data = jsonDecode(raw) as Map<String, dynamic>;

        for (int tabIdx = 0; tabIdx < 5; tabIdx++) {
          await tester.pumpWidget(
            _wrapWithBudgetPhone(
              ChapterLearningScreen(
                data: data,
                lang: EagleLang.en,
                onLangChanged: (_) {},
                onEarnEis: (_) {},
                initialTab: tabIdx,
              ),
              isLight: isLight,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(ChapterLearningScreen), findsOneWidget);
          expect(find.text('+AO'), findsOneWidget);
        }
      });

      testWidgets('LogicCramAndMockScreen renders without overflow ($modeName)', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        for (int tabIdx = 0; tabIdx < 2; tabIdx++) {
          await tester.pumpWidget(
            _wrapWithBudgetPhone(
              LogicCramAndMockScreen(
                lang: EagleLang.en,
                onEarnEis: (_) {},
                initialTab: tabIdx,
              ),
              isLight: isLight,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(LogicCramAndMockScreen), findsOneWidget);
        }
      });
    });
  }

  group('Sprint 5 & 6 Functional Checks (360x800)', () {
    testWidgets('Amharic Hero Quote, Course Count (11), Stream Label, AO Label & Single-Line Percentages', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _wrapWithBudgetPhone(
          MainShell(
            lang: EagleLang.am,
            onLangChanged: (_) {},
            isPremium: false,
            onUnlockPremium: () {},
            eisScore: 250,
            onAddEis: (_) {},
            stream: 'Natural Science',
            dreamDept: 'Software Engineering',
            onReplayOrientation: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Amharic Eagle Quote appears when EagleLang.am is active
      expect(
        find.text('ንስር ከሌሎች ወፎች ጋር አይፎካከርም፤ የተሻለ የራሱ ማንነት መሆን ላይ ብቻ ያተኩራል።'),
        findsOneWidget,
      );

      // 2. Switch to Courses tab and verify clean stream filter & matching count (11)
      await tester.tap(find.text('Courses').last);
      await tester.pumpAndSettle();

      expect(find.text('🌟 All Courses (11)'), findsOneWidget);
      expect(find.text('🔬 Natural Science Stream • Sem 1'), findsOneWidget);
      expect(find.textContaining('(11)'), findsWidgets);

      // Tap Natural Science filter chip and verify header reflects 6 courses
      await tester.tap(find.text('🔬 Natural Science Stream • Sem 1'));
      await tester.pumpAndSettle();
      expect(find.textContaining('6'), findsWidgets);

      // 3. Verify Logic Ch.1 mission om no longer contains stray Arabic word
      final raw = File('assets/data/logic_chapter_1_trilingual.json').readAsStringSync();
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final missionOm = (data['chapter'] as Map<String, dynamic>)['mission']['om'] as String;
      expect(missionOm, contains('sammuutti qabachuu (memorize)'));
      expect(missionOm.contains('حفظ'), isFalse);
    });
  });
}
