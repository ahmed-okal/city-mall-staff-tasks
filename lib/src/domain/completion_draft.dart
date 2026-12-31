import 'package:flutter/foundation.dart';

import 'task_assignment.dart';

/// A completion the staff member made on the device that Odoo has not
/// acknowledged yet.
///
/// Kept in memory in this exercise; in production this is the row in the
/// outbox that makes retries safe.
@immutable
class CompletionDraft {
  const CompletionDraft({
    required this.idempotencyKey,
    required this.taskId,
    required this.baseRevision,
    required this.staffId,
    required this.completedAt,
    this.note,
  });

  /// Generated once, on the device, when the staff member marks the task done.
  /// Every retry of this completion reuses it, so the server can drop a
  /// duplicate instead of recording the work twice.
  final String idempotencyKey;
  final String taskId;

  /// The revision of the assignment this completion was based on.
  final int baseRevision;
  final String staffId;
  final DateTime completedAt;
  final String? note;

  Map<String, Object?> toJson() => <String, Object?>{
        'idempotency_key': idempotencyKey,
        'task_id': taskId,
        'base_revision': baseRevision,
        'staff_id': staffId,
        'completed_at': completedAt.toUtc().toIso8601String(),
        'note': note,
      };
}

/// Why Odoo refused a completion.
enum ConflictReason { reassigned, alreadyCompleted, staleRevision }

/// The result of pushing one completion to the server.
sealed class SyncOutcome {
  const SyncOutcome();
}

final class SyncAccepted extends SyncOutcome {
  const SyncAccepted({required this.task, required this.duplicate});

  final TaskAssignment task;

  /// True when this exact completion had already been applied, so the server
  /// returned the first result instead of creating a second one. This is the
  /// normal outcome of a retry after a lost reply.
  final bool duplicate;
}

final class SyncConflict extends SyncOutcome {
  const SyncConflict({required this.current, required this.reason});

  /// The assignment as it stands on the server.
  final TaskAssignment current;
  final ConflictReason reason;
}
