import 'dart:convert';
import 'dart:io';

import 'package:eagle_app/config/access_policy.dart';
import 'package:eagle_app/screens/onboarding_screen.dart';
import 'package:eagle_app/screens/universal_mock_exam_screen.dart';
import 'package:eagle_app/services/eagle_state_controller.dart';
import 'package:eagle_app/theme/eagle_theme.dart';
import 'package:eagle_app/utils/course_catalog.dart';
import 'package:eagle_app/utils/exam_utils.dart';
import 'package:eagle_app/widgets/course_breadcrumb_header.dart';
import 'package:eagle_app/widgets/course_mock_exam_banner.dart';
import 'package:eagle_app/widgets/eagle_text_formatter.dart';
import 'package:eagle_app/widgets/hu_exam_arena.dart';
import 'package:eagle_app/widgets/logic_visual_diagrams.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapViewport({
  required Widget child,
  required bool isLight,
}) {
  return MaterialApp(
    theme: EagleTheme.lightTheme,
    darkTheme: EagleTheme.darkTheme,
    themeMode: isLight ? ThemeMode.light : ThemeMode.dark,
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 800),
        textScaler: TextScaler.linear(1.15),
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Master Sprint 7 — Global Content & Exam QA Across All 12 Courses', () {
    test(
      '1. Global Exam Shuffle preserves exact answers & distributes beyond A across ALL 12 exam files',
      () async {
        final examDir = Directory('assets/exams');
        final files = examDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

        expect(files.length, 12);

        for (final file in files) {
          final jsonMap =
              jsonDecode(await file.readAsString()) as Map<String, dynamic>;
          final chapters = jsonMap['chapters'] as Map<String, dynamic>;
          final distributedIndices = <int>{};
          int mcqCount = 0;

          for (final entry in chapters.entries) {
            final qList = entry.value as List<dynamic>;
            for (final rawItem in qList) {
              final raw = Map<String, dynamic>.from(rawItem as Map);
              final rawOptions = (raw['options'] as List<dynamic>)
                  .map((e) => e.toString())
                  .toList();
              final origAns = (raw['ans'] as num).toInt();
              final expectedCleanAnswer = origAns < rawOptions.length
                  ? stripOptionPrefix(rawOptions[origAns])
                  : '';

              final p1 = prepareExamQuestion(raw);
              final p2 = prepareExamQuestion(raw);

              expect(p1['ans'], equals(p2['ans']),
                  reason: '${file.path} ch${entry.key} must be deterministic');
              expect(p1['options'], equals(p2['options']));

              final opts = (p1['options'] as List).cast<String>();
              final newAns = p1['ans'] as int;
              expect(stripOptionPrefix(opts[newAns]), expectedCleanAnswer,
                  reason: 'Answer text must be preserved in ${file.path}');

              if (!isBinaryTrueFalseQuestion(raw)) {
                mcqCount++;
                distributedIndices.add(newAns);
                for (int i = 0; i < opts.length; i++) {
                  final prefix = '${String.fromCharCode(65 + i)}. ';
                  expect(opts[i].startsWith(prefix), isTrue,
                      reason: 'Expected prefix $prefix in ${file.path}');
                }
              }
            }
          }

          if (mcqCount >= 5) {
            expect(
              distributedIndices.length,
              greaterThanOrEqualTo(3),
              reason:
                  '${file.path} should distribute correct choices across >=3 indices (got $distributedIndices)',
            );
          }
        }
      },
    );

    test(
      '2. Global Sanitizer strips all Source/Slide artifacts, raw backticks, D_firm across all 70 chapters & 12 exams',
      () async {
        final leakedRef =
            RegExp(r'\bSources?\s+\d+|\bSlide\s+\d+', caseSensitive: false);

        void checkString(String text, String origin) {
          final cleaned = formatEagleText(text);
          expect(leakedRef.hasMatch(cleaned), isFalse,
              reason: 'Leaked Source/Slide in $origin: $cleaned');
          expect(cleaned.contains('D_firm'), isFalse,
              reason: 'Raw D_firm in $origin: $cleaned');
          expect(cleaned.contains('Delta '), isFalse,
              reason: 'Raw Delta token in $origin: $cleaned');

          final spans = parseFormattedSpans(cleaned);
          final buffer = StringBuffer();
          void collect(InlineSpan span) {
            if (span is TextSpan) {
              if (span.text != null) buffer.write(span.text);
              span.children?.forEach(collect);
            }
          }

          for (final s in spans) {
            collect(s);
          }
          expect(buffer.toString().contains('`'), isFalse,
              reason: 'Raw backtick left in spans in $origin');
        }

        // Check all 70 chapter files
        final dataDir = Directory('assets/data');
        final chapterFiles = dataDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList();
        expect(chapterFiles.length, greaterThanOrEqualTo(70));

        for (final file in chapterFiles) {
          final content = await file.readAsString();
          final map = jsonDecode(content) as Map<String, dynamic>;

          void walk(dynamic node, String loc) {
            if (node is String) {
              checkString(node, loc);
            } else if (node is List) {
              for (int i = 0; i < node.length; i++) {
                walk(node[i], '$loc[$i]');
              }
            } else if (node is Map) {
              for (final e in node.entries) {
                walk(e.value, '$loc.${e.key}');
              }
            }
          }

          walk(map, file.path);
        }

        // Check all 12 exam files (questions, options, traps, source badges)
        final examDir = Directory('assets/exams');
        final examFiles = examDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList();
        expect(examFiles.length, 12);

        for (final file in examFiles) {
          final map = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
          final chapters = map['chapters'] as Map<String, dynamic>;
          for (final entry in chapters.entries) {
            for (final rawQ in (entry.value as List)) {
              final q = Map<String, dynamic>.from(rawQ as Map);
              final prepared = prepareExamQuestion(q);
              checkString(prepared['q']?.toString() ?? '', file.path);
              checkString(prepared['source']?.toString() ?? '', file.path);
              checkString(prepared['trap_en']?.toString() ?? '', file.path);
              checkString(prepared['trap_om']?.toString() ?? '', file.path);
              checkString(prepared['trap_am']?.toString() ?? '', file.path);
              for (final opt in (prepared['options'] as List)) {
                checkString(opt.toString(), file.path);
              }
            }
          }
        }
      },
    );

    test(
      '3. Dynamic Learning Strength & Fresh-Install Onboarding start strictly at 0% and false',
      () async {
        SharedPreferences.setMockInitialValues({});
        final ctrl = EagleStateController.instance;
        await ctrl.init();

        expect(ctrl.completedOnboarding, isFalse);
        expect(ctrl.lastOpenedChapter, isNull);
        expect(ctrl.courseProgress('PHIL 1011', 6), 0.0);
        expect(ctrl.courseProgress('ECON 1011', 6), 0.0);
        expect(ctrl.courseProgress('MCED 1011', 4), 0.0);

        final initialMetrics = ctrl.learningStrengthMetrics;
        expect(initialMetrics.understanding, 0);
        expect(initialMetrics.retrieving, 0);
        expect(initialMetrics.application, 0);
        expect(initialMetrics.consistency, 0);
        expect(initialMetrics.overall, 0);

        ctrl.completeOnboarding(
          lang: EagleLang.en,
          stream: 'Natural Science',
          dreamDept: 'Software Engineering',
        );
        expect(ctrl.completedOnboarding, isTrue);
        expect(ctrl.eisScore, 50);
        expect(ctrl.courseProgress('PHIL 1011', 6), 0.0);

        // Progress increases dynamically as student studies
        ctrl.recordChapterOpened(
          courseCode: 'ECON 1011',
          courseTitle: 'Introduction to Economics',
          chapterNumber: 1,
          chapterTitle: 'Foundations of Economics',
          assetPath: CourseCatalog.resolveChapterAssetPath('ECON 1011', 1),
          chapterProgress: 0.4,
        );
        expect(ctrl.lastOpenedChapter?.courseCode, 'ECON 1011');
        expect(ctrl.lastOpenedChapter?.chapterProgress, 0.4);

        ctrl.markChapterCompleted('ECON 1011', 1);
        expect(ctrl.courseProgress('ECON 1011', 6), closeTo(1 / 6, 0.001));

        ctrl.recordMisconceptionCompleted('econ_ch1_m1');
        ctrl.recordRetrievalCompleted('econ_ch1_r1');
        ctrl.recordExamAnswer('econ_ch1_q1', true);

        final updated = ctrl.learningStrengthMetrics;
        expect(updated.understanding, greaterThan(0));
        expect(updated.retrieving, greaterThan(0));
        expect(updated.application, greaterThan(0));
        expect(updated.consistency, greaterThan(0));
        expect(updated.overall, greaterThan(0));
      },
    );

    testWidgets(
      '4. Diagram Deduplication across all 12 courses (Light & Dark Mode, zero duplicate cards on consecutive lessons)',
      (tester) async {
        final testSubjects = [
          {'code': 'PHIL 1011', 'ch': 1},
          {'code': 'ECON 1011', 'ch': 1},
          {'code': 'FLEN 1011', 'ch': 1},
          {'code': 'MATH 1011', 'ch': 3},
          {'code': 'PHYS 1011', 'ch': 1},
          {'code': 'PSYC 1011', 'ch': 1},
          {'code': 'GEES 1011', 'ch': 1},
          {'code': 'MCED 1011', 'ch': 1},
          {'code': 'HIST 1012', 'ch': 1},
          {'code': 'ANTH 1012', 'ch': 1},
          {'code': 'SNIE 1012', 'ch': 1},
        ];

        for (final isLight in [true, false]) {
          for (final item in testSubjects) {
            final code = item['code'] as String;
            final ch = item['ch'] as int;

            await tester.pumpWidget(
              _wrapViewport(
                isLight: isLight,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      LessonMultimediaSection(
                        courseCode: code,
                        chapterNumber: ch,
                        lessonIndex: 0,
                        lessonTitle: 'Lesson 1',
                        lang: EagleLang.en,
                      ),
                      LessonMultimediaSection(
                        courseCode: code,
                        chapterNumber: ch,
                        lessonIndex: 1,
                        lessonTitle: 'Lesson 2',
                        lang: EagleLang.en,
                      ),
                    ],
                  ),
                ),
              ),
            );
            await tester.pump();
            expect(tester.takeException(), isNull,
                reason: '$code ch$ch isLight=$isLight threw');

            if (code != 'PHIL 1011') {
              // On lessonIndex 1, non-Logic cards render SizedBox.shrink so total Container inside lesson 1 is 0
              final secondDiagramFinder = find.byWidgetPredicate(
                (w) => w is LessonMultimediaSection && w.lessonIndex == 1,
              );
              final containersInSecond = find.descendant(
                of: secondDiagramFinder,
                matching: find.byType(Container),
              );
              expect(containersInSecond, findsNothing,
                  reason: '$code ch$ch must not render duplicate diagram on lesson 1');
            }
          }
        }
      },
    );

    testWidgets(
      '5. HuExamArena shows dynamic chapter filter chips & green Correct Answer pill on ECON 1011 Ch 1 & INCL 1012 Ch 1',
      (tester) async {
        // ECON 1011 Ch 1: has MID_2018/2016/2014/COC/TF (>0), does NOT have COMPREHENSIVE (==0)
        await tester.pumpWidget(
          _wrapViewport(
            isLight: true,
            child: HuExamArena(
              chapterData: const {
                'course_code': 'ECON 1011',
                'chapter': {'course_code': 'ECON 1011', 'chapter_number': 1},
              },
              lang: EagleLang.en,
              onEarnEis: (_) {},
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.textContaining('Comprehensive'), findsNothing);
        expect(find.textContaining('All ('), findsOneWidget);

        // Tap first MCQ option (A. ) to reveal Trap Analysis and verify green Correct Answer pill
        final firstOption = find.textContaining('A. ').first;
        await tester.ensureVisible(firstOption);
        await tester.pump();
        await tester.tap(firstOption);
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.textContaining('✔ Correct Answer: '), findsOneWidget);
        expect(tester.takeException(), isNull);

        // INCL 1012 Ch 1: has MID_2018, MID_2016, TF; does NOT have MID_2014 or COC
        await tester.pumpWidget(
          _wrapViewport(
            isLight: true,
            child: HuExamArena(
              chapterData: const {
                'course_code': 'INCL 1012',
                'chapter': {'course_code': 'INCL 1012', 'chapter_number': 1},
              },
              lang: EagleLang.en,
              onEarnEis: (_) {},
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.textContaining('Mid 2014 E.C.'), findsNothing);
        expect(find.textContaining('HU COC Entrance'), findsNothing);
        expect(find.textContaining('All (12)'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '6. 360x800 @ 1.15x Viewport & Light/Dark check: OnboardingScreen (expanded depts + Enter EAGLE (+50 EIS)), Breadcrumb, MockBanner & UniversalMockExamScreen',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        for (final isLight in [true, false]) {
          // A. OnboardingScreen Step 1 -> 2 -> 3
          await tester.pumpWidget(
            _wrapViewport(
              isLight: isLight,
              child: OnboardingScreen(
                onComplete: (_, _, _) {},
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 400));
          await tester.tap(find.text('Next: Discover The Truth →'));
          await tester.pump(const Duration(milliseconds: 400));
          await tester.tap(find.text('Next: Academic GPS Setup →'));
          await tester.pump(const Duration(milliseconds: 400));

          expect(find.text('Enter EAGLE (+50 EIS)'), findsOneWidget);
          expect(find.text('Software Engineering'), findsOneWidget);
          expect(find.text('Medicine'), findsOneWidget);

          // Switch to Social Science and check filtered depts
          final socialBtn = find.textContaining('Social Science');
          await tester.ensureVisible(socialBtn);
          await tester.tap(socialBtn);
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.text('Law'), findsOneWidget);
          expect(find.text('Medicine'), findsNothing);
          expect(tester.takeException(), isNull);

          // B. CourseBreadcrumbHeader & CourseMockExamBanner
          await tester.pumpWidget(
            _wrapViewport(
              isLight: isLight,
              child: Column(
                children: [
                  const CourseBreadcrumbHeader(
                    courseCode: 'MATH 1011-SS',
                    courseTitle: 'Mathematics for Social Sciences',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: CourseMockExamBanner(
                      courseCode: 'ECON 1011',
                      courseTitle: 'Introduction to Economics',
                      lang: EagleLang.en,
                      isPremium: false,
                      onUnlockPremium: () {},
                    ),
                  ),
                ],
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.text('Midterm Mock (FREE)'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // C. UniversalMockExamScreen (30% COC) + submit & review
          await tester.pumpWidget(
            _wrapViewport(
              isLight: isLight,
              child: UniversalMockExamScreen(
                mode: UniversalMockMode.coc30,
                courseCode: 'HU COC 30%',
                courseTitle: 'Haramaya Placement COC',
                lang: EagleLang.en,
                isPremium: false,
                stream: 'Natural Science',
                questionLimitOverride: 2,
                durationSecondsOverride: 600,
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.text('30% HU Placement COC Simulator'), findsOneWidget);

          // Answer first question, advance, answer second, submit
          final opt1 = find.textContaining('A. ').first;
          await tester.ensureVisible(opt1);
          await tester.pump();
          await tester.tap(opt1);
          await tester.pump(const Duration(milliseconds: 200));
          await tester.tap(find.text('Next Question'));
          await tester.pump(const Duration(milliseconds: 300));
          final opt2 = find.textContaining('A. ').first;
          await tester.ensureVisible(opt2);
          await tester.pump();
          await tester.tap(opt2);
          await tester.pump(const Duration(milliseconds: 200));
          await tester.tap(find.textContaining('Submit & See Trap Review'));
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Trilingual Teacher Trap Review'), findsOneWidget);
          expect(find.textContaining('✔ Correct Answer: '), findsWidgets);
          expect(tester.takeException(), isNull);
        }

        // Verify AccessPolicy normalization compatibility
        expect(AccessPolicy.normalizeCourseCode('SNIE 1012'), 'INCL 1012');
      },
    );
  });
}
