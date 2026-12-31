import 'package:city_mall_tasks/app.dart';
import 'package:city_mall_tasks/features/task/domain/entities/task_assignment.dart';
import 'package:city_mall_tasks/features/task/presentation/state/task_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/task_harness.dart';

/// The other half of the demo: the same offline completion, but nothing changed
/// in Odoo while the device was away, so the sync succeeds.
void main() {
  testWidgets('an offline completion is accepted when Odoo still holds the same revision',
      (WidgetTester tester) async {
    final TaskHarness harness = TaskHarness();

    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(CityMallApp(controller: harness.controller));

    await tester.tap(find.byKey(const ValueKey('mark-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('banner-queued')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('connection-switch')));
    await tester.pumpAndSettle();

    expect(harness.controller.phase, SyncPhase.synced);
    expect(find.byKey(const ValueKey('banner-synced')), findsOneWidget);
    expect(find.byKey(const ValueKey('banner-conflict')), findsNothing);
    expect(find.textContaining('Accepted by Odoo'), findsOneWidget);

    expect(harness.api.task.status, TaskStatus.completed);
    expect(harness.api.task.revision, 4);
    expect(harness.api.notes, isEmpty);
    expect(harness.controller.pending, isNull);
  });
}
