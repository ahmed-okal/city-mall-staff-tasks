import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// The assignment's own status: a small-caps tag, tinted, never the loudest
/// thing on the screen.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final TaskStatusView status;

  @override
  Widget build(BuildContext context) {
    final (Color surface, Color ink) = switch (status) {
      TaskStatusView.assigned => (Paper.sunken, InkRamp.soft),
      TaskStatusView.completed => (Signal.doneSurface, Signal.doneInk),
      TaskStatusView.reassigned => (Signal.alertSurface, Signal.alertInk),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(Metrics.pill),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: Type.label.copyWith(color: ink, fontSize: 10, letterSpacing: 1.1),
      ),
    );
  }
}

/// The three labels the chip can show, kept local so the widget has no
/// dependency on the domain enum's extension.
enum TaskStatusView {
  assigned('Assigned'),
  completed('Completed'),
  reassigned('Reassigned');

  const TaskStatusView(this.label);

  final String label;
}
