import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// The panel every block sits in: warm white, one hairline, generous corners.
/// Depth is used once on the screen (the task panel), never everywhere.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.color = Paper.raised,
    this.borderColor = InkRamp.hairline,
    this.padding = const EdgeInsets.all(Metrics.lg),
    this.radius = Metrics.panel,
    this.lift = false,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsets padding;
  final double radius;
  final bool lift;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: lift ? Metrics.lift : null,
      ),
      child: child,
    );
  }
}
