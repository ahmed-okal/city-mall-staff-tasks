import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/palette.dart';
import '../state/task_cubit.dart';
import '../state/task_state.dart';
import '../widgets/activity_log.dart';
import '../widgets/assignment_card.dart';
import '../widgets/completion_section.dart';
import '../widgets/connection_pill.dart';
import '../widgets/demo_controls.dart';
import '../widgets/status_banner.dart';

/// The whole demo: one staff member, one assigned task, one change.
class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key, required this.cubit});

  final TaskCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      bloc: cubit,
      builder: (BuildContext context, TaskState state) {
        return Scaffold(
          backgroundColor: Palette.background,
          appBar: AppBar(
            title: const Text('My task'),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Center(child: ConnectionPill(isOnline: state.isOnline)),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
              children: <Widget>[
                StatusBanner(state: state),
                const SizedBox(height: 14),
                AssignmentCard(task: state.task, now: cubit.now),
                const SizedBox(height: 14),
                CompletionSection(cubit: cubit, state: state),
                const SizedBox(height: 14),
                DemoControls(cubit: cubit, state: state),
                const SizedBox(height: 14),
                ActivityLog(activity: state.activity),
              ],
            ),
          ),
        );
      },
    );
  }
}
