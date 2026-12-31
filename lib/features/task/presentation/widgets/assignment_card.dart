import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../../../core/palette.dart';
import '../../domain/entities/task_assignment.dart';
import 'detail_row.dart';
import 'section_card.dart';
import 'status_chip.dart';

/// The assignment itself, and the one panel on the screen that carries
/// elevation: what to do, where, by when, and which revision this device holds.
class AssignmentCard extends StatelessWidget {
  const AssignmentCard({super.key, required this.task, required this.now});

  final TaskAssignment task;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      lift: true,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(task.shopName.toUpperCase(), style: Type.label)),
              StatusChip(
                status: switch (task.status) {
                  TaskStatus.assigned => TaskStatusView.assigned,
                  TaskStatus.completed => TaskStatusView.completed,
                  TaskStatus.reassigned => TaskStatusView.reassigned,
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(task.title, style: Type.display),
          const SizedBox(height: 20),
          DetailRow(
            icon: Icons.place_outlined,
            label: 'Where',
            value: task.locationLabel,
          ),
          const SizedBox(height: 14),
          DetailRow(
            icon: Icons.schedule_rounded,
            label: 'Due',
            value: formatDueLabel(task.dueAt, now: now),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Paper.sunken,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              task.instructions,
              style: Type.body.copyWith(color: InkRamp.soft, fontSize: 13.5, height: 1.55),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${task.id} · REV ${task.revision} · AS THIS DEVICE KNOWS IT',
            style: Type.reference.copyWith(fontSize: 10.5, letterSpacing: 0.8),
          ),
        ],
      ),
    );
  }
}
