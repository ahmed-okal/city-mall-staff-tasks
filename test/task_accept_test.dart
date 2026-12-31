import 'package:city_mall_tasks/app.dart';
import 'package:city_mall_tasks/src/data/fake_odoo_api.dart';
import 'package:city_mall_tasks/src/data/sample_data.dart';
import 'package:city_mall_tasks/src/domain/task_assignment.dart';
import 'package:city_mall_tasks/src/state/task_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The other half of the demo: the same offline completion, but nothing changed
/// in Odoo while the device was away, so the sync succeeds.
void main() {
  testWidgets('an offline completion is accepted when Odoo still holds the same revision',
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

    await tester.tap(find.byKey(const ValueKey('mark-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('banner-queued')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('connection-switch')));
    await tester.pumpAndSettle();

    expect(controller.phase, SyncPhase.synced);
    expect(find.byKey(const ValueKey('banner-synced')), findsOneWidget);
    expect(find.byKey(const ValueKey('banner-conflict')), findsNothing);
    expect(find.textContaining('Accepted by Odoo'), findsOneWidget);

    expect(api.task.status, TaskStatus.completed);
    expect(api.task.revision, 4);
    expect(api.notes, isEmpty);
    expect(controller.pending, isNull);
  });
}
