import 'package:flutter/material.dart';

import '../../../../core/palette.dart';
import 'activity_line.dart';
import 'section_card.dart';

/// A short trail of what the app did, so a reviewer can follow the state
/// machine without opening the debugger.
class ActivityLog extends StatelessWidget {
  const ActivityLog({super.key, required this.activity});

  final List<String> activity;

  @override
  Widget build(BuildContext context) {
    final List<String> lines = activity.reversed.take(5).toList();

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('SESSION', style: Type.label),
          const SizedBox(height: 6),
          for (int i = 0; i < lines.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, color: InkRamp.hairline),
            ActivityLine(text: lines[i], isLatest: i == 0),
          ],
        ],
      ),
    );
  }
}
