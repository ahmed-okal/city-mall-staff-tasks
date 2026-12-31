import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// The tinted strip at the top of the screen: an icon, a short title and one
/// sentence. Every state of the screen reuses it, so the eye always knows where
/// to look first.
class StatusMessage extends StatelessWidget {
  const StatusMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.surface,
    required this.ink,
    this.showProgress = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color surface;
  final Color ink;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 18, color: ink),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: text.titleSmall?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: text.bodySmall?.copyWith(color: ink, height: 1.4),
                ),
                if (showProgress) ...<Widget>[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      color: ink,
                      backgroundColor: ink.withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared ink and surface for the two quiet, non-alerting states.
class QuietTone {
  const QuietTone._();

  static const Color surface = Palette.demoSurface;
  static const Color ink = Palette.inkMuted;
}
