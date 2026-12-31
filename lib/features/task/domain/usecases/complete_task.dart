import '../../../../core/clock.dart';
import '../../../../core/id_generator.dart';
import '../entities/completion.dart';
import '../entities/task_assignment.dart';

/// Turns "the staff member marked this done" into a completion that is safe to
/// send, retry and reason about later.
class CompleteTask {
  const CompleteTask({required IdGenerator idGenerator, required Clock clock})
      : _idGenerator = idGenerator,
        _clock = clock;

  final IdGenerator _idGenerator;
  final Clock _clock;

  CompletionDraft call(TaskAssignment task, {String? note}) {
    return CompletionDraft(
      idempotencyKey: _idGenerator.next('cmp'),
      taskId: task.id,
      baseRevision: task.revision,
      staffId: task.assigneeId,
      completedAt: _clock(),
      note: note,
    );
  }
}
