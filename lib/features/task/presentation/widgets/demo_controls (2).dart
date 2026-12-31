import 'package:flutter/material.dart';

import '../state/task_cubit.dart';
import '../state/task_state.dart';
import 'section_card.dart';

/// The buttons that stand in for the network and for a manager working in Odoo.
/// Clearly labelled as demo-only so nobody mistakes them for product features.
class DemoControls extends StatelessWidget {
  const DemoControls({super.key, required this.cubit, required this.state});

  final TaskCubit cubit;
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool online = state.isOnline;

    return SectionCard(
      color: theme.colorScheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Demo controls',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Not part of the real app. These buttons stand in for the network and '
            'for a manager editing the task in Odoo.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SwitchListTile(
            key: const ValueKey('connection-switch'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Connection'),
            subtitle: Text(online ? 'Online · 4G' : 'Offline · no signal in the basement'),
            value: online,
            onChanged: (bool value) {
              if (value) {
                cubit.goOnline();
              } else {
                cubit.goOffline();
              }
            },
          ),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            key: const ValueKey('manager-reassign'),
            onPressed: online ? null : () => cubit.managerReassignsInOdoo(),
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Manager reassigns in Odoo'),
          ),
          const SizedBox(height: 8),
          Text(
            online
                ? 'Turn the connection off first: this button models a manager '
                    'changing the task while you have no signal.'
                : 'Moves the task to Mona Sabry in Odoo and bumps its revision. This '
                    'device will not know until it syncs.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A short trail of what the app did, so a reviewer can follow the state
/// machine without opening the debugger.
class ActivityLog extends StatelessWidget {
  const ActivityLog({super.key, required this.activity});

  final List<String> activity;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<String> lines = activity.reversed.take(6).toList();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Activity in this session',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (final String line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '• ',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      line,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
