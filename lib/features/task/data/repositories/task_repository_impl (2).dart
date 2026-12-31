import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/odoo_remote_data_source.dart';
import '../models/completion_response.dart';

/// Binds the domain's repository contract to the Dio data source and turns the
/// transport's answers into domain outcomes.
class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._remote);

  final OdooRemoteDataSource _remote;

  @override
  Future<TaskAssignment> fetchTask(String taskId) => _remote.fetchTask(taskId);

  @override
  Future<SyncOutcome> submitCompletion(CompletionDraft draft) async {
    final CompletionResponse response = await _remote.submitCompletion(draft);
    if (response.isConflict) {
      return SyncConflict(
        current: response.task,
        reason: _reasonFrom(response.conflictReason!),
      );
    }
    return SyncAccepted(task: response.task, duplicate: response.duplicate);
  }

  @override
  Future<void> addNote({
    required String taskId,
    required String staffId,
    required String body,
  }) =>
      _remote.addNote(taskId: taskId, staffId: staffId, body: body);

  @override
  Future<TaskAssignment> reassignInOdoo({
    required String taskId,
    required String toStaffName,
    required String byName,
    required DateTime at,
  }) =>
      _remote.reassignInOdoo(
        taskId: taskId,
        toStaffName: toStaffName,
        byName: byName,
        at: at,
      );

  ConflictReason _reasonFrom(String value) {
    for (final ConflictReason reason in ConflictReason.values) {
      if (reason.name == value) {
        return reason;
      }
    }
    return ConflictReason.staleRevision;
  }
}
