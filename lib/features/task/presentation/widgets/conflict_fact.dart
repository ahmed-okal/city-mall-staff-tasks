import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// One line of the conflict comparison: what the server holds next to what the
/// device was working from.
class ConflictFact extends StatelessWidget {
  const ConflictFact({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: text.labelSmall?.copyWith(
              color: Palette.conflictInk.withValues(alpha: 0.75),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: text.bodySmall?.copyWith(
              color: Palette.conflictInk,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
