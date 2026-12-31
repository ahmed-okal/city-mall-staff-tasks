import 'package:city_mall_tasks/app.dart';
import 'package:city_mall_tasks/src/data/fake_odoo_api.dart';
import 'package:city_mall_tasks/src/data/sample_data.dart';
import 'package:city_mall_tasks/src/domain/task_assignment.dart';
import 'package:city_mall_tasks/src/state/task_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The test the assessment asks for: a completion made offline, a manager who
/// reassigned the task in Odoo in the meantime, and the connection coming back.
/// The app must report a conflict, not a successful sync.
void main() {
  testWidgets('an offline completion that Odoo has since reassigned is reported as a conflict',
      (WidgetTester tester) async {
    final DateTime now = DateTime(2026, 12, 31, 10, 40);
    final FakeOdooApi api = FakeOdooApi(
      seedTask: sampleAssignment(now: now),
      latency: Duration.zero,
      clock: () => now,
    );
    final TaskController controller = TaskController(
      api: api,
      clock: () => now,
    );

    // A tall phone-shaped window, so the whole screen is laid out and every
    // control is reachable without scrolling.
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(CityMallApp(controller: controller));

    // 1. The demo starts with no connection.
    expect(controller.isOnline, isFalse);
    expect(find.byKey(const ValueKey('banner-offline')), findsOneWidget);

    // 2. The staff member marks the task done while offline.
    await tester.tap(find.byKey(const ValueKey('mark-done')));
    await tester.pumpAndSettle();

    expect(controller.phase, SyncPhase.queued);
    expect(find.byKey(const ValueKey('banner-queued')), findsOneWidget);
    expect(find.textContaining('Marked done at 10:40'), findsOneWidget);
    expect(controller.pending, isNotNull);

    // 3. A manager reassigns the task in Odoo while the device is still offline.
    await tester.tap(find.byKey(const ValueKey('manager-reassign')));
    await tester.pumpAndSettle();

    expect(api.task.status, TaskStatus.reassigned);
    expect(api.task.revision, 4);
    expect(
      controller.phase,
      SyncPhase.queued,
      reason: 'The device cannot know about the reassignment while it is offline.',
    );

    // 4. The connection comes back, so the queued completion is pushed.
    await tester.tap(find.byKey(const ValueKey('connection-switch')));
    await tester.pumpAndSettle();

    // 5. The app reports a conflict, and nothing claims the sync succeeded.
    expect(controller.phase, SyncPhase.conflict);
    expect(find.byKey(const ValueKey('banner-conflict')), findsOneWidget);
    expect(find.byKey(const ValueKey('banner-synced')), findsNothing);
    expect(find.byKey(const ValueKey('banner-queued')), findsNothing);
    expect(find.textContaining('was not applied'), findsOneWidget);
    expect(find.textContaining('Mona Sabry'), findsWidgets);

    // The server keeps the manager's version: the task is not completed and no
    // note has been sent yet.
    expect(api.task.status, TaskStatus.reassigned);
    expect(api.task.completedAt, isNull);
    expect(api.notes, isEmpty);

    // The unsynced change is still on the device, so the staff member can still
    // decide what to do with it.
    expect(controller.pending, isNotNull);
  });
}
