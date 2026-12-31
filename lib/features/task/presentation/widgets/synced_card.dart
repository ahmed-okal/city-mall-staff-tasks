import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../../../core/palette.dart';
import 'section_card.dart';

/// The end of the happy path: the server took the completion.
class SyncedCard extends StatelessWidget {
  const SyncedCard({super.key, required this.completedAt});

  final DateTime completedAt;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return SectionCard(
      color: Palette.doneSurface,
      borderColor: Palette.doneSurface,
      child: Row(
        children: <Widget>[
          const Icon(Icons.check_circle, color: Palette.doneInk, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Completed at ${formatClockTime(completedAt)}. Accepted by Odoo.',
              style: text.bodyMedium?.copyWith(color: Palette.doneInk, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
