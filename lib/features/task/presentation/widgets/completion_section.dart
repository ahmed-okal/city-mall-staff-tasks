import 'package:flutter/material.dart';

import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';
import '../state/task_cubit.dart';
import '../state/task_state.dart';
import 'conflict_panel.dart';
import 'mark_done_card.dart';
import 'pending_card.dart';
import 'reassigned_card.dart';
import 'synced_card.dart';

/// Picks the one thing the staff member can act on, from the state alone: the
/// button, the queued change, the result, or the conflict.
class CompletionSection extends StatelessWidget {
  const CompletionSection({super.key, required this.cubit, required this.state});

  final TaskCubit cubit;
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    if (state.phase == SyncPhase.conflict) {
      return ConflictPanel(cubit: cubit, state: state);
    }

    final TaskAssignment task = state.task;
    final CompletionDraft? pending = state.pending;

    if (state.phase == SyncPhase.synced && task.completedAt != null) {
      return SyncedCard(completedAt: task.completedAt!);
    }

    if (pending != null) {
      return PendingCard(pending: pending, sending: state.phase == SyncPhase.syncing);
    }

    if (task.status == TaskStatus.reassigned) {
      return ReassignedCard(toName: task.reassignedToName);
    }

    if (state.canMarkDone) {
      return MarkDoneCard(cubit: cubit);
    }

    return const SizedBox.shrink();
  }
}
