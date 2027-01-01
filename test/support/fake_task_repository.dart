import 'package:city_mall_tasks/features/task/domain/entities/completion.dart';
import 'package:city_mall_tasks/features/task/domain/entities/task_assignment.dart';
import 'package:city_mall_tasks/features/task/domain/repositories/task_repository.dart';

/// A repository that records calls and returns whatever a test tells it to.
/// No Dio, no network, no widgets.
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({
    required this.task,
    this.outcome,
    this.reassigned,
  });

  final TaskAssignment task;
  SyncOutcome? outcome;
  TaskAssignment? reassigned;

  final List<CompletionDraft> submitted = <CompletionDraft>[];
  final List<Map<String, String>> notes = <Map<String, String>>[];
  final List<Map<String, Object?>> reassignments = <Map<String, Object?>>[];
  int fetchCount = 0;

  @override
  Future<TaskAssignment> fetchTask(String taskId) async {
    fetchCount++;
    return task;
  }

  @override
  Future<SyncOutcome> submitCompletion(CompletionDraft draft) async {
    submitted.add(draft);
    return outcome ?? SyncAccepted(task: task, duplicate: false);
  }

  @override
  Future<void> addNote({
    required String taskId,
    required String staffId,
    required String body,
  }) async {
    notes.add(<String, String>{'taskId': taskId, 'staffId': staffId, 'body': body});
  }

  @override
  Future<TaskAssignment> reassignInOdoo({
    required String taskId,
    required String toStaffName,
    required String byName,
    required DateTime at,
  }) async {
    reassignments.add(<String, Object?>{
      'taskId': taskId,
      'toStaffName': toStaffName,
      'byName': byName,
      'at': at,
    });
    return reassigned ?? task;
  }
}
