import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/complete_task.dart';
import '../../domain/usecases/keep_completion_as_note.dart';
import '../../domain/usecases/sync_completion.dart';
import 'task_state.dart';

/// The presentation layer's state holder: one Cubit, one screen, an explicit
/// state machine, and calls into the domain's use cases. It knows nothing about
/// Dio, Odoo or JSON.
class TaskCubit extends Cubit<TaskState> {
  TaskCubit({
    required TaskRepository repository,
    required CompleteTask completeTask,
    required SyncCompletion syncCompletion,
    required KeepCompletionAsNote keepCompletionAsNote,
    required TaskAssignment initialTask,
    Clock? clock,
    bool startOnline = false,
  })  : _repository = repository,
        _completeTask = completeTask,
        _syncCompletion = syncCompletion,
        _keepCompletionAsNote = keepCompletionAsNote,
        _clock = clock ?? DateTime.now,
        super(TaskState.initial(task: initialTask, isOnline: startOnline));

  final TaskRepository _repository;
  final CompleteTask _completeTask;
  final SyncCompletion _syncCompletion;
  final KeepCompletionAsNote _keepCompletionAsNote;
  final Clock _clock;

  /// The cubit's clock, so widgets and tests agree on "today".
  DateTime get now => _clock();

  void goOffline() {
    if (!state.isOnline) {
      return;
    }
    emit(
      state.copyWith(
        isOnline: false,
        activity: _logged('Connection lost. Working offline.'),
      ),
    );
  }

  Future<void> goOnline() async {
    if (state.isOnline) {
      return;
    }
    emit(state.copyWith(isOnline: true, activity: _logged('Back online.')));
    await _sendPendingIfAny();
  }

  /// The staff member taps "Mark as done". The completion is written to the
  /// device first and only then sent, so the tap survives a dead connection.
  Future<void> markDone({String? note}) async {
    if (!state.canMarkDone) {
      return;
    }
    emit(
      state.copyWith(
        pending: _completeTask(state.task, note: note),
        phase: SyncPhase.queued,
        resolutionNotice: null,
        activity: _logged(
          state.isOnline
              ? 'Completion saved. Sending it to Odoo…'
              : 'Completion saved on this device. It will be sent when the connection is back.',
        ),
      ),
    );
    await _sendPendingIfAny();
  }

  Future<void> _sendPendingIfAny() async {
    final CompletionDraft? pending = state.pending;
    if (pending == null || !state.isOnline || state.phase == SyncPhase.syncing) {
      return;
    }

    emit(state.copyWith(phase: SyncPhase.syncing));

    final SyncOutcome outcome = await _syncCompletion(pending);
    if (isClosed) {
      return;
    }

    switch (outcome) {
      case SyncAccepted(task: final TaskAssignment accepted, duplicate: final bool duplicate):
        emit(
          state.copyWith(
            task: accepted,
            phase: SyncPhase.synced,
            pending: null,
            conflictTask: null,
            conflictReason: null,
            activity: _logged(
              duplicate
                  ? 'Odoo had already recorded this completion and returned the original result. No duplicate was created.'
                  : 'Odoo accepted the completion. The task is closed on the server.',
            ),
          ),
        );
      case SyncConflict(current: final TaskAssignment current, reason: final ConflictReason reason):
        emit(
          state.copyWith(
            phase: SyncPhase.conflict,
            conflictTask: current,
            conflictReason: reason,
            activity: _logged(
              'Odoo refused the completion: ${_conflictSummary(reason, current)}',
            ),
          ),
        );
    }
  }

  /// The demo's "server event" button: a manager edits the assignment in Odoo
  /// while the staff member has no connection. The device is deliberately not
  /// told, which is what makes the next sync a conflict.
  Future<void> managerReassignsInOdoo({
    String toStaffName = 'Mona Sabry',
    String byName = 'Hany Fathy',
  }) async {
    if (state.isOnline) {
      return;
    }
    await _repository.reassignInOdoo(
      taskId: state.task.id,
      toStaffName: toStaffName,
      byName: byName,
      at: _clock(),
    );
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        activity: _logged(
          'Manager $byName reassigned the task to $toStaffName in Odoo. This device cannot see that yet.',
        ),
      ),
    );
  }

  /// Next step 1 after a conflict: the completion cannot be applied, so it goes
  /// to the manager as a note and the screen moves to the server's version.
  Future<void> keepWorkAsNote() async {
    final TaskAssignment? serverTask = state.conflictTask;
    if (serverTask == null || state.isBusy) {
      return;
    }
    emit(state.copyWith(isBusy: true));

    await _keepCompletionAsNote(serverTask: serverTask, pending: state.pending);
    if (isClosed) {
      return;
    }

    _applyResolution(
      serverTask,
      'Your completion was sent to the manager as a note. The task now belongs to '
      '${serverTask.reassignedToName ?? 'another staff member'}.',
    );
  }

  /// Next step 2 after a conflict: drop the local change, take the server's
  /// version. Nothing is sent, so nothing can be misapplied.
  void discardLocalChange() {
    final TaskAssignment? serverTask = state.conflictTask;
    if (serverTask == null || state.isBusy) {
      return;
    }
    _applyResolution(
      serverTask,
      'Your change was discarded. The task now belongs to '
      '${serverTask.reassignedToName ?? 'another staff member'}.',
    );
  }

  void _applyResolution(TaskAssignment serverTask, String notice) {
    emit(
      state.copyWith(
        task: serverTask,
        phase: SyncPhase.idle,
        pending: null,
        conflictTask: null,
        conflictReason: null,
        resolutionNotice: notice,
        isBusy: false,
        activity: _logged(notice),
      ),
    );
  }

  String _conflictSummary(ConflictReason reason, TaskAssignment current) {
    final String to = current.reassignedToName ?? 'another staff member';
    final String by = current.reassignedByName ?? 'a manager';
    return switch (reason) {
      ConflictReason.reassigned =>
        'the task was reassigned to $to by $by while this device was offline.',
      ConflictReason.alreadyCompleted =>
        'the task was already completed on the server.',
      ConflictReason.staleRevision =>
        'the task changed on the server (now revision ${current.revision}).',
    };
  }

  List<String> _logged(String line) => <String>[...state.activity, line];
}
