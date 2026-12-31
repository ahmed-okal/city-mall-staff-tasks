import 'package:city_mall_tasks/features/task/data/datasources/fake_odoo_adapter.dart';
import 'package:city_mall_tasks/features/task/data/datasources/odoo_remote_data_source.dart';
import 'package:city_mall_tasks/features/task/data/datasources/sample_task.dart';
import 'package:city_mall_tasks/features/task/data/models/task_assignment_model.dart';
import 'package:city_mall_tasks/features/task/data/repositories/task_repository_impl.dart';
import 'package:city_mall_tasks/features/task/domain/entities/completion.dart';
import 'package:city_mall_tasks/features/task/domain/entities/task_assignment.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// The repository against the real Dio client and the in-memory adapter: no
/// network, but real requests, real status codes and the real headers.
void main() {
  final DateTime now = DateTime(2026, 12, 31, 10, 40);

  late TaskAssignmentModel seed;
  late FakeOdooAdapter adapter;
  late TaskRepositoryImpl repository;

  setUp(() {
    seed = sampleTask(now: now);
    adapter = FakeOdooAdapter(seedTask: seed, clock: () => now);
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://odoo.test.invalid/api/v1'))
      ..httpClientAdapter = adapter;
    repository = TaskRepositoryImpl(OdooRemoteDataSource(dio));
  });

  CompletionDraft draft({String key = 'cmp_unit_3', int baseRevision = 3}) {
    return CompletionDraft(
      idempotencyKey: key,
      taskId: 'TASK-2041',
      baseRevision: baseRevision,
      staffId: 'STAFF-114',
      completedAt: now,
    );
  }

  test('fetches the assignment the server holds', () async {
    final TaskAssignment task = await repository.fetchTask('TASK-2041');

    expect(task.id, 'TASK-2041');
    expect(task.status, TaskStatus.assigned);
    expect(task.revision, 3);
  });

  test('a completion on the current revision is accepted and bumps the revision', () async {
    final SyncOutcome outcome = await repository.submitCompletion(draft());

    expect(outcome, isA<SyncAccepted>());
    final SyncAccepted accepted = outcome as SyncAccepted;
    expect(accepted.duplicate, isFalse);
    expect(accepted.task.status, TaskStatus.completed);
    expect(accepted.task.completedAt, now);
    expect(adapter.task.revision, 4);
  });

  test('a 409 from the server becomes a conflict, not an exception', () async {
    await repository.reassignInOdoo(
      taskId: 'TASK-2041',
      toStaffName: 'Mona Sabry',
      byName: 'Hany Fathy',
      at: now,
    );

    final SyncOutcome outcome = await repository.submitCompletion(draft());

    expect(outcome, isA<SyncConflict>());
    final SyncConflict conflict = outcome as SyncConflict;
    expect(conflict.reason, ConflictReason.reassigned);
    expect(conflict.current.status, TaskStatus.reassigned);
    expect(conflict.current.reassignedToName, 'Mona Sabry');
    expect(conflict.current.revision, 4);
    expect(adapter.task.completedAt, isNull);
  });

  test('a completion based on an old revision is refused and changes nothing', () async {
    final SyncOutcome outcome = await repository.submitCompletion(draft(baseRevision: 2));

    expect(outcome, isA<SyncConflict>());
    expect((outcome as SyncConflict).reason, ConflictReason.staleRevision);
    expect(adapter.task.status, TaskStatus.assigned);
    expect(adapter.task.revision, 3);
  });

  test('sending the same completion twice records it once', () async {
    final SyncOutcome first = await repository.submitCompletion(draft(key: 'cmp_same'));
    final SyncOutcome second = await repository.submitCompletion(draft(key: 'cmp_same'));

    expect((first as SyncAccepted).duplicate, isFalse);
    expect((second as SyncAccepted).duplicate, isTrue);
    expect(adapter.task.revision, 4, reason: 'One completion, one revision bump.');
    expect(second, isA<SyncAccepted>());
  });

  test('a note is stored against the assignment', () async {
    await repository.addNote(taskId: 'TASK-2041', staffId: 'STAFF-114', body: 'done at 10:42');

    expect(adapter.notes, hasLength(1));
    expect(adapter.notes.single['body'], 'done at 10:42');
    expect(adapter.notes.single['staff_id'], 'STAFF-114');
  });
}
