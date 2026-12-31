import '../entities/completion.dart';
import '../entities/task_assignment.dart';

/// What the app needs from the outside world. How it is done (Dio over HTTPS, a
/// local cache, a fake adapter) is the data layer's problem.
abstract interface class TaskRepository {
  Future<TaskAssignment> fetchTask(String taskId);

  /// Sends one completion. Must be safe to call twice with the same draft.
  Future<SyncOutcome> submitCompletion(CompletionDraft draft);

  /// Leaves a note on the assignment, for the case where the work was done but
  /// the completion could not be applied.
  Future<void> addNote({
    required String taskId,
    required String staffId,
    required String body,
  });

  /// Demo only: stands in for a manager editing the assignment in Odoo while
  /// this device has no connection.
  Future<TaskAssignment> reassignInOdoo({
    required String taskId,
    required String toStaffName,
    required String byName,
    required DateTime at,
  });
}
