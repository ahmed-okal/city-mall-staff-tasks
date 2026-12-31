import 'package:flutter/material.dart';

import 'features/task/presentation/pages/task_screen.dart';
import 'features/task/presentation/state/task_cubit.dart';

class CityMallApp extends StatelessWidget {
  const CityMallApp({super.key, required this.cubit});

  final TaskCubit cubit;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'City Mall Staff',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F6E5C)),
      ),
      home: TaskScreen(cubit: cubit),
    );
  }
}
