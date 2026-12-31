/// Where an assignment stands in Odoo. The server owns this value; the app only
/// ever holds a copy of it.
enum TaskStatus { assigned, completed, reassigned }

extension TaskStatusLabel on TaskStatus {
  String get label => switch (this) {
        TaskStatus.assigned => 'Assigned',
        TaskStatus.completed => 'Completed',
        TaskStatus.reassigned => 'Reassigned',
      };
}

/// One task assigned to one staff member.
///
/// [revision] is the server's version counter for this assignment. A completion
/// carries the revision it was based on, which is how the server tells an
/// in-order update from one written behind the staff member's back.
///
/// Pure Dart on purpose: the domain layer knows nothing about Flutter or JSON.
class TaskAssignment {
  const TaskAssignment({
    required this.id,
    required this.title,
    required this.shopName,
    required this.locationLabel,
    required this.instructions,
    required this.dueAt,
    required this.revision,
    required this.assigneeId,
    required this.assigneeName,
    required this.status,
    this.completedAt,
    this.reassignedToName,
    this.reassignedByName,
    this.reassignedAt,
  });

  final String id;
  final String title;
  final String shopName;
  final String locationLabel;
  final String instructions;
  final DateTime dueAt;
  final int revision;
  final String assigneeId;
  final String assigneeName;
  final TaskStatus status;
  final DateTime? completedAt;
  final String? reassignedToName;
  final String? reassignedByName;
  final DateTime? reassignedAt;

  TaskAssignment copyWith({
    TaskStatus? status,
    int? revision,
    DateTime? completedAt,
    String? reassignedToName,
    String? reassignedByName,
    DateTime? reassignedAt,
  }) {
    return TaskAssignment(
      id: id,
      title: title,
      shopName: shopName,
      locationLabel: locationLabel,
      instructions: instructions,
      dueAt: dueAt,
      revision: revision ?? this.revision,
      assigneeId: assigneeId,
      assigneeName: assigneeName,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      reassignedToName: reassignedToName ?? this.reassignedToName,
      reassignedByName: reassignedByName ?? this.reassignedByName,
      reassignedAt: reassignedAt ?? this.reassignedAt,
    );
  }
}
