import 'package:flutter/material.dart';

import '../../domain/entities/task_assignment.dart';
import '../../../../core/palette.dart';

/// The assignment's own status, as a quiet label rather than a loud badge.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color surface, Color ink) = switch (status) {
      TaskStatus.assigned => (Palette.surface, Palette.accent),
      TaskStatus.completed => (Palette.doneSurface, Palette.doneInk),
      TaskStatus.reassigned => (Palette.conflictSurface, Palette.conflictInk),
    };
    final Color border = switch (status) {
      TaskStatus.assigned => Palette.accent.withValues(alpha: 0.35),
      TaskStatus.completed => Palette.doneSurface,
      TaskStatus.reassigned => Palette.conflictSurface,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: ink,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
      ),
    );
  }
}
