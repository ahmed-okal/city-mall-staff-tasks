import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../domain/entities/task_assignment.dart';
import 'detail_row.dart';
import '../../../../core/palette.dart';
import 'section_card.dart';
import 'status_chip.dart';

/// The assignment itself: what to do, where, by when, and which revision of it
/// this device is holding.
class AssignmentCard extends StatelessWidget {
  const AssignmentCard({super.key, required this.task, required this.now});

  final TaskAssignment task;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  task.shopName.toUpperCase(),
                  style: text.labelSmall?.copyWith(
                    color: Palette.inkMuted,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              StatusChip(status: task.status),
            ],
          ),
          const SizedBox(height: Gaps.md),
          Text(
            task.title,
            style: text.headlineSmall?.copyWith(
              color: Palette.ink,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const SizedBox(height: Gaps.lg),
          DetailRow(icon: Icons.place_outlined, text: task.locationLabel),
          const SizedBox(height: Gaps.sm),
          DetailRow(icon: Icons.schedule, text: 'Due ${formatDueLabel(task.dueAt, now: now)}'),
          const SizedBox(height: Gaps.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Gaps.md),
            decoration: BoxDecoration(
              color: Palette.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              task.instructions,
              style: text.bodySmall?.copyWith(color: Palette.inkMuted, height: 1.5),
            ),
          ),
          const SizedBox(height: Gaps.md),
          Text(
            '${task.id} · revision ${task.revision} · as this device knows it',
            style: text.labelSmall?.copyWith(color: Palette.inkMuted),
          ),
        ],
      ),
    );
  }
}
