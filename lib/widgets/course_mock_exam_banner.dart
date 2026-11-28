import 'package:flutter/material.dart';
import '../main.dart' show EagleLang;
import '../screens/universal_mock_exam_screen.dart';
import '../theme/eagle_theme.dart';
import 'eagle_glass.dart';

/// Sleek Course Timed Mock Exam Banner wired into every course screen.
/// Launches either:
/// - Free Midterm Timed Mock (from the course's free midterm chapters)
/// - Final Exam Timed Mock (for Final & COC Pass members, or calls [onUnlockPremium])
class CourseMockExamBanner extends StatelessWidget {
  final String courseCode;
  final String courseTitle;
  final EagleLang lang;
  final bool isPremium;
  final VoidCallback onUnlockPremium;
  final ValueChanged<int>? onEarnEis;
  final Color? accentColor;

  const CourseMockExamBanner({
    super.key,
    required this.courseCode,
    required this.courseTitle,
    required this.lang,
    required this.isPremium,
    required this.onUnlockPremium,
    this.onEarnEis,
    this.accentColor,
  });

  void _openMock(BuildContext context, UniversalMockMode mode) {
    if (mode == UniversalMockMode.finalExam && !isPremium) {
      onUnlockPremium();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UniversalMockExamScreen(
          mode: mode,
          courseCode: courseCode,
          courseTitle: courseTitle,
          lang: lang,
          isPremium: isPremium,
          onUnlockPremium: onUnlockPremium,
          onEarnEis: onEarnEis,
          accentColor: accentColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final accent = c.adaptAccent(accentColor ?? c.accentCyan);

    return EagleGlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      accentColor: accent,
      topColor: c.isLight
          ? accent.withValues(alpha: 0.12)
          : accent.withValues(alpha: 0.16),
      bottomColor: c.isLight
          ? Colors.white.withValues(alpha: 0.85)
          : EagleGlassColors.surfaceBottom.withValues(alpha: 0.72),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.timer_outlined, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$courseCode Timed Exam Simulator',
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Real shuffled HU questions, countdown timer & trilingual Trap explanations.',
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 11.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openMock(context, UniversalMockMode.midterm),
                  icon: const Icon(Icons.play_arrow_rounded, size: 17),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Midterm Mock (FREE)',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accentSuccess,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openMock(context, UniversalMockMode.finalExam),
                  icon: Icon(
                    isPremium ? Icons.workspace_premium : Icons.lock_outline_rounded,
                    size: 16,
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      isPremium ? 'Final Exam Mock' : 'Final Mock (Pass)',
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accent,
                    side: BorderSide(color: accent.withValues(alpha: 0.65), width: 1.3),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
