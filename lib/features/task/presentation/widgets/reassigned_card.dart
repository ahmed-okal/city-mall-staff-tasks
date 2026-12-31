import 'package:flutter/material.dart';

import '../../../../core/palette.dart';
import 'section_card.dart';

/// After the staff member has accepted the server's version: the task is no
/// longer theirs, and the screen says so plainly instead of offering a button
/// that cannot work.
class ReassignedCard extends StatelessWidget {
  const ReassignedCard({super.key, required this.toName});

  final String? toName;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return SectionCard(
      color: Palette.background,
      child: Row(
        children: <Widget>[
          const Icon(Icons.person_off_outlined, size: 20, color: Palette.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'This task belongs to ${toName ?? 'another staff member'} now. '
              'It cannot be completed from this device.',
              style: text.bodyMedium?.copyWith(color: Palette.inkMuted, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
