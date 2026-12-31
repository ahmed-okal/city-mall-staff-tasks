import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/id_generator.dart';
import 'features/task/data/datasources/fake_odoo_adapter.dart';
import 'features/task/data/datasources/odoo_remote_data_source.dart';
import 'features/task/data/datasources/sample_task.dart';
import 'features/task/data/models/task_assignment_model.dart';
import 'features/task/data/repositories/task_repository_impl.dart';
import 'features/task/domain/usecases/complete_task.dart';
import 'features/task/domain/usecases/keep_completion_as_note.dart';
import 'features/task/domain/usecases/sync_completion.dart';
import 'features/task/presentation/state/task_cubit.dart';

/// Composition root: the only place that decides which implementation the app
/// runs on. Everything below it depends on the domain's contracts.
void main() {
  final TaskAssignmentModel seed = sampleTask();

  // A real Dio client with a real base URL. The demo swaps only the transport:
  // FakeOdooAdapter answers the requests in memory, so the app runs offline
  // while the data layer keeps the shape of the production one.
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://odoo.citymall.invalid/api/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
    ),
  )..httpClientAdapter = FakeOdooAdapter(
      seedTask: seed,
      latency: const Duration(milliseconds: 700),
    );

  final TaskRepositoryImpl repository = TaskRepositoryImpl(OdooRemoteDataSource(dio));

  final TaskCubit cubit = TaskCubit(
    repository: repository,
    completeTask: CompleteTask(
      idGenerator: RandomIdGenerator(),
      clock: DateTime.now,
    ),
    syncCompletion: SyncCompletion(repository),
    keepCompletionAsNote: KeepCompletionAsNote(repository),
    initialTask: seed,
  );

  runApp(CityMallApp(cubit: cubit));
}
