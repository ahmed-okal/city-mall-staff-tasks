import 'package:flutter/material.dart';

import 'src/state/task_controller.dart';
import 'src/ui/task_screen.dart';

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
