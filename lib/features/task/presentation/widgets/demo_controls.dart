import 'package:flutter/material.dart';

import '../../../../core/palette.dart';
import '../state/task_cubit.dart';
import '../state/task_state.dart';
import 'section_card.dart';

/// The stand-ins for the network and for a manager working in Odoo. Visually
/// the quietest block on the screen: it is scaffolding, not product.
class DemoControls extends StatelessWidget {
  const DemoControls({super.key, required this.cubit, required this.state});

  final TaskCubit cubit;
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    final bool online = state.isOnline;

    return SectionCard(
      color: Paper.sunken,
      borderColor: Paper.sunken,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('WORKBENCH', style: Type.label),
              const Spacer(),
              Text('demo only', style: Type.small.copyWith(fontSize: 11)),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            key: const ValueKey('connection-switch'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            visualDensity: const VisualDensity(horizontal: -2, vertical: -2),
            title: Text('Connection', style: Type.body.copyWith(color: InkRamp.base)),
            subtitle: Text(
              online ? 'Online · 4G' : 'Offline · no signal in the basement',
              style: Type.small.copyWith(fontSize: 12),
            ),
            value: online,
            activeThumbColor: Signal.accent,
            activeTrackColor: Signal.accent.withValues(alpha: 0.45),
            onChanged: (bool value) {
              if (value) {
                cubit.goOnline();
              } else {
                cubit.goOffline();
              }
            },
          ),
          const SizedBox(height: 4),
          OutlinedButton(
            key: const ValueKey('manager-reassign'),
            onPressed: online ? null : () => cubit.managerReassignsInOdoo(),
            style: OutlinedButton.styleFrom(
              foregroundColor: InkRamp.base,
              minimumSize: const Size.fromHeight(46),
              side: const BorderSide(color: InkRamp.hairline),
              backgroundColor: Paper.raised,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Metrics.control),
              ),
              textStyle: Type.body.copyWith(fontWeight: FontWeight.w600, fontSize: 13.5),
            ),
            child: const Text('Manager reassigns in Odoo'),
          ),
          const SizedBox(height: 10),
          Text(
            online
                ? 'Turn the connection off first. This models a manager changing '
                    'the task while you have no signal.'
                : 'Moves the task to Mona Sabry in Odoo and bumps its revision. '
                    'This device will not know until it syncs.',
            style: Type.small.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
