import 'package:flutter/material.dart';

/// A plain card used for every block on the screen, so the layout stays
/// consistent without a design system.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final Color? color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: color,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Colours for the four tones the screen uses: neutral, waiting, done, problem.
abstract final class Tones {
  static const Color waitingBackground = Color(0xFFFFF3D6);
  static const Color waitingForeground = Color(0xFF6B4E00);
  static const Color doneBackground = Color(0xFFD9F2E4);
  static const Color doneForeground = Color(0xFF0B5137);
}
