import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// One line of the session trail.
class ActivityLine extends StatelessWidget {
  const ActivityLine({super.key, required this.text, required this.isLatest});

  final String text;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    final TextTheme theme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: isLatest ? Palette.accent : Palette.border,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.bodySmall?.copyWith(
                color: isLatest ? Palette.ink : Palette.inkMuted,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
