import 'package:flutter/material.dart';

import '../../../../core/palette.dart';
import 'section_card.dart';

/// After the staff member has accepted the server's version: the task is not
/// theirs any more, and the screen says so instead of offering a dead button.
class ReassignedCard extends StatelessWidget {
  const ReassignedCard({super.key, required this.toName});

  final String? toName;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      color: Paper.sunken,
      borderColor: Paper.sunken,
      child: Row(
        children: <Widget>[
          const Icon(Icons.person_off_outlined, size: 20, color: InkRamp.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'This task belongs to ${toName ?? 'another staff member'} now. '
              'It cannot be completed from this device.',
              style: Type.body.copyWith(color: InkRamp.soft, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}
