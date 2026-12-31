import '../entities/completion.dart';
import '../repositories/task_repository.dart';

/// Pushes a queued completion. The outcome is what the screen reacts to: it
/// never assumes the server took it.
class SyncCompletion {
  const SyncCompletion(this._repository);

  final TaskRepository _repository;

  Future<SyncOutcome> call(CompletionDraft draft) =>
      _repository.submitCompletion(draft);
}
