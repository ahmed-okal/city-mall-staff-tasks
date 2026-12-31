import 'package:flutter/material.dart';

import '../../../../core/palette.dart';
import '../state/task_state.dart';
import 'status_message.dart';

/// Picks the header for the current phase. The header is the same shape in
/// every state; only the tone, the glyph and two lines of copy change, which is
/// what makes the state legible at a glance.
class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.state});

  final TaskState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.06),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: _header(),
    );
  }

  Widget _header() {
    return switch (state.phase) {
      SyncPhase.conflict => const StatusMessage(
          key: ValueKey('banner-conflict'),
          icon: Icons.call_split_rounded,
          label: 'Conflict',
          message: 'Your completion was not applied. Nothing is lost.',
          surface: Signal.alertSurface,
          ink: Signal.alertInk,
        ),
      SyncPhase.syncing => const StatusMessage(
          key: ValueKey('banner-syncing'),
          icon: Icons.sync_rounded,
          label: 'Sending',
          message: 'Talking to Odoo.',
          surface: Paper.sunken,
          ink: InkRamp.base,
          showProgress: true,
        ),
      SyncPhase.synced => const StatusMessage(
          key: ValueKey('banner-synced'),
          icon: Icons.check_rounded,
          label: 'Synced',
          message: 'Odoo has your completion.',
          surface: Signal.doneSurface,
          ink: Signal.doneInk,
        ),
      SyncPhase.queued => const StatusMessage(
          key: ValueKey('banner-queued'),
          icon: Icons.cloud_off_rounded,
          label: 'Waiting to sync',
          message: 'Saved here. It goes out when the signal returns.',
          surface: Signal.waitingSurface,
          ink: Signal.waitingInk,
        ),
      SyncPhase.idle => state.resolutionNotice != null
          ? StatusMessage(
              key: const ValueKey('banner-resolved'),
              icon: Icons.done_all_rounded,
              label: 'Resolved',
              message: state.resolutionNotice!,
              surface: QuietTone.surface,
              ink: QuietTone.ink,
            )
          : state.isOnline
              ? const StatusMessage(
                  key: ValueKey('banner-online'),
                  icon: Icons.bolt_rounded,
                  label: 'Online',
                  message: 'Changes go straight to Odoo.',
                  surface: QuietTone.surface,
                  ink: QuietTone.ink,
                )
              : const StatusMessage(
                  key: ValueKey('banner-offline'),
                  icon: Icons.wifi_off_rounded,
                  label: 'Offline',
                  message: 'You can still complete the task.',
                  surface: QuietTone.surface,
                  ink: QuietTone.ink,
                ),
    };
  }
}
