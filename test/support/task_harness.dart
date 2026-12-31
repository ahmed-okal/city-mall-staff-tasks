import 'package:city_mall_tasks/core/id_generator.dart';
import 'package:city_mall_tasks/features/task/data/datasources/fake_odoo_api.dart';
import 'package:city_mall_tasks/features/task/data/datasources/sample_task.dart';
import 'package:city_mall_tasks/features/task/data/repositories/task_repository_impl.dart';
import 'package:city_mall_tasks/features/task/domain/usecases/complete_task.dart';
import 'package:city_mall_tasks/features/task/domain/usecases/keep_completion_as_note.dart';
import 'package:city_mall_tasks/features/task/domain/usecases/sync_completion.dart';
import 'package:city_mall_tasks/features/task/presentation/state/task_controller.dart';

/// Wires the feature exactly as `main.dart` does, with a pinned clock and no
/// simulated latency, so tests drive the real object graph.
class TaskHarness {
  TaskHarness({DateTime? now, bool startOnline = false})
      : now = now ?? DateTime(2026, 12, 31, 10, 40) {
    api = FakeOdooApi(
      seedTask: sampleTask(now: this.now),
      latency: Duration.zero,
      clock: () => this.now,
    );
    repository = TaskRepositoryImpl(api);
    controller = TaskController(
      repository: repository,
      completeTask: CompleteTask(
        idGenerator: RandomIdGenerator(clock: () => this.now),
        clock: () => this.now,
      ),
      syncCompletion: SyncCompletion(repository),
      keepCompletionAsNote: KeepCompletionAsNote(repository),
      initialTask: api.task,
      clock: () => this.now,
      startOnline: startOnline,
    );
  }

  final DateTime now;
  late final FakeOdooApi api;
  late final TaskRepositoryImpl repository;
  late final TaskController controller;
}
