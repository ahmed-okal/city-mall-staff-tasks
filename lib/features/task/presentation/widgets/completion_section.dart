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

/// Picks the one thing the staff member can act on, from the state alone, and
/// cross-fades between them so a change of state is felt rather than just seen.
class CompletionSection extends StatelessWidget {
  const CompletionSection({super.key, required this.cubit, required this.state});

  final TaskCubit cubit;
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget child, Animation<double> animation) {
        final Animation<double> scale = Tween<double>(begin: 0.97, end: 1).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: scale, child: child),
        );
      },
      child: _section(),
    );
  }

  Widget _section() {
    if (state.phase == SyncPhase.conflict) {
      return ConflictPanel(
        key: const ValueKey('section-conflict'),
        cubit: cubit,
        state: state,
      );
    }

    final TaskAssignment task = state.task;
    final CompletionDraft? pending = state.pending;

    if (state.phase == SyncPhase.synced && task.completedAt != null) {
      return SyncedCard(
        key: const ValueKey('section-synced'),
        completedAt: task.completedAt!,
      );
    }

    if (pending != null) {
      return PendingCard(
        key: const ValueKey('section-pending'),
        pending: pending,
        sending: state.phase == SyncPhase.syncing,
      );
    }

    if (task.status == TaskStatus.reassigned) {
      return ReassignedCard(
        key: const ValueKey('section-reassigned'),
        toName: task.reassignedToName,
      );
    }

    if (state.canMarkDone) {
      return MarkDoneCard(key: const ValueKey('section-open'), cubit: cubit);
    }

    return const SizedBox.shrink(key: ValueKey('section-empty'));
  }
}
