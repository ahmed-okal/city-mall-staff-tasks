import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// The connection state in the app bar: a dot and a word, nothing more.
class ConnectionPill extends StatelessWidget {
  const ConnectionPill({super.key, required this.isOnline});

  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Color ink = isOnline ? Palette.inkMuted : Palette.waitingInk;
    final Color dot = isOnline ? Palette.accent : Palette.waitingInk;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isOnline ? Palette.surface : Palette.waitingSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isOnline ? Palette.border : Palette.waitingSurface),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            isOnline ? 'Online' : 'Offline',
            style: text.labelMedium?.copyWith(color: ink, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
