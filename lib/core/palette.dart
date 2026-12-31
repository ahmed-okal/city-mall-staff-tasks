import 'package:flutter/material.dart';

/// The palette the screen is built from: one calm surface, one accent, and one
/// tone per state. Kept in one place so a state colour is never guessed at the
/// call site.
abstract final class Palette {
  static const Color background = Color(0xFFF6F7F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE4E8E6);
  static const Color ink = Color(0xFF14201D);
  static const Color inkMuted = Color(0xFF5F6E69);
  static const Color accent = Color(0xFF0F6E5C);
  static const Color demoSurface = Color(0xFFF0F2F1);

  // Waiting to sync.
  static const Color waitingSurface = Color(0xFFFFF5E1);
  static const Color waitingInk = Color(0xFF7A4E00);

  // Done and accepted.
  static const Color doneSurface = Color(0xFFE4F3EA);
  static const Color doneInk = Color(0xFF0B5137);

  // Conflict.
  static const Color conflictSurface = Color(0xFFFCEBE9);
  static const Color conflictInk = Color(0xFF8A2A22);
}

/// Spacing and radius, so the rhythm is the same on every screen.
abstract final class Gaps {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 22;
  static const double radius = 18;
}
