import 'package:city_mall_tasks/features/task/data/datasources/sample_task.dart';
import 'package:city_mall_tasks/features/task/domain/entities/completion.dart';
import 'package:city_mall_tasks/features/task/domain/entities/task_assignment.dart';
import 'package:city_mall_tasks/features/task/domain/usecases/keep_completion_as_note.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_task_repository.dart';

/// KeepCompletionAsNote is the next step after a conflict: the completion
/// cannot be applied, but the work still reaches the manager as a note.
void main() {
  final DateTime now = DateTime(2026, 12, 31, 10, 40);

  test('posts a note that carries the time, the task and the revision', () async {
    final TaskAssignment task = sampleTask(now: now);
    final TaskAssignment serverTask = task.copyWith(
      status: TaskStatus.reassigned,
      revision: 4,
      reassignedToName: 'Mona Sabry',
    );
    final FakeTaskRepository repository = FakeTaskRepository(task: task);

    await KeepCompletionAsNote(repository)(
      serverTask: serverTask,
      pending: CompletionDraft(
        idempotencyKey: 'cmp_unit_2',
        taskId: 'TASK-2041',
        baseRevision: 3,
        staffId: 'STAFF-114',
        completedAt: DateTime(2026, 12, 31, 10, 42),
        note: 'lid is cracked',
      ),
    );

    expect(repository.notes, hasLength(1));
    final Map<String, String> note = repository.notes.single;
    expect(note['taskId'], 'TASK-2041');
    expect(note['staffId'], 'STAFF-114');
    expect(note['body'], contains('10:42'));
    expect(note['body'], contains('TASK-2041'));
    expect(note['body'], contains('revision 3'));
    expect(note['body'], contains('lid is cracked'));
    expect(note['body'], contains('could not be applied'));
  });

  test('still posts a usable note when there is no draft left', () async {
    final TaskAssignment task = sampleTask(now: now);
    final FakeTaskRepository repository = FakeTaskRepository(task: task);

    await KeepCompletionAsNote(repository)(serverTask: task, pending: null);

    expect(repository.notes.single['body'], contains('an unknown time'));
    expect(repository.notes.single['body'], isNot(contains('Note:')));
  });
}
