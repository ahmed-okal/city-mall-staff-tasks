import 'package:flutter/material.dart';

import '../../../../core/palette.dart';

/// Connection state as a live indicator: a dot and a word, no chrome.
class ConnectionPill extends StatelessWidget {
  const ConnectionPill({super.key, required this.isOnline});

  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final Color dot = isOnline ? Signal.accent : Signal.waitingInk;

    return Semantics(
      label: isOnline ? 'Online' : 'Offline',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: dot,
              shape: BoxShape.circle,
              boxShadow: isOnline
                  ? <BoxShadow>[
                      BoxShadow(color: dot.withValues(alpha: 0.35), blurRadius: 6, spreadRadius: 2),
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            isOnline ? 'Online' : 'Offline',
            style: Type.label.copyWith(color: InkRamp.soft, letterSpacing: 1.1),
          ),
        ],
      ),
    );
  }
}
