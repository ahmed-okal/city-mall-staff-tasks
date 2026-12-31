import 'package:city_mall_tasks/core/id_generator.dart';
import 'package:city_mall_tasks/features/task/data/datasources/sample_task.dart';
import 'package:city_mall_tasks/features/task/domain/entities/completion.dart';
import 'package:city_mall_tasks/features/task/domain/entities/task_assignment.dart';
import 'package:city_mall_tasks/features/task/domain/usecases/complete_task.dart';
import 'package:flutter_test/flutter_test.dart';

/// CompleteTask turns a tap into a completion that is safe to retry.
void main() {
  final DateTime now = DateTime(2026, 12, 31, 10, 40);

  CompleteTask newUseCase() => CompleteTask(
        idGenerator: RandomIdGenerator(clock: () => now),
        clock: () => now,
      );

  test('builds a draft from the assignment it was given', () {
    final TaskAssignment task = sampleTask(now: now);

    final CompletionDraft draft = newUseCase()(task, note: 'bins cleared, lid cracked');

    expect(draft.taskId, 'TASK-2041');
    expect(draft.baseRevision, task.revision);
    expect(draft.staffId, task.assigneeId);
    expect(draft.completedAt, now);
    expect(draft.note, 'bins cleared, lid cracked');
    expect(draft.idempotencyKey, startsWith('cmp_'));
  });

  test('carries the revision the device was looking at, not a fresh one', () {
    final TaskAssignment task = sampleTask(now: now).copyWith(revision: 9);

    expect(newUseCase()(task).baseRevision, 9);
  });

  test('gives every completion its own idempotency key', () {
    final CompleteTask useCase = newUseCase();
    final TaskAssignment task = sampleTask(now: now);

    final CompletionDraft first = useCase(task);
    final CompletionDraft second = useCase(task);

    expect(first.idempotencyKey, isNot(second.idempotencyKey));
    expect(first.note, isNull);
  });
}
