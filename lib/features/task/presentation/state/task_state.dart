import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';

/// What the screen is currently telling the staff member about their change.
enum SyncPhase {
  /// Nothing is waiting to be sent.
  idle,

  /// A completion is held on the device and there is no connection.
  queued,

  /// The completion is being sent right now.
  syncing,

  /// Odoo accepted the completion.
  synced,

  /// Odoo refused the completion. The staff member has to decide what next.
  conflict,
}

/// Everything the task screen renders, in one immutable object.
class TaskState {
  const TaskState({
    required this.task,
    required this.isOnline,
    required this.phase,
    required this.activity,
    this.pending,
    this.conflictTask,
    this.conflictReason,
    this.resolutionNotice,
    this.isBusy = false,
  });

  factory TaskState.initial({
    required TaskAssignment task,
    required bool isOnline,
  }) {
    return TaskState(
      task: task,
      isOnline: isOnline,
      phase: SyncPhase.idle,
      activity: <String>[
        isOnline
            ? 'Online. Task loaded from Odoo.'
            : 'Started offline. Task read from this device.',
      ],
    );
  }

  /// The assignment as this device knows it. Never assumed to be the server's
  /// truth while a change is queued.
  final TaskAssignment task;
  final bool isOnline;
  final SyncPhase phase;
  final List<String> activity;
  final CompletionDraft? pending;
  final TaskAssignment? conflictTask;
  final ConflictReason? conflictReason;
  final String? resolutionNotice;
  final bool isBusy;

  /// Marking done is allowed with no connection: that is the whole point.
  bool get canMarkDone =>
      pending == null &&
      task.status == TaskStatus.assigned &&
      phase != SyncPhase.synced &&
      phase != SyncPhase.conflict;

  static const Object _unset = Object();

  TaskState copyWith({
    TaskAssignment? task,
    bool? isOnline,
    SyncPhase? phase,
    List<String>? activity,
    Object? pending = _unset,
    Object? conflictTask = _unset,
    Object? conflictReason = _unset,
    Object? resolutionNotice = _unset,
    bool? isBusy,
  }) {
    return TaskState(
      task: task ?? this.task,
      isOnline: isOnline ?? this.isOnline,
      phase: phase ?? this.phase,
      activity: activity ?? this.activity,
      pending: identical(pending, _unset) ? this.pending : pending as CompletionDraft?,
      conflictTask:
          identical(conflictTask, _unset) ? this.conflictTask : conflictTask as TaskAssignment?,
      conflictReason: identical(conflictReason, _unset)
          ? this.conflictReason
          : conflictReason as ConflictReason?,
      resolutionNotice: identical(resolutionNotice, _unset)
          ? this.resolutionNotice
          : resolutionNotice as String?,
      isBusy: isBusy ?? this.isBusy,
    );
  }
}
