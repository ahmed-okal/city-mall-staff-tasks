import 'package:flutter/material.dart';

/// The visual identity: warm paper, near-black ink, one signal colour, and a
/// neutral ramp that carries hierarchy without extra hues.
///
/// "Wayfinding": the app borrows the language of mall signage, big confident
/// type on warm paper, a single vermilion signal for the one action that
/// matters, and hairline rules instead of boxes inside boxes.
abstract final class InkRamp {
  static const Color base = Color(0xFF14120F);
  static const Color soft = Color(0xFF3D3833);
  static const Color muted = Color(0xFF7C756C);
  static const Color hairline = Color(0xFFE7DFD3);
}

abstract final class Paper {
  static const Color canvas = Color(0xFFFAF7F1);
  static const Color raised = Color(0xFFFFFFFF);
  static const Color sunken = Color(0xFFF3EEE4);
}

abstract final class Signal {
  /// The one strong accent: the primary action, and the live connection dot.
  static const Color accent = Color(0xFFE4572E);
  static const Color onAccent = Color(0xFFFFFFFF);

  // States. Every one is paired with an icon and a word, never colour alone.
  static const Color waitingSurface = Color(0xFFFDEFCE);
  static const Color waitingInk = Color(0xFF6F4600);
  static const Color doneSurface = Color(0xFFDCF0E2);
  static const Color doneInk = Color(0xFF08502F);
  static const Color alertSurface = Color(0xFFFADFD7);
  static const Color alertInk = Color(0xFF8A2A18);

  /// The conflict panel is inverted: dark ink paper, warm text.
  static const Color night = Color(0xFF191510);
  static const Color onNight = Color(0xFFF6EFE3);
  static const Color onNightMuted = Color(0xFFB9AE9C);
}

/// Spacing, radii and the single elevation used in the app.
abstract final class Metrics {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 18;
  static const double xl = 26;
  static const double xxl = 36;

  static const double panel = 26;
  static const double control = 16;
  static const double pill = 999;

  static const List<BoxShadow> lift = <BoxShadow>[
    BoxShadow(
      color: Color(0x12000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}

/// Text styles, defined once so every surface uses the same scale.
abstract final class Type {
  static const TextStyle display = TextStyle(
    fontSize: 30,
    height: 1.12,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.9,
    color: InkRamp.base,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 21,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: InkRamp.base,
  );

  static const TextStyle title = TextStyle(
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: InkRamp.base,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14.5,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: InkRamp.soft,
  );

  static const TextStyle small = TextStyle(
    fontSize: 12.5,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: InkRamp.muted,
  );

  /// Small caps label: the workhorse for structure.
  static const TextStyle label = TextStyle(
    fontSize: 10.5,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
    color: InkRamp.muted,
  );

  static const TextStyle reference = TextStyle(
    fontSize: 11.5,
    height: 1.3,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: InkRamp.muted,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );
}
