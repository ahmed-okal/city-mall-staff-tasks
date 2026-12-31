import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../domain/entities/completion.dart';
import '../../domain/entities/task_assignment.dart';
import '../models/task_assignment_model.dart';

/// A Dio adapter that answers the app's requests from memory.
///
/// The app keeps a real Dio client and real requests; only the transport is
/// replaced, so the data source, the status codes, the 409 and the idempotency
/// header are exercised exactly as they would be against a backend, with no
/// network and no mock framework.
class FakeOdooAdapter implements HttpClientAdapter {
  FakeOdooAdapter({
    required TaskAssignmentModel seedTask,
    this.latency = Duration.zero,
    DateTime Function()? clock,
  })  : _task = seedTask,
        _clock = clock ?? DateTime.now;

  /// Simulated round trip, so the "sending" state is visible in the demo.
  final Duration latency;
  final DateTime Function() _clock;

  TaskAssignmentModel _task;
  final Map<String, Map<String, Object?>> _applied = <String, Map<String, Object?>>{};
  final List<Map<String, Object?>> _notes = <Map<String, Object?>>[];

  /// The server's copy, for the demo buttons and for tests.
  TaskAssignment get task => _task;
  List<Map<String, Object?>> get notes => List<Map<String, Object?>>.unmodifiable(_notes);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(latency);

    final String method = options.method.toUpperCase();
    final List<String> path = Uri.parse(options.path).pathSegments;

    // GET /tasks/{id}
    if (method == 'GET' && path.length == 2 && path[0] == 'tasks') {
      return _json(200, _task.toJson());
    }

    // POST /tasks/{id}/completions
    if (method == 'POST' && path.length == 3 && path[2] == 'completions') {
      final Map<String, Object?> body = _body(options);
      final String key = (options.headers['Idempotency-Key'] ?? '').toString();

      final Map<String, Object?>? previous = _applied[key];
      if (previous != null) {
        return _json(200, <String, Object?>{'duplicate': true, 'task': previous['task']});
      }

      final int baseRevision = body['base_revision']! as int;
      if (baseRevision != _task.revision) {
        return _json(409, <String, Object?>{
          'reason': _reasonFor().name,
          'current': _task.toJson(),
        });
      }

      final DateTime completedAt =
          DateTime.parse(body['completed_at']! as String).toLocal();
      _task = _task.copyWith(
        status: TaskStatus.completed,
        revision: _task.revision + 1,
        completedAt: completedAt,
      );
      final Map<String, Object?> response = <String, Object?>{
        'duplicate': false,
        'task': _task.toJson(),
      };
      _applied[key] = response;
      return _json(200, response);
    }

    // POST /tasks/{id}/notes
    if (method == 'POST' && path.length == 3 && path[2] == 'notes') {
      _notes.add(_body(options));
      return _json(201, <String, Object?>{'saved': true});
    }

    // POST /demo/tasks/{id}/reassign - stands in for a manager editing the task
    // in Odoo. Not something the app would ever call.
    if (method == 'POST' && path.length == 4 && path[0] == 'demo' && path[3] == 'reassign') {
      final Map<String, Object?> body = _body(options);
      _task = _task.copyWith(
        status: TaskStatus.reassigned,
        revision: _task.revision + 1,
        reassignedToName: body['to_staff_name'] as String?,
        reassignedByName: body['by_name'] as String?,
        reassignedAt: body['at'] is String
            ? DateTime.parse(body['at']! as String).toLocal()
            : _clock(),
      );
      return _json(200, _task.toJson());
    }

    return _json(404, <String, Object?>{'error': 'no route for $method ${options.path}'});
  }

  @override
  void close({bool force = false}) {}

  Map<String, Object?> _body(RequestOptions options) {
    final Object? data = options.data;
    if (data is Map) {
      return data.cast<String, Object?>();
    }
    return <String, Object?>{};
  }

  ConflictReason _reasonFor() => switch (_task.status) {
        TaskStatus.reassigned => ConflictReason.reassigned,
        TaskStatus.completed => ConflictReason.alreadyCompleted,
        TaskStatus.assigned => ConflictReason.staleRevision,
      };

  ResponseBody _json(int statusCode, Map<String, Object?> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }
}
