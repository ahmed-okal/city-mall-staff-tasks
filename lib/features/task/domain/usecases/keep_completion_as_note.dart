import '../../../../core/formatters.dart';
import '../entities/completion.dart';
import '../entities/task_assignment.dart';
import '../repositories/task_repository.dart';

/// The next step after a conflict: the completion cannot be applied, but the
/// work that was done should still reach the manager.
class KeepCompletionAsNote {
  const KeepCompletionAsNote(this._repository);

  final TaskRepository _repository;

  Future<void> call({
    required TaskAssignment serverTask,
    required CompletionDraft? pending,
  }) {
    final String at = pending == null
        ? 'an unknown time'
        : formatClockTime(pending.completedAt);
    final String body = <String>[
      'Task reported complete from the staff app at $at for assignment '
          '${serverTask.id} (based on revision ${pending?.baseRevision}).',
      if (pending?.note != null && pending!.note!.isNotEmpty) 'Note: ${pending.note}',
      'The completion could not be applied because the task was reassigned.',
    ].join('\n');

    return _repository.addNote(
      taskId: serverTask.id,
      staffId: serverTask.assigneeId,
      body: body,
    );
  }
}
