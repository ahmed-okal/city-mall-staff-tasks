import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../state/task_cubit.dart';
import '../state/task_state.dart';
import '../widgets/assignment_card.dart';
import '../widgets/completion_section.dart';
import '../widgets/demo_controls.dart';
import '../widgets/status_banner.dart';

/// The whole demo: one staff member, one assigned task, one change.
class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key, required this.cubit});

  final TaskCubit cubit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return BlocBuilder<TaskCubit, TaskState>(
      bloc: cubit,
      builder: (BuildContext context, TaskState state) {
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
                        state.isOnline ? Icons.wifi : Icons.wifi_off,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        state.isOnline ? 'Online' : 'Offline',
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
                StatusBanner(state: state),
                const SizedBox(height: 12),
                AssignmentCard(task: state.task, now: cubit.now),
                const SizedBox(height: 12),
                CompletionSection(cubit: cubit, state: state),
                const SizedBox(height: 12),
                DemoControls(cubit: cubit, state: state),
                const SizedBox(height: 12),
                ActivityLog(activity: state.activity),
              ],
            ),
          ),
        );
      },
    );
  }
}
