import '../models/task_assignment_model.dart';

/// What one call to the completion endpoint came back with.
///
/// A 409 is a normal answer here, not an error, so the data source turns it
/// into this object instead of throwing.
class CompletionResponse {
  const CompletionResponse({
    required this.task,
    required this.duplicate,
    this.conflictReason,
  });

  final TaskAssignmentModel task;

  /// True when the server had already applied this exact completion.
  final bool duplicate;

  /// Null when the completion was accepted, otherwise the server's reason
  /// (`reassigned`, `alreadyCompleted`, `staleRevision`).
  final String? conflictReason;

  bool get isConflict => conflictReason != null;
}
