import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../../../core/palette.dart';
import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';
import '../state/task_cubit.dart';
import '../state/task_state.dart';
import 'conflict_fact.dart';

/// The showpiece. When Odoo refuses the completion, the screen inverts: dark
/// paper, warm text, the two versions set against each other like a ledger, and
/// two clear ways forward. This is the moment a staff member is most likely to
/// feel lost, so it gets the most design attention, not the least.
class ConflictPanel extends StatelessWidget {
  const ConflictPanel({super.key, required this.cubit, required this.state});

  final TaskCubit cubit;
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    final TaskAssignment? server = state.conflictTask;
    if (server == null) {
      return const SizedBox.shrink();
    }

    final String to = server.reassignedToName ?? 'another staff member';
    final String by = server.reassignedByName ?? 'A manager';
    final String at = server.reassignedAt == null
        ? ''
        : ' at ${formatClockTime(server.reassignedAt!)}';
    final int baseRevision = state.pending?.baseRevision ?? server.revision - 1;

    final String story = switch (state.conflictReason) {
      ConflictReason.reassigned =>
        '$by moved this task to $to$at, while your completion was waiting here. '
            'Odoo kept the move.',
      ConflictReason.alreadyCompleted =>
        'Someone completed this task on another device first. Odoo kept theirs.',
      ConflictReason.staleRevision =>
        'The task changed in Odoo after you marked it done. Odoo kept its version.',
      null => 'Odoo refused the completion.',
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      decoration: BoxDecoration(
        color: Signal.night,
        borderRadius: BorderRadius.circular(Metrics.panel),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x33000000), blurRadius: 30, offset: Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Signal.accent.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.call_split_rounded, size: 18, color: Signal.accent),
              ),
              const SizedBox(width: 12),
              Text(
                'CONFLICT',
                style: Type.label.copyWith(color: Signal.accent, letterSpacing: 1.8),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'This task moved.',
            style: Type.display.copyWith(color: Signal.onNight, fontSize: 26),
          ),
          const SizedBox(height: 8),
          Text(
            story,
            style: Type.body.copyWith(color: Signal.onNightMuted, fontSize: 13.5, height: 1.5),
          ),
          const SizedBox(height: 6),
          Divider(height: 26, color: Signal.onNight.withValues(alpha: 0.12)),
          ConflictFact(
            label: 'Odoo now',
            value: '${server.status.label} to $to\nRevision ${server.revision}',
            emphasised: true,
          ),
          Divider(height: 1, color: Signal.onNight.withValues(alpha: 0.12)),
          ConflictFact(
            label: 'Your device',
            value: 'Completed ${formatClockTime(state.pending?.completedAt ?? server.reassignedAt ?? DateTime.now())}\n'
                'Revision $baseRevision',
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const ValueKey('conflict-keep-note'),
              onPressed: state.isBusy ? null : () => cubit.keepWorkAsNote(),
              style: FilledButton.styleFrom(
                backgroundColor: Signal.accent,
                foregroundColor: Signal.onAccent,
                disabledBackgroundColor: Signal.accent.withValues(alpha: 0.4),
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Metrics.control),
                ),
                textStyle: Type.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              child: const Text('Send my completion as a note'),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              key: const ValueKey('conflict-discard'),
              onPressed: state.isBusy ? null : cubit.discardLocalChange,
              style: TextButton.styleFrom(
                foregroundColor: Signal.onNight,
                minimumSize: const Size.fromHeight(48),
                textStyle: Type.title.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              child: const Text('Discard my change'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'A note shows the manager the work without claiming the task. '
            'Discarding sends nothing.',
            style: Type.small.copyWith(color: Signal.onNightMuted.withValues(alpha: 0.9), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
