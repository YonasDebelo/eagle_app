import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/access_policy.dart';
import '../theme/eagle_theme.dart';
import 'eagle_glass.dart';

/// Reusable Community & Video Hub Card.
///
/// Directs freshmen to the official Haramaya Telegram Channel (videos, PDFs)
/// and Telegram Discussion Group.
class TelegramCommunityCard extends StatelessWidget {
  final EdgeInsetsGeometry? margin;

  const TelegramCommunityCard({super.key, this.margin});

  Future<void> _launchOrCopy(
    BuildContext context,
    String urlString,
    String label,
  ) async {
    final uri = Uri.parse(urlString);
    bool launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }

    if (!launched && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      await Clipboard.setData(ClipboardData(text: urlString));
      messenger.showSnackBar(
        SnackBar(
          content: Text('$label link copied to clipboard: $urlString'),
          backgroundColor: const Color(0xFF14183E),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFF00F0FF), width: 1.0),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    return EagleGlassCard(
      margin: margin ?? const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      accentColor: c.accentCyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accentCyan.withValues(alpha: 0.16),
                  border: Border.all(
                    color: c.accentCyan.withValues(alpha: 0.6),
                    width: 1.2,
                  ),
                ),
                child: Icon(
                  Icons.send_rounded,
                  color: c.accentCyan,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Join EAGLE Haramaya',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Smart Study Videos, PDFs & Peer Network',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: c.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                onPressed: () => _launchOrCopy(
                  context,
                  AccessPolicy.publicTelegramChannelUrl,
                  'Telegram Channel',
                ),
                icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                label: const Text(
                  'Study Videos & PDFs (Channel)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _launchOrCopy(
                  context,
                  AccessPolicy.publicTelegramGroupUrl,
                  'Discussion Group',
                ),
                icon: const Icon(Icons.forum_outlined, size: 18),
                label: const Text(
                  'Ask Questions & Network (Group)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.accentCyan,
                  side: BorderSide(
                    color: c.accentCyan,
                    width: 1.2,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
