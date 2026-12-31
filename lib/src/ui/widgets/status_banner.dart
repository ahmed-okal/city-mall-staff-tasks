import 'package:flutter/material.dart';

import '../../state/task_controller.dart';
import 'section_card.dart';

/// The one line that tells the staff member where their change stands.
class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return switch (controller.phase) {
      SyncPhase.conflict => _Banner(
          key: const ValueKey('banner-conflict'),
          icon: Icons.report_problem_outlined,
          background: colors.errorContainer,
          foreground: colors.onErrorContainer,
          title: 'Conflict: your completion was not applied',
          message: 'Odoo kept its own version of this task. Your change is still '
              'held on this device, so nothing is lost. Choose what happens next below.',
        ),
      SyncPhase.syncing => _Banner(
          key: const ValueKey('banner-syncing'),
          icon: Icons.cloud_upload_outlined,
          background: colors.secondaryContainer,
          foreground: colors.onSecondaryContainer,
          title: 'Sending your completion to Odoo',
          message: 'Keep the app open for a moment.',
          showProgress: true,
        ),
      SyncPhase.synced => _Banner(
          key: const ValueKey('banner-synced'),
          icon: Icons.verified_outlined,
          background: Tones.doneBackground,
          foreground: Tones.doneForeground,
          title: 'Synced',
          message: 'Odoo accepted your completion. The task is closed on the server.',
        ),
      SyncPhase.queued => _Banner(
          key: const ValueKey('banner-queued'),
          icon: Icons.schedule_send_outlined,
          background: Tones.waitingBackground,
          foreground: Tones.waitingForeground,
          title: 'Waiting to sync',
          message: 'Your completion is saved on this device. It will be sent '
              'automatically when the connection is back.',
        ),
      SyncPhase.idle => controller.resolutionNotice != null
          ? _Banner(
              key: const ValueKey('banner-resolved'),
              icon: Icons.info_outline,
              background: colors.surfaceContainerHighest,
              foreground: colors.onSurface,
              title: 'Resolved',
              message: controller.resolutionNotice!,
            )
          : controller.isOnline
              ? _Banner(
                  key: const ValueKey('banner-online'),
                  icon: Icons.wifi,
                  background: colors.surfaceContainerHighest,
                  foreground: colors.onSurface,
                  title: 'Online',
                  message: 'Changes go to Odoo straight away.',
                )
              : _Banner(
                  key: const ValueKey('banner-offline'),
                  icon: Icons.wifi_off,
                  background: colors.surfaceContainerHighest,
                  foreground: colors.onSurface,
                  title: 'Offline',
                  message: 'No connection. You can still complete the task.',
                ),
    };
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.title,
    required this.message,
    this.showProgress = false,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String message;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: foreground, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: text.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: text.bodySmall?.copyWith(color: foreground),
                ),
                if (showProgress) ...<Widget>[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      color: foreground,
                      backgroundColor: foreground.withValues(alpha: 0.2),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
