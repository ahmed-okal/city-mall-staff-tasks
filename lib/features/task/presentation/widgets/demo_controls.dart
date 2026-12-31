import 'package:flutter/material.dart';

import '../state/task_cubit.dart';
import '../state/task_state.dart';
import '../../../../core/palette.dart';
import 'section_card.dart';

/// The buttons that stand in for the network and for a manager working in Odoo.
/// Deliberately quieter than the task itself: this is scaffolding, not product.
class DemoControls extends StatelessWidget {
  const DemoControls({super.key, required this.cubit, required this.state});

  final TaskCubit cubit;
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool online = state.isOnline;

    return SectionCard(
      color: Palette.demoSurface,
      borderColor: Palette.demoSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'DEMO CONTROLS',
            style: text.labelSmall?.copyWith(
              color: Palette.inkMuted,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Stands in for the network and for a manager editing the task in Odoo.',
            style: text.bodySmall?.copyWith(color: Palette.inkMuted, height: 1.4),
          ),
          const SizedBox(height: Gaps.xs),
          SwitchListTile(
            key: const ValueKey('connection-switch'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              'Connection',
              style: text.bodyMedium?.copyWith(color: Palette.ink, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              online ? 'Online · 4G' : 'Offline · no signal in the basement',
              style: text.bodySmall?.copyWith(color: Palette.inkMuted),
            ),
            value: online,
            activeThumbColor: Palette.accent,
            onChanged: (bool value) {
              if (value) {
                cubit.goOnline();
              } else {
                cubit.goOffline();
              }
            },
          ),
          const SizedBox(height: Gaps.xs),
          OutlinedButton(
            key: const ValueKey('manager-reassign'),
            onPressed: online ? null : () => cubit.managerReassignsInOdoo(),
            style: OutlinedButton.styleFrom(
              foregroundColor: Palette.ink,
              minimumSize: const Size.fromHeight(44),
              side: const BorderSide(color: Palette.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Manager reassigns in Odoo'),
          ),
          const SizedBox(height: Gaps.sm),
          Text(
            online
                ? 'Turn the connection off first: this models a manager changing the '
                    'task while you have no signal.'
                : 'Moves the task to Mona Sabry in Odoo and bumps its revision. This '
                    'device will not know until it syncs.',
            style: text.bodySmall?.copyWith(color: Palette.inkMuted, height: 1.4),
          ),
        ],
      ),
    );
  }
}
