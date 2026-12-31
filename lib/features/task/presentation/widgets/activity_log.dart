import 'package:flutter/material.dart';

import 'activity_line.dart';
import '../../../../core/palette.dart';
import 'section_card.dart';

/// A short trail of what the app did, so a reviewer can follow the state
/// machine without opening the debugger.
class ActivityLog extends StatelessWidget {
  const ActivityLog({super.key, required this.activity});

  final List<String> activity;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<String> lines = activity.reversed.take(5).toList();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'ACTIVITY',
            style: text.labelSmall?.copyWith(
              color: Palette.inkMuted,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < lines.length; i++)
            ActivityLine(text: lines[i], isLatest: i == 0),
        ],
      ),
    );
  }
}
