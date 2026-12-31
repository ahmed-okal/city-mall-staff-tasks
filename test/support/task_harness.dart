import 'package:city_mall_tasks/core/id_generator.dart';
import 'package:city_mall_tasks/features/task/data/datasources/fake_odoo_adapter.dart';
import 'package:city_mall_tasks/features/task/data/datasources/odoo_remote_data_source.dart';
import 'package:city_mall_tasks/features/task/data/datasources/sample_task.dart';
import 'package:city_mall_tasks/features/task/data/models/task_assignment_model.dart';
import 'package:city_mall_tasks/features/task/data/repositories/task_repository_impl.dart';
import 'package:city_mall_tasks/features/task/domain/usecases/complete_task.dart';
import 'package:city_mall_tasks/features/task/domain/usecases/keep_completion_as_note.dart';
import 'package:city_mall_tasks/features/task/domain/usecases/sync_completion.dart';
import 'package:city_mall_tasks/features/task/presentation/state/task_cubit.dart';
import 'package:dio/dio.dart';

/// Wires the feature exactly as `main.dart` does, with a pinned clock, a real
/// Dio client and the in-memory adapter instead of a network. Nothing here
/// reaches the internet.
class TaskHarness {
  TaskHarness({DateTime? now, bool startOnline = false})
      : now = now ?? DateTime(2026, 12, 31, 10, 40) {
    seed = sampleTask(now: this.now);
    adapter = FakeOdooAdapter(seedTask: seed, clock: () => this.now);
    dio = Dio(BaseOptions(baseUrl: 'https://odoo.test.invalid/api/v1'))
      ..httpClientAdapter = adapter;
    repository = TaskRepositoryImpl(OdooRemoteDataSource(dio));
    cubit = TaskCubit(
      repository: repository,
      completeTask: CompleteTask(
        idGenerator: RandomIdGenerator(clock: () => this.now),
        clock: () => this.now,
      ),
      syncCompletion: SyncCompletion(repository),
      keepCompletionAsNote: KeepCompletionAsNote(repository),
      initialTask: seed,
      clock: () => this.now,
      startOnline: startOnline,
    );
  }

  final DateTime now;
  late final TaskAssignmentModel seed;
  late final FakeOdooAdapter adapter;
  late final Dio dio;
  late final TaskRepositoryImpl repository;
  late final TaskCubit cubit;
}
