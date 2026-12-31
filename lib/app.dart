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

  /// Warm paper, near-black ink, one signal colour. The type scale and the
  /// spacing are defined once in core/palette.dart so every surface agrees.
  ThemeData _theme() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: Signal.accent,
      surface: Paper.raised,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Paper.canvas,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Paper.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 22,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: InkRamp.base,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: Type.display,
        headlineSmall: Type.headline,
        titleMedium: Type.title,
        bodyMedium: Type.body,
        bodySmall: Type.small,
        labelSmall: Type.label,
      ).apply(bodyColor: InkRamp.soft, displayColor: InkRamp.base),
      dividerTheme: const DividerThemeData(color: InkRamp.hairline, thickness: 1, space: 1),
    );
  }
}
