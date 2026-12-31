import 'package:flutter/material.dart';

import 'features/task/presentation/pages/task_screen.dart';
import 'features/task/presentation/state/task_controller.dart';

class CityMallApp extends StatelessWidget {
  const CityMallApp({super.key, required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'City Mall Staff',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F6E5C)),
      ),
      home: TaskScreen(controller: controller),
    );
  }
}
