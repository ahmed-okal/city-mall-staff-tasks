import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// The state header: the anchor of the screen. A tinted full-width panel with a
/// large state glyph, a small-caps state word and one short line, so the answer
/// to "where is my change" is readable from a metre away.
class StatusMessage extends StatelessWidget {
  const StatusMessage({
    super.key,
    required this.icon,
    required this.label,
    required this.message,
    required this.surface,
    required this.ink,
    this.showProgress = false,
  });

  final IconData icon;
  final String label;
  final String message;
  final Color surface;
  final Color ink;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label. $message',
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(Metrics.panel),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: ink.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label.toUpperCase(),
                    style: Type.label.copyWith(color: ink.withValues(alpha: 0.75)),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    message,
                    style: Type.title.copyWith(color: ink, height: 1.3),
                  ),
                  if (showProgress) ...<Widget>[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        color: ink,
                        backgroundColor: ink.withValues(alpha: 0.14),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The quiet tone used for the neutral states (online, offline, resolved).
abstract final class QuietTone {
  static const Color surface = Paper.sunken;
  static const Color ink = InkRamp.soft;
}
