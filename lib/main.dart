import 'package:flutter/material.dart';

import 'app.dart';
import 'core/id_generator.dart';
import 'features/task/data/datasources/fake_odoo_api.dart';
import 'features/task/data/datasources/sample_task.dart';
import 'features/task/data/repositories/task_repository_impl.dart';
import 'features/task/domain/usecases/complete_task.dart';
import 'features/task/domain/usecases/keep_completion_as_note.dart';
import 'features/task/domain/usecases/sync_completion.dart';
import 'features/task/presentation/state/task_controller.dart';

/// Composition root: the only place that decides which implementation the app
/// runs on. Everything below it depends on the domain's contracts.
void main() {
  final FakeOdooApi api = FakeOdooApi(seedTask: sampleTask());
  final TaskRepositoryImpl repository = TaskRepositoryImpl(api);

  final TaskController controller = TaskController(
    repository: repository,
    completeTask: CompleteTask(
      idGenerator: RandomIdGenerator(),
      clock: DateTime.now,
    ),
    syncCompletion: SyncCompletion(repository),
    keepCompletionAsNote: KeepCompletionAsNote(repository),
    initialTask: api.task,
  );

  runApp(CityMallApp(controller: controller));
}
