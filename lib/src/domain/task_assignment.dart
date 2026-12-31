import 'package:flutter/foundation.dart';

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

/// One task assigned to one staff member, as Odoo returns it.
///
/// [revision] is the server's version counter for this assignment. A completion
/// carries the revision it was based on, which is how the server tells an
/// in-order update from one written behind the staff member's back.
@immutable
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

  /// The shape the app would send and receive over the wire. Snake case on
  /// purpose: it is the API contract, not a Flutter concern.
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

  factory TaskAssignment.fromJson(Map<String, Object?> json) {
    DateTime? parseDate(Object? value) =>
        value is String ? DateTime.parse(value).toLocal() : null;

    return TaskAssignment(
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
}
