import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';
import '../state/task_cubit.dart';
import '../state/task_state.dart';
import 'conflict_fact.dart';
import '../../../../core/palette.dart';
import 'section_card.dart';

/// Shown when Odoo refused the completion. Says what changed on the server, how
/// far apart the two versions are, and gives two ways forward.
class ConflictPanel extends StatelessWidget {
  const ConflictPanel({super.key, required this.cubit, required this.state});

  final TaskCubit cubit;
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final TaskAssignment? server = state.conflictTask;
    if (server == null) {
      return const SizedBox.shrink();
    }

    final String to = server.reassignedToName ?? 'another staff member';
    final String by = server.reassignedByName ?? 'A manager';
    final String at = server.reassignedAt == null
        ? ''
        : ' at ${formatClockTime(server.reassignedAt!)}';

    final String explanation = switch (state.conflictReason) {
      ConflictReason.reassigned => '$by reassigned this task to $to$at, while your '
          'completion was waiting on this device. Odoo kept the reassignment and did '
          'not record your completion.',
      ConflictReason.alreadyCompleted => 'This task was completed on another device '
          'before your change reached Odoo, so Odoo kept the first completion.',
      ConflictReason.staleRevision => 'The task changed in Odoo after you marked it '
          'done. Odoo is on revision ${server.revision}; your change was based on an '
          'older one.',
      null => 'Odoo refused the completion.',
    };

    return SectionCard(
      color: Palette.conflictSurface,
      borderColor: Palette.conflictSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'What happened',
            style: text.titleSmall?.copyWith(
              color: Palette.conflictInk,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Gaps.sm),
          Text(
            explanation,
            style: text.bodyMedium?.copyWith(color: Palette.conflictInk, height: 1.45),
          ),
          const SizedBox(height: Gaps.lg),
          ConflictFact(
            label: 'Odoo now',
            value: '${server.status.label} to $to · revision ${server.revision}',
          ),
          const SizedBox(height: 6),
          ConflictFact(
            label: 'Your change',
            value: 'based on revision ${state.pending?.baseRevision ?? server.revision - 1}',
          ),
          const SizedBox(height: Gaps.lg),
          FilledButton(
            key: const ValueKey('conflict-keep-note'),
            onPressed: state.isBusy ? null : () => cubit.keepWorkAsNote(),
            style: FilledButton.styleFrom(
              backgroundColor: Palette.conflictInk,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            child: const Text('Send my completion as a note'),
          ),
          const SizedBox(height: Gaps.sm),
          TextButton(
            key: const ValueKey('conflict-discard'),
            onPressed: state.isBusy ? null : cubit.discardLocalChange,
            style: TextButton.styleFrom(
              foregroundColor: Palette.conflictInk,
              minimumSize: const Size.fromHeight(44),
            ),
            child: const Text('Discard my change'),
          ),
          const SizedBox(height: Gaps.xs),
          Text(
            'A note keeps the work visible to the manager without claiming the task '
            'was done by you. Discarding sends nothing.',
            style: text.bodySmall?.copyWith(
              color: Palette.conflictInk.withValues(alpha: 0.85),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
