import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/fake_odoo_api.dart';

/// Binds the domain's repository contract to the fake Odoo endpoint. With a
/// real backend this is the only class that would change.
class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._remote);

  final FakeOdooApi _remote;

  @override
  Future<TaskAssignment> fetchTask() => _remote.fetchTask();

  @override
  Future<SyncOutcome> submitCompletion(CompletionDraft draft) =>
      _remote.submitCompletion(draft);

  @override
  Future<void> addNote({
    required String taskId,
    required String staffId,
    required String body,
  }) =>
      _remote.postNote(taskId: taskId, staffId: staffId, body: body);

  @override
  Future<TaskAssignment> reassignInOdoo({
    required String toStaffName,
    required String byName,
    required DateTime at,
  }) async =>
      _remote.managerReassigns(
        toStaffName: toStaffName,
        byName: byName,
        at: at,
      );
}
