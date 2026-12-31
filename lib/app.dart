import 'package:flutter/material.dart';

import 'core/palette.dart';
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
      theme: _theme(),
      home: TaskScreen(cubit: cubit),
    );
  }

  /// Calm by default: one neutral background, white panels, a single accent,
  /// and a type scale with enough contrast between a heading and a footnote.
  ThemeData _theme() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: Palette.accent,
      surface: Palette.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Palette.background,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Palette.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Palette.ink,
          letterSpacing: -0.2,
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 22, letterSpacing: -0.3),
        titleSmall: TextStyle(fontSize: 14),
        bodyMedium: TextStyle(fontSize: 14),
        bodySmall: TextStyle(fontSize: 12.5),
        labelSmall: TextStyle(fontSize: 11),
        labelMedium: TextStyle(fontSize: 12),
      ).apply(
        bodyColor: Palette.ink,
        displayColor: Palette.ink,
      ),
    );
  }
}
