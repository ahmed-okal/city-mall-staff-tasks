import 'package:city_mall_tasks/features/task/data/datasources/fake_odoo_api.dart';
import 'package:city_mall_tasks/features/task/data/datasources/sample_task.dart';
import 'package:city_mall_tasks/features/task/domain/entities/completion.dart';
import 'package:city_mall_tasks/features/task/domain/entities/task_assignment.dart';
import 'package:flutter_test/flutter_test.dart';

/// Backs the answer to question 5: a retry after a lost reply must not record
/// the same completion twice.
void main() {
  final DateTime now = DateTime(2026, 12, 31, 10, 40);

  FakeOdooApi newApi() => FakeOdooApi(
        seedTask: sampleTask(now: now),
        latency: Duration.zero,
        clock: () => now,
      );

  test('replaying the same completion returns the first result instead of completing twice',
      () async {
    final FakeOdooApi api = newApi();
    final CompletionDraft draft = CompletionDraft(
      idempotencyKey: 'cmp_test_0001',
      taskId: 'TASK-2041',
      baseRevision: 3,
      staffId: 'STAFF-114',
      completedAt: now,
    );

    final SyncOutcome first = await api.submitCompletion(draft);
    final SyncOutcome second = await api.submitCompletion(draft);

    expect(first, isA<SyncAccepted>());
    expect((first as SyncAccepted).duplicate, isFalse);
    expect(second, isA<SyncAccepted>());
    expect((second as SyncAccepted).duplicate, isTrue);
    expect(api.task.status, TaskStatus.completed);
    expect(api.task.revision, 4, reason: 'One completion, one revision bump.');
  });

  test('a completion based on an old revision is refused and changes nothing', () async {
    final FakeOdooApi api = newApi();
    api.managerReassigns(toStaffName: 'Mona Sabry', byName: 'Hany Fathy', at: now);

    final SyncOutcome outcome = await api.submitCompletion(
      CompletionDraft(
        idempotencyKey: 'cmp_test_0002',
        taskId: 'TASK-2041',
        baseRevision: 3,
        staffId: 'STAFF-114',
        completedAt: now,
      ),
    );

    expect(outcome, isA<SyncConflict>());
    expect((outcome as SyncConflict).reason, ConflictReason.reassigned);
    expect(outcome.current.reassignedToName, 'Mona Sabry');
    expect(api.task.status, TaskStatus.reassigned);
    expect(api.task.completedAt, isNull);
  });
}
