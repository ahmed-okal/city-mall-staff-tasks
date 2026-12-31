import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// One line of the conflict ledger: what each side holds, set like a record.
class ConflictFact extends StatelessWidget {
  const ConflictFact({
    super.key,
    required this.label,
    required this.value,
    this.emphasised = false,
  });

  final String label;
  final String value;

  /// The server's line is the one that wins, so it is the one that is bright.
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 104,
            child: Text(
              label.toUpperCase(),
              style: Type.label.copyWith(color: Signal.onNightMuted, fontSize: 9.5),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Type.title.copyWith(
                fontSize: 14,
                color: emphasised ? Signal.onNight : Signal.onNightMuted,
                fontWeight: emphasised ? FontWeight.w700 : FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
