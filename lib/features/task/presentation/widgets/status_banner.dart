import 'package:flutter/material.dart';

import '../state/task_state.dart';
import '../../../../core/palette.dart';
import 'status_message.dart';

/// The one line that tells the staff member where their change stands.
class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.state});

  final TaskState state;

  @override
  Widget build(BuildContext context) {
    return switch (state.phase) {
      SyncPhase.conflict => const StatusMessage(
          key: ValueKey('banner-conflict'),
          icon: Icons.error_outline,
          title: 'Conflict: your completion was not applied',
          message: 'Your change is still on this device, so nothing is lost.',
          surface: Palette.conflictSurface,
          ink: Palette.conflictInk,
        ),
      SyncPhase.syncing => const StatusMessage(
          key: ValueKey('banner-syncing'),
          icon: Icons.cloud_upload_outlined,
          title: 'Sending your completion to Odoo',
          message: 'Keep the app open for a moment.',
          surface: QuietTone.surface,
          ink: Palette.ink,
          showProgress: true,
        ),
      SyncPhase.synced => const StatusMessage(
          key: ValueKey('banner-synced'),
          icon: Icons.check_circle_outline,
          title: 'Synced',
          message: 'Odoo accepted your completion. The task is closed on the server.',
          surface: Palette.doneSurface,
          ink: Palette.doneInk,
        ),
      SyncPhase.queued => const StatusMessage(
          key: ValueKey('banner-queued'),
          icon: Icons.schedule_outlined,
          title: 'Waiting to sync',
          message: 'Saved on this device. It will be sent when the connection is back.',
          surface: Palette.waitingSurface,
          ink: Palette.waitingInk,
        ),
      SyncPhase.idle => state.resolutionNotice != null
          ? StatusMessage(
              key: const ValueKey('banner-resolved'),
              icon: Icons.info_outline,
              title: 'Resolved',
              message: state.resolutionNotice!,
              surface: QuietTone.surface,
              ink: Palette.ink,
            )
          : state.isOnline
              ? const StatusMessage(
                  key: ValueKey('banner-online'),
                  icon: Icons.wifi,
                  title: 'Online',
                  message: 'Changes go to Odoo straight away.',
                  surface: QuietTone.surface,
                  ink: QuietTone.ink,
                )
              : const StatusMessage(
                  key: ValueKey('banner-offline'),
                  icon: Icons.wifi_off,
                  title: 'Offline',
                  message: 'No connection. You can still complete the task.',
                  surface: QuietTone.surface,
                  ink: QuietTone.ink,
                ),
    };
  }
}
