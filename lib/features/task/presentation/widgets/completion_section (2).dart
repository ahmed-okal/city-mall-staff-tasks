import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';
import '../state/task_cubit.dart';
import '../state/task_state.dart';
import 'section_card.dart';

/// Everything below the assignment that concerns the staff member's own
/// change: the button, the queued change, the conflict, or the result.
class CompletionSection extends StatelessWidget {
  const CompletionSection({super.key, required this.cubit, required this.state});

  final TaskCubit cubit;
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    if (state.phase == SyncPhase.conflict) {
      return ConflictPanel(cubit: cubit, state: state);
    }

    final ThemeData theme = Theme.of(context);
    final TaskAssignment task = state.task;
    final CompletionDraft? pending = state.pending;

    if (state.phase == SyncPhase.synced && task.completedAt != null) {
      return SectionCard(
        color: Tones.doneBackground,
        child: Row(
          children: <Widget>[
            const Icon(Icons.check_circle, color: Tones.doneForeground),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Completed at ${formatClockTime(task.completedAt!)}. Accepted by Odoo.',
                style: theme.textTheme.bodyMedium?.copyWith(color: Tones.doneForeground),
              ),
            ),
          ],
        ),
      );
    }

    if (pending != null) {
      return _PendingCard(pending: pending, sending: state.phase == SyncPhase.syncing);
    }

    if (task.status == TaskStatus.reassigned) {
      return SectionCard(
        color: theme.colorScheme.surfaceContainerHighest,
        child: Row(
          children: <Widget>[
            Icon(Icons.person_off_outlined, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'This task belongs to ${task.reassignedToName ?? 'another staff member'} now. '
                'It cannot be completed from this device.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }

    if (state.canMarkDone) {
      return SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            FilledButton.icon(
              key: const ValueKey('mark-done'),
              onPressed: () => cubit.markDone(),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Mark as done'),
            ),
            const SizedBox(height: 8),
            Text(
              'Works with no connection: the change is saved on this device first, '
              'then sent to Odoo.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.pending, required this.sending});

  final CompletionDraft pending;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String reference = pending.idempotencyKey.length > 14
        ? pending.idempotencyKey.substring(0, 14)
        : pending.idempotencyKey;

    return SectionCard(
      color: Tones.waitingBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                sending ? Icons.cloud_upload_outlined : Icons.schedule_send_outlined,
                color: Tones.waitingForeground,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                sending ? 'Sending…' : 'Waiting to sync',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Tones.waitingForeground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Marked done at ${formatClockTime(pending.completedAt)} on this device.',
            style: theme.textTheme.bodyMedium?.copyWith(color: Tones.waitingForeground),
          ),
          const SizedBox(height: 4),
          Text(
            'Based on revision ${pending.baseRevision} · ref $reference…',
            style: theme.textTheme.bodySmall?.copyWith(color: Tones.waitingForeground),
          ),
          const SizedBox(height: 8),
          Text(
            'If the connection drops mid-send, the app retries with the same '
            'reference, so Odoo cannot record the work twice.',
            style: theme.textTheme.bodySmall?.copyWith(color: Tones.waitingForeground),
          ),
        ],
      ),
    );
  }
}

/// Shown when Odoo refused the completion. Explains what changed on the server
/// and offers the two sensible next steps.
class ConflictPanel extends StatelessWidget {
  const ConflictPanel({super.key, required this.cubit, required this.state});

  final TaskCubit cubit;
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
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
      color: colors.errorContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'What happened',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.onErrorContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            explanation,
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.onErrorContainer),
          ),
          const SizedBox(height: 12),
          _Fact(
            label: 'Odoo now',
            value: '${server.status.label} to $to · revision ${server.revision}',
            foreground: colors.onErrorContainer,
          ),
          const SizedBox(height: 4),
          _Fact(
            label: 'Your change',
            value: 'based on revision ${state.pending?.baseRevision ?? server.revision - 1}',
            foreground: colors.onErrorContainer,
          ),
          const SizedBox(height: 16),
          Text(
            'What you can do',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.onErrorContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const ValueKey('conflict-keep-note'),
            onPressed: state.isBusy ? null : () => cubit.keepWorkAsNote(),
            icon: const Icon(Icons.note_add_outlined),
            label: const Text('Send my completion as a note'),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const ValueKey('conflict-discard'),
            onPressed: state.isBusy ? null : cubit.discardLocalChange,
            child: const Text('Discard my change'),
          ),
          const SizedBox(height: 4),
          Text(
            'A note keeps the work visible to the manager without claiming the task '
            'was done by you. Discarding sends nothing.',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onErrorContainer),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, required this.foreground});

  final String label;
  final String value;
  final Color foreground;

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
            style: text.bodySmall?.copyWith(
              color: foreground.withValues(alpha: 0.75),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: text.bodySmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
