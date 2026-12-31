import 'package:city_mall_tasks/features/task/domain/entities/completion.dart';
import 'package:city_mall_tasks/features/task/domain/entities/task_assignment.dart';
import 'package:city_mall_tasks/features/task/presentation/state/task_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/task_harness.dart';

/// The Cubit's state machine, driven directly: no widgets, no network.
void main() {
  test('starts offline with nothing queued', () {
    final TaskHarness harness = TaskHarness();

    expect(harness.cubit.state.isOnline, isFalse);
    expect(harness.cubit.state.phase, SyncPhase.idle);
    expect(harness.cubit.state.pending, isNull);
    expect(harness.cubit.state.canMarkDone, isTrue);
  });

  test('marking done offline queues the change and stops there', () async {
    final TaskHarness harness = TaskHarness();

    await harness.cubit.markDone();

    expect(harness.cubit.state.phase, SyncPhase.queued);
    expect(harness.cubit.state.pending, isNotNull);
    expect(harness.cubit.state.pending!.baseRevision, 3);
    expect(harness.cubit.state.canMarkDone, isFalse);
    expect(harness.adapter.task.status, TaskStatus.assigned,
        reason: 'Nothing reached the server while offline.');
  });

  test('coming back online walks queued, syncing, synced', () async {
    final TaskHarness harness = TaskHarness();
    final List<SyncPhase> phases = <SyncPhase>[];
    harness.cubit.stream.listen((TaskState state) => phases.add(state.phase));

    await harness.cubit.markDone();
    await harness.cubit.goOnline();
    await Future<void>.delayed(Duration.zero);

    expect(phases, containsAllInOrder(<SyncPhase>[
      SyncPhase.syncing,
      SyncPhase.synced,
    ]));
    expect(harness.cubit.state.phase, SyncPhase.synced);
    expect(harness.cubit.state.pending, isNull);
    expect(harness.adapter.task.status, TaskStatus.completed);
  });

  test('a reassignment in Odoo turns the next sync into a conflict', () async {
    final TaskHarness harness = TaskHarness();

    await harness.cubit.markDone();
    await harness.cubit.managerReassignsInOdoo();
    expect(harness.cubit.state.phase, SyncPhase.queued,
        reason: 'The device does not know yet.');

    await harness.cubit.goOnline();

    expect(harness.cubit.state.phase, SyncPhase.conflict);
    expect(harness.cubit.state.conflictReason, ConflictReason.reassigned);
    expect(harness.cubit.state.conflictTask!.reassignedToName, 'Mona Sabry');
    expect(harness.cubit.state.pending, isNotNull,
        reason: 'The unsynced change is still held.');
    expect(harness.adapter.task.completedAt, isNull);
  });

  test('keeping the work as a note resolves the conflict and moves to the server version', () async {
    final TaskHarness harness = TaskHarness();
    await harness.cubit.markDone();
    await harness.cubit.managerReassignsInOdoo();
    await harness.cubit.goOnline();

    await harness.cubit.keepWorkAsNote();

    expect(harness.cubit.state.phase, SyncPhase.idle);
    expect(harness.cubit.state.pending, isNull);
    expect(harness.cubit.state.conflictTask, isNull);
    expect(harness.cubit.state.resolutionNotice, contains('Mona Sabry'));
    expect(harness.cubit.state.task.status, TaskStatus.reassigned);
    expect(harness.adapter.notes, hasLength(1));
  });

  test('discarding the change sends nothing and takes the server version', () async {
    final TaskHarness harness = TaskHarness();
    await harness.cubit.markDone();
    await harness.cubit.managerReassignsInOdoo();
    await harness.cubit.goOnline();

    harness.cubit.discardLocalChange();

    expect(harness.cubit.state.phase, SyncPhase.idle);
    expect(harness.cubit.state.pending, isNull);
    expect(harness.cubit.state.task.status, TaskStatus.reassigned);
    expect(harness.adapter.notes, isEmpty);
  });

  test('marking done twice does not queue two completions', () async {
    final TaskHarness harness = TaskHarness();

    await harness.cubit.markDone();
    final String firstKey = harness.cubit.state.pending!.idempotencyKey;
    await harness.cubit.markDone();

    expect(harness.cubit.state.pending!.idempotencyKey, firstKey);
  });
}
