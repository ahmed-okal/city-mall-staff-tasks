import 'package:dio/dio.dart';

import '../../domain/entities/completion.dart';
import '../models/completion_response.dart';
import '../models/task_assignment_model.dart';

/// Talks to the Odoo-facing API over Dio.
///
/// The demo swaps only the transport (see [FakeOdooAdapter]); this class and
/// the requests it makes are what a real deployment would run.
class OdooRemoteDataSource {
  OdooRemoteDataSource(this._dio);

  final Dio _dio;

  Future<TaskAssignmentModel> fetchTask(String taskId) async {
    final Response<Map<String, dynamic>> response =
        await _dio.get<Map<String, dynamic>>('/tasks/$taskId');
    return TaskAssignmentModel.fromJson(response.data!);
  }

  /// Sends one completion. A 409 is the server refusing because the assignment
  /// moved on, so it comes back as a normal result rather than an exception.
  Future<CompletionResponse> submitCompletion(CompletionDraft draft) async {
    try {
      final Response<Map<String, dynamic>> response =
          await _dio.post<Map<String, dynamic>>(
        '/tasks/${draft.taskId}/completions',
        data: <String, Object?>{
          'idempotency_key': draft.idempotencyKey,
          'task_id': draft.taskId,
          'base_revision': draft.baseRevision,
          'staff_id': draft.staffId,
          'completed_at': draft.completedAt.toUtc().toIso8601String(),
          'note': draft.note,
        },
        options: Options(
          headers: <String, Object?>{
            'Idempotency-Key': draft.idempotencyKey,
            'If-Match': '${draft.baseRevision}',
          },
        ),
      );
      final Map<String, dynamic> body = response.data!;
      return CompletionResponse(
        task: TaskAssignmentModel.fromJson(body['task'] as Map<String, dynamic>),
        duplicate: body['duplicate'] as bool? ?? false,
      );
    } on DioException catch (error) {
      final Response<dynamic>? response = error.response;
      if (response?.statusCode == 409) {
        final Map<String, dynamic> body =
            (response!.data as Map<dynamic, dynamic>).cast<String, dynamic>();
        return CompletionResponse(
          task: TaskAssignmentModel.fromJson(body['current'] as Map<String, dynamic>),
          duplicate: false,
          conflictReason: body['reason'] as String?,
        );
      }
      rethrow;
    }
  }

  Future<void> addNote({
    required String taskId,
    required String staffId,
    required String body,
  }) async {
    await _dio.post<void>(
      '/tasks/$taskId/notes',
      data: <String, Object?>{'staff_id': staffId, 'body': body},
    );
  }

  /// Demo only: the manager's edit in Odoo, behind the device's back.
  Future<TaskAssignmentModel> reassignInOdoo({
    required String taskId,
    required String toStaffName,
    required String byName,
    required DateTime at,
  }) async {
    final Response<Map<String, dynamic>> response =
        await _dio.post<Map<String, dynamic>>(
      '/demo/tasks/$taskId/reassign',
      data: <String, Object?>{
        'to_staff_name': toStaffName,
        'by_name': byName,
        'at': at.toUtc().toIso8601String(),
      },
    );
    return TaskAssignmentModel.fromJson(response.data!);
  }
}
