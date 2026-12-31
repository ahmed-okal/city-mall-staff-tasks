import 'package:city_mall_tasks/features/task/domain/entities/completion.dart';
import 'package:city_mall_tasks/features/task/domain/entities/task_assignment.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/task_harness.dart';

/// Backs the answer to question 5: a retry after a lost reply must not record
/// the same completion twice. The requests go through a real Dio client; only
/// the transport is the in-memory adapter.
void main() {
  test('replaying the same completion returns the first result instead of completing twice',
      () async {
    final TaskHarness harness = TaskHarness();
    final CompletionDraft draft = CompletionDraft(
      idempotencyKey: 'cmp_test_0001',
      taskId: 'TASK-2041',
      baseRevision: 3,
      staffId: 'STAFF-114',
      completedAt: harness.now,
    );

    final SyncOutcome first = await harness.repository.submitCompletion(draft);
    final SyncOutcome second = await harness.repository.submitCompletion(draft);

    expect(first, isA<SyncAccepted>());
    expect((first as SyncAccepted).duplicate, isFalse);
    expect(second, isA<SyncAccepted>());
    expect((second as SyncAccepted).duplicate, isTrue);
    expect(harness.adapter.task.status, TaskStatus.completed);
    expect(harness.adapter.task.revision, 4, reason: 'One completion, one revision bump.');
  });

  test('a completion based on an old revision is refused and changes nothing', () async {
    final TaskHarness harness = TaskHarness();
    await harness.repository.reassignInOdoo(
      taskId: 'TASK-2041',
      toStaffName: 'Mona Sabry',
      byName: 'Hany Fathy',
      at: harness.now,
    );

    final SyncOutcome outcome = await harness.repository.submitCompletion(
      CompletionDraft(
        idempotencyKey: 'cmp_test_0002',
        taskId: 'TASK-2041',
        baseRevision: 3,
        staffId: 'STAFF-114',
        completedAt: harness.now,
      ),
    );

    expect(outcome, isA<SyncConflict>());
    expect((outcome as SyncConflict).reason, ConflictReason.reassigned);
    expect(outcome.current.reassignedToName, 'Mona Sabry');
    expect(harness.adapter.task.status, TaskStatus.reassigned);
    expect(harness.adapter.task.completedAt, isNull);
  });
}
