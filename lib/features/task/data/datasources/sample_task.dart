import '../../domain/entities/task_assignment.dart';
import '../models/task_assignment_model.dart';

/// The one assignment the demo screen starts with, in the shape the API would
/// have returned it.
TaskAssignmentModel sampleTask({DateTime? now}) {
  final DateTime reference = now ?? DateTime.now();
  return TaskAssignmentModel(
    id: 'TASK-2041',
    title: 'Clear the overflow bins by the west lift',
    shopName: 'City Mall · Facilities',
    locationLabel: 'Basement car park, level B2, next to the west lift lobby',
    instructions:
        'Bag the litter, fit two new liners from the B2 store cupboard and log '
        'any damage to the lid. Photo evidence is part of the real flow; the '
        'camera is out of scope for this demo.',
    dueAt: reference.add(const Duration(hours: 2)),
    revision: 3,
    assigneeId: 'STAFF-114',
    assigneeName: 'Ahmed Okal',
    status: TaskStatus.assigned,
  );
}
