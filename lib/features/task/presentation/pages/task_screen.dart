import 'package:flutter/material.dart';

import '../state/task_controller.dart';
import '../widgets/assignment_card.dart';
import '../widgets/completion_section.dart';
import '../widgets/demo_controls.dart';
import '../widgets/status_banner.dart';

/// The whole demo: one staff member, one assigned task, one change.
class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key, required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: const Text('My task'),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Row(
                    children: <Widget>[
                      Icon(
                        controller.isOnline ? Icons.wifi : Icons.wifi_off,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        controller.isOnline ? 'Online' : 'Offline',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: <Widget>[
                StatusBanner(controller: controller),
                const SizedBox(height: 12),
                AssignmentCard(task: controller.task, now: controller.now),
                const SizedBox(height: 12),
                CompletionSection(controller: controller),
                const SizedBox(height: 12),
                DemoControls(controller: controller),
                const SizedBox(height: 12),
                ActivityLog(controller: controller),
              ],
            ),
          ),
        );
      },
    );
  }
}
