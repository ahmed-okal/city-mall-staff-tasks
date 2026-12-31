import 'package:flutter/material.dart';

import 'app.dart';
import 'src/data/fake_odoo_api.dart';
import 'src/data/sample_data.dart';
import 'src/state/task_controller.dart';

void main() {
  final FakeOdooApi api = FakeOdooApi(seedTask: sampleAssignment());
  final TaskController controller = TaskController(api: api);
  runApp(CityMallApp(controller: controller));
}
