import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';
import '../models/task_assignment_model.dart';

/// A note the staff member leaves for a manager (used after a conflict, so the
/// work that was done is not lost).
class ServerNote {
  const ServerNote({
    required this.taskId,
    required this.staffId,
    required this.body,
    required this.sentAt,
  });

  final String taskId;
  final String staffId;
  final String body;
  final DateTime sentAt;
}

/// Stands in for the Odoo endpoint a real app would call.
///
/// It keeps the authoritative copy of one assignment in memory, applies the
/// same optimistic-concurrency rule a real API would (the device sends the
/// revision it started from), and remembers applied idempotency keys so a
/// retry cannot record the same completion twice.
class FakeOdooApi {
  FakeOdooApi({
    required TaskAssignmentModel seedTask,
    this.latency = const Duration(milliseconds: 700),
    DateTime Function()? clock,
  })  : _task = seedTask,
        _clock = clock ?? DateTime.now;

  /// Simulated round trip, so the "sending" state is visible in the demo.
  final Duration latency;
  final DateTime Function() _clock;

  TaskAssignmentModel _task;
  final Map<String, SyncAccepted> _applied = <String, SyncAccepted>{};
  final List<ServerNote> _notes = <ServerNote>[];

  TaskAssignment get task => _task;
  List<ServerNote> get notes => List<ServerNote>.unmodifiable(_notes);

  Future<TaskAssignment> fetchTask() async {
    await Future<void>.delayed(latency);
    return _task;
  }

  Future<SyncOutcome> submitCompletion(CompletionDraft draft) async {
    await Future<void>.delayed(latency);

    final SyncAccepted? previous = _applied[draft.idempotencyKey];
    if (previous != null) {
      return SyncAccepted(task: previous.task, duplicate: true);
    }

    if (draft.baseRevision != _task.revision) {
      return SyncConflict(current: _task, reason: _reasonFor());
    }

    _task = _task.copyWith(
      status: TaskStatus.completed,
      revision: _task.revision + 1,
      completedAt: draft.completedAt,
    );
    final SyncAccepted accepted = SyncAccepted(task: _task, duplicate: false);
    _applied[draft.idempotencyKey] = accepted;
    return accepted;
  }

  /// A manager working in Odoo moves the assignment to someone else. The
  /// revision moves with it, so a completion queued on the old revision can no
  /// longer be applied.
  TaskAssignmentModel managerReassigns({
    required String toStaffName,
    required String byName,
    DateTime? at,
  }) {
    _task = _task.copyWith(
      status: TaskStatus.reassigned,
      revision: _task.revision + 1,
      reassignedToName: toStaffName,
      reassignedByName: byName,
      reassignedAt: at ?? _clock(),
    );
    return _task;
  }

  /// The completion cannot be applied, but the work the staff member did should
  /// not vanish. This posts it as a note on the assignment.
  Future<void> postNote({
    required String taskId,
    required String staffId,
    required String body,
  }) async {
    await Future<void>.delayed(latency);
    _notes.add(
      ServerNote(
        taskId: taskId,
        staffId: staffId,
        body: body,
        sentAt: _clock(),
      ),
    );
  }

  ConflictReason _reasonFor() => switch (_task.status) {
        TaskStatus.reassigned => ConflictReason.reassigned,
        TaskStatus.completed => ConflictReason.alreadyCompleted,
        TaskStatus.assigned => ConflictReason.staleRevision,
      };
}
