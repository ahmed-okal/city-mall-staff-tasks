import 'package:city_mall_tasks/features/task/data/datasources/sample_task.dart';
import 'package:city_mall_tasks/features/task/domain/entities/completion.dart';
import 'package:city_mall_tasks/features/task/domain/entities/task_assignment.dart';
import 'package:city_mall_tasks/features/task/domain/usecases/sync_completion.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_task_repository.dart';

/// SyncCompletion hands the draft to the repository and reports what came back,
/// without deciding anything itself.
void main() {
  final DateTime now = DateTime(2026, 12, 31, 10, 40);

  CompletionDraft newDraft() => CompletionDraft(
        idempotencyKey: 'cmp_unit_1',
        taskId: 'TASK-2041',
        baseRevision: 3,
        staffId: 'STAFF-114',
        completedAt: now,
      );

  test('passes the draft through and returns the accepted outcome', () async {
    final TaskAssignment task = sampleTask(now: now);
    final FakeTaskRepository repository = FakeTaskRepository(task: task);
    final SyncCompletion useCase = SyncCompletion(repository);

    final SyncOutcome outcome = await useCase(newDraft());

    expect(repository.submitted, hasLength(1));
    expect(repository.submitted.single.idempotencyKey, 'cmp_unit_1');
    expect(outcome, isA<SyncAccepted>());
    expect((outcome as SyncAccepted).task.status, TaskStatus.assigned);
  });

  test('returns a conflict unchanged instead of throwing', () async {
    final TaskAssignment task = sampleTask(now: now);
    final TaskAssignment reassigned = task.copyWith(
      status: TaskStatus.reassigned,
      revision: 4,
      reassignedToName: 'Mona Sabry',
    );
    final FakeTaskRepository repository = FakeTaskRepository(
      task: task,
      outcome: SyncConflict(current: reassigned, reason: ConflictReason.reassigned),
    );

    final SyncOutcome outcome = await SyncCompletion(repository)(newDraft());

    expect(outcome, isA<SyncConflict>());
    final SyncConflict conflict = outcome as SyncConflict;
    expect(conflict.reason, ConflictReason.reassigned);
    expect(conflict.current.revision, 4);
    expect(conflict.current.reassignedToName, 'Mona Sabry');
  });
}
