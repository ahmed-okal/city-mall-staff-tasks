import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/fake_odoo_api.dart';
import '../domain/completion_draft.dart';
import '../domain/task_assignment.dart';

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

/// Holds the screen's state and the one rule that matters: a completion made
/// offline is only "done" once Odoo says so.
///
/// Plain [ChangeNotifier] on purpose: one screen, one state machine, no
/// framework to explain in the interview. See docs/ANSWERS.md for the trade-off.
class TaskController extends ChangeNotifier {
  TaskController({
    required FakeOdooApi api,
    DateTime Function()? clock,
    bool startOnline = false,
    TaskAssignment? task,
  })  : _api = api,
        _clock = clock ?? DateTime.now,
        _online = startOnline,
        _task = task ?? api.task {
    _addActivity(
      _online
          ? 'Online. Task loaded from Odoo.'
          : 'Started offline. Task read from this device.',
    );
  }

  final FakeOdooApi _api;
  final DateTime Function() _clock;
  final Random _random = Random.secure();

  TaskAssignment _task;
  bool _online;
  CompletionDraft? _pending;
  SyncPhase _phase = SyncPhase.idle;
  TaskAssignment? _conflictTask;
  ConflictReason? _conflictReason;
  String? _resolutionNotice;
  bool _resolving = false;
  final List<String> _activity = <String>[];

  /// The assignment as this device knows it. Never assumed to be the server's
  /// truth while a change is queued.
  TaskAssignment get task => _task;
  bool get isOnline => _online;
  CompletionDraft? get pending => _pending;
  SyncPhase get phase => _phase;
  TaskAssignment? get conflictTask => _conflictTask;
  ConflictReason? get conflictReason => _conflictReason;
  String? get resolutionNotice => _resolutionNotice;
  bool get isBusy => _resolving || _phase == SyncPhase.syncing;
  List<String> get activity => List<String>.unmodifiable(_activity);

  /// The controller's clock, so widgets and tests agree on "today".
  DateTime get now => _clock();

  /// Marking done is allowed with no connection: that is the whole point.
  bool get canMarkDone =>
      _pending == null &&
      _task.status == TaskStatus.assigned &&
      _phase != SyncPhase.synced &&
      _phase != SyncPhase.conflict;

  void goOffline() {
    if (!_online) {
      return;
    }
    _online = false;
    _addActivity('Connection lost. Working offline.');
    notifyListeners();
  }

  Future<void> goOnline() async {
    if (_online) {
      return;
    }
    _online = true;
    _addActivity('Back online.');
    notifyListeners();
    await _sendPendingIfAny();
  }

  /// The staff member taps "Mark as done". The completion is written to the
  /// device first and only then sent, so the tap survives a dead connection.
  Future<void> markDone({String? note}) async {
    if (!canMarkDone) {
      return;
    }
    _pending = CompletionDraft(
      idempotencyKey: _newIdempotencyKey(),
      taskId: _task.id,
      baseRevision: _task.revision,
      staffId: _task.assigneeId,
      completedAt: _clock(),
      note: note,
    );
    _phase = SyncPhase.queued;
    _resolutionNotice = null;
    _addActivity(
      _online
          ? 'Completion saved. Sending it to Odoo…'
          : 'Completion saved on this device. It will be sent when the connection is back.',
    );
    notifyListeners();
    await _sendPendingIfAny();
  }

  Future<void> _sendPendingIfAny() async {
    final CompletionDraft? pending = _pending;
    if (pending == null || !_online || _phase == SyncPhase.syncing) {
      return;
    }

    _phase = SyncPhase.syncing;
    notifyListeners();

    final SyncOutcome outcome = await _api.submitCompletion(pending);

    switch (outcome) {
      case SyncAccepted(task: final TaskAssignment accepted, duplicate: final bool duplicate):
        _task = accepted;
        _pending = null;
        _conflictTask = null;
        _conflictReason = null;
        _phase = SyncPhase.synced;
        _addActivity(
          duplicate
              ? 'Odoo had already recorded this completion and returned the original result. No duplicate was created.'
              : 'Odoo accepted the completion. The task is closed on the server.',
        );
      case SyncConflict(current: final TaskAssignment current, reason: final ConflictReason reason):
        _conflictTask = current;
        _conflictReason = reason;
        _phase = SyncPhase.conflict;
        _addActivity('Odoo refused the completion: ${_conflictSummary(reason, current)}');
    }
    notifyListeners();
  }

  /// The demo's "server event" button: a manager edits the assignment in Odoo
  /// while the staff member has no connection. The device is deliberately not
  /// told, which is what makes the next sync a conflict.
  void managerReassignsInOdoo({
    String toStaffName = 'Mona Sabry',
    String byName = 'Hany Fathy',
  }) {
    if (_online) {
      return;
    }
    _api.managerReassigns(
      toStaffName: toStaffName,
      byName: byName,
      at: _clock(),
    );
    _addActivity(
      'Manager $byName reassigned the task to $toStaffName in Odoo. This device cannot see that yet.',
    );
    notifyListeners();
  }

  /// Next step 1 after a conflict: the completion cannot be applied, so it goes
  /// to the manager as a note and the screen moves to the server's version.
  Future<void> keepWorkAsNote() async {
    final TaskAssignment? serverTask = _conflictTask;
    if (serverTask == null || _resolving) {
      return;
    }
    _resolving = true;
    notifyListeners();

    final CompletionDraft? pending = _pending;
    final String body = <String>[
      'Task reported complete from the staff app at '
          '${_clockLabel(pending?.completedAt)} for assignment ${serverTask.id} '
          '(based on revision ${pending?.baseRevision}).',
      if (pending?.note != null && pending!.note!.isNotEmpty) 'Note: ${pending.note}',
      'The completion could not be applied because the task was reassigned.',
    ].join('\n');

    await _api.postNote(
      taskId: serverTask.id,
      staffId: _task.assigneeId,
      body: body,
    );

    _resolving = false;
    _applyResolution(
      serverTask,
      'Your completion was sent to the manager as a note. The task now belongs to '
      '${serverTask.reassignedToName ?? 'another staff member'}.',
    );
  }

  /// Next step 2 after a conflict: drop the local change, take the server's
  /// version. Nothing is sent, so nothing can be misapplied.
  void discardLocalChange() {
    final TaskAssignment? serverTask = _conflictTask;
    if (serverTask == null || _resolving) {
      return;
    }
    _applyResolution(
      serverTask,
      'Your change was discarded. The task now belongs to '
      '${serverTask.reassignedToName ?? 'another staff member'}.',
    );
  }

  void _applyResolution(TaskAssignment serverTask, String notice) {
    _task = serverTask;
    _pending = null;
    _conflictTask = null;
    _conflictReason = null;
    _phase = SyncPhase.idle;
    _resolutionNotice = notice;
    _addActivity(notice);
    notifyListeners();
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

  String _newIdempotencyKey() {
    final String random = List<String>.generate(
      8,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return 'cmp_${_clock().microsecondsSinceEpoch}_$random';
  }

  String _clockLabel(DateTime? time) {
    if (time == null) {
      return 'an unknown time';
    }
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  void _addActivity(String line) => _activity.add(line);
}
