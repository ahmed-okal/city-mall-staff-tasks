import 'package:flutter/material.dart';

import '../state/task_cubit.dart';
import '../../../../core/palette.dart';
import 'section_card.dart';

/// The one primary action on the screen when the task is still open. It works
/// with no connection, which is the point.
class MarkDoneCard extends StatelessWidget {
  const MarkDoneCard({super.key, required this.cubit});

  final TaskCubit cubit;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          FilledButton(
            key: const ValueKey('mark-done'),
            onPressed: () => cubit.markDone(),
            style: FilledButton.styleFrom(
              backgroundColor: Palette.accent,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            child: const Text('Mark as done'),
          ),
          const SizedBox(height: Gaps.md),
          Text(
            'Works offline. The change is saved on this device, then sent to Odoo.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: Palette.inkMuted),
          ),
        ],
      ),
    );
  }
}
