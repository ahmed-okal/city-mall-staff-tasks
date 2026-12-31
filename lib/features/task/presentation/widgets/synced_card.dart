import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../../../core/palette.dart';
import 'section_card.dart';

/// The end of the happy path: Odoo took the completion.
class SyncedCard extends StatelessWidget {
  const SyncedCard({super.key, required this.completedAt});

  final DateTime completedAt;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      color: Signal.doneSurface,
      borderColor: Signal.doneSurface,
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Signal.doneInk.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, size: 22, color: Signal.doneInk),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Accepted by Odoo',
                  style: Type.title.copyWith(color: Signal.doneInk),
                ),
                const SizedBox(height: 2),
                Text(
                  'Completed at ${formatClockTime(completedAt)}. The task is closed.',
                  style: Type.small.copyWith(color: Signal.doneInk.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
