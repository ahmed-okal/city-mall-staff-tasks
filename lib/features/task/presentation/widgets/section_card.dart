import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// The panel every block on the screen sits in: white, hairline border, soft
/// corners, no shadow.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.color = Palette.surface,
    this.borderColor = Palette.border,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Gaps.radius),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}
