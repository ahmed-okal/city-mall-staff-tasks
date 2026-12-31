import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// One line of the session trail: a tick mark, then what happened.
class ActivityLine extends StatelessWidget {
  const ActivityLine({super.key, required this.text, required this.isLatest});

  final String text;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: isLatest ? Signal.accent : InkRamp.hairline,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Type.small.copyWith(
                color: isLatest ? InkRamp.base : InkRamp.muted,
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
