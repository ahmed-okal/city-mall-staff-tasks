import '../../domain/entities/task_assignment.dart';

/// The wire shape of an assignment.
///
/// The domain entity stays free of JSON; this model is the only place that
/// knows what the API sends and receives (snake case on purpose).
class TaskAssignmentModel extends TaskAssignment {
  const TaskAssignmentModel({
    required super.id,
    required super.title,
    required super.shopName,
    required super.locationLabel,
    required super.instructions,
    required super.dueAt,
    required super.revision,
    required super.assigneeId,
    required super.assigneeName,
    required super.status,
    super.completedAt,
    super.reassignedToName,
    super.reassignedByName,
    super.reassignedAt,
  });

  factory TaskAssignmentModel.fromJson(Map<String, Object?> json) {
    DateTime? parseDate(Object? value) =>
        value is String ? DateTime.parse(value).toLocal() : null;

    return TaskAssignmentModel(
      id: json['id']! as String,
      title: json['title']! as String,
      shopName: json['shop_name']! as String,
      locationLabel: json['location']! as String,
      instructions: json['instructions']! as String,
      dueAt: parseDate(json['due_at'])!,
      revision: json['revision']! as int,
      assigneeId: json['assignee_id']! as String,
      assigneeName: json['assignee_name']! as String,
      status: TaskStatus.values.byName(json['status']! as String),
      completedAt: parseDate(json['completed_at']),
      reassignedToName: json['reassigned_to_name'] as String?,
      reassignedByName: json['reassigned_by_name'] as String?,
      reassignedAt: parseDate(json['reassigned_at']),
    );
  }

  @override
  TaskAssignmentModel copyWith({
    TaskStatus? status,
    int? revision,
    DateTime? completedAt,
    String? reassignedToName,
    String? reassignedByName,
    DateTime? reassignedAt,
  }) {
    return TaskAssignmentModel(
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

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'title': title,
        'shop_name': shopName,
        'location': locationLabel,
        'instructions': instructions,
        'due_at': dueAt.toUtc().toIso8601String(),
        'revision': revision,
        'assignee_id': assigneeId,
        'assignee_name': assigneeName,
        'status': status.name,
        'completed_at': completedAt?.toUtc().toIso8601String(),
        'reassigned_to_name': reassignedToName,
        'reassigned_by_name': reassignedByName,
        'reassigned_at': reassignedAt?.toUtc().toIso8601String(),
      };
}
