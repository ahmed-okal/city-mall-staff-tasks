import 'package:flutter/material.dart';

import '../../../../core/palette.dart';
import '../state/task_cubit.dart';

/// The one primary action when the task is still open: a tall, confident
/// vermilion bar. It works with no connection, which is the point.
class MarkDoneCard extends StatelessWidget {
  const MarkDoneCard({super.key, required this.cubit});

  final TaskCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton(
          key: const ValueKey('mark-done'),
          onPressed: () => cubit.markDone(),
          style: FilledButton.styleFrom(
            backgroundColor: Signal.accent,
            foregroundColor: Signal.onAccent,
            minimumSize: const Size.fromHeight(58),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Metrics.control),
            ),
            textStyle: Type.title.copyWith(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          child: const Text('Mark as done'),
        ),
        const SizedBox(height: 10),
        Text(
          'Works offline. Saved here first, sent to Odoo after.',
          textAlign: TextAlign.center,
          style: Type.small.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
