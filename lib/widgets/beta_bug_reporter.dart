import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/access_policy.dart';
import '../services/eagle_state_controller.dart';
import 'eagle_glass.dart';

/// Lightweight 1-Tap Beta Bug Snapshot Sheet for QA testers and students.
class BetaBugReporter {
  BetaBugReporter._();

  static const List<String> issueTags = [
    'UI Overflow',
    'Wrong Exam Answer',
    'Translation Typo',
    'Missing Diagram',
    'Crash/Lag',
    'Other',
  ];

  /// Opens a diagnostic bottom sheet populated with the current context.
  static Future<void> openReportSheet(
    BuildContext context, {
    required String screenName,
    String? courseCode,
    int? chapterNumber,
    String? activeTab,
  }) async {
    final mediaQuery = MediaQuery.of(context);
    final width = mediaQuery.size.width.toInt();
    final height = mediaQuery.size.height.toInt();
    final langStr = EagleStateController.instance.langNotifier.value.name;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EagleGlassModal(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        padding: EdgeInsets.zero,
        accentColor: EagleGlassColors.cyan,
        child: _BugReportSheetContent(
          screenName: screenName,
          courseCode: courseCode,
          chapterNumber: chapterNumber,
          activeTab: activeTab,
          langStr: langStr,
          viewportStr: '${width}x$height',
        ),
      ),
    );
  }
}

class _BugReportSheetContent extends StatefulWidget {
  final String screenName;
  final String? courseCode;
  final int? chapterNumber;
  final String? activeTab;
  final String langStr;
  final String viewportStr;

  const _BugReportSheetContent({
    required this.screenName,
    required this.courseCode,
    required this.chapterNumber,
    required this.activeTab,
    required this.langStr,
    required this.viewportStr,
  });

  @override
  State<_BugReportSheetContent> createState() => _BugReportSheetContentState();
}

class _BugReportSheetContentState extends State<_BugReportSheetContent> {
  String _selectedTag = BetaBugReporter.issueTags.first;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _formatReport() {
    final note = _noteController.text.trim();
    final notePart = note.isNotEmpty ? note : 'N/A';
    return '[EAGLE BUG] v1.0.0+1 | Screen: ${widget.screenName} | Course: ${widget.courseCode ?? 'N/A'} | Ch: ${widget.chapterNumber ?? 'N/A'} | Tab: ${widget.activeTab ?? 'N/A'} | Lang: ${widget.langStr} | Viewport: ${widget.viewportStr} | Tag: $_selectedTag | Note: $notePart';
  }

  Future<void> _copyReport(BuildContext context) async {
    final report = _formatReport();
    await Clipboard.setData(ClipboardData(text: report));
    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('📋 Diagnostic report copied to clipboard!'),
          backgroundColor: const Color(0xFF0284C7),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _sendToTelegram(BuildContext context) async {
    final report = _formatReport();
    await Clipboard.setData(ClipboardData(text: report));
    final uri = Uri.parse(AccessPolicy.supportTelegramUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            '📋 Report copied! Paste it in the chat with EAGLE Support.',
          ),
          backgroundColor: const Color(0xFF0284C7),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                  ),
                  child: const Icon(
                    Icons.bug_report_rounded,
                    color: Color(0xFFF87171),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Beta QA Bug Reporter',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${widget.screenName} • ${widget.viewportStr}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white54),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Issue Category:',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BetaBugReporter.issueTags.map((tag) {
                final isSelected = tag == _selectedTag;
                return ChoiceChip(
                  label: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.black : Colors.white70,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(0xFF00F0FF),
                  backgroundColor: const Color(0xFF0F172A),
                  side: BorderSide(
                    color: isSelected
                        ? const Color(0xFF00F0FF)
                        : Colors.white24,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedTag = tag);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteController,
              maxLines: 2,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText:
                    'Short note (e.g., text overflow on Amharic option B)',
                hintStyle:
                    const TextStyle(color: Colors.white38, fontSize: 12),
                filled: true,
                fillColor: const Color(0xFF0B132B),
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF00F0FF)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _copyReport(context),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy Diagnostic Report'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _sendToTelegram(context),
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Copy & Send to EAGLE Support'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF00F0FF),
                    side: const BorderSide(
                      color: Color(0xFF00F0FF),
                      width: 1.2,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
