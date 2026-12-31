import 'package:flutter/material.dart';

import '../../../../core/formatters.dart';
import '../../domain/entities/task_assignment.dart';
import 'section_card.dart';

/// The assignment itself: what to do, where, by when, and which revision of it
/// this device is holding.
class AssignmentCard extends StatelessWidget {
  const AssignmentCard({super.key, required this.task, required this.now});

  final TaskAssignment task;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  task.shopName.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.1,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              _StatusChip(status: task.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            task.title,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _DetailRow(icon: Icons.place_outlined, text: task.locationLabel),
          const SizedBox(height: 6),
          _DetailRow(icon: Icons.schedule, text: 'Due ${formatDueLabel(task.dueAt, now: now)}'),
          const SizedBox(height: 12),
          Text(task.instructions, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Text(
            'Assignment ${task.id} · revision ${task.revision} · as this device knows it',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final (Color background, Color foreground) = switch (status) {
      TaskStatus.assigned => (colors.primaryContainer, colors.onPrimaryContainer),
      TaskStatus.completed => (Tones.doneBackground, Tones.doneForeground),
      TaskStatus.reassigned => (colors.errorContainer, colors.onErrorContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
