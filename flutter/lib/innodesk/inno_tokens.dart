// InnoDesk design tokens. Values come from the brand kit
// (innodesk/branding/kit/08_Developer/design_tokens.json) and the InnoDesk spec, section 8.
import 'package:flutter/material.dart';

abstract final class InnoColors {
  // Light
  static const primary = Color(0xFF245BEB);
  static const primaryHover = Color(0xFF1D4ED8);
  static const primarySurface = Color(0xFFEEF4FF);
  static const navy = Color(0xFF14213D);
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF5F7FB);
  static const text = Color(0xFF172033);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFD97706);
  static const error = Color(0xFFDC2626);

  // Dark
  static const darkPrimary = Color(0xFF5B8CFF);
  static const darkBackground = Color(0xFF0B1220);
  static const darkSidebar = Color(0xFF101A2D);
  static const darkSurface = Color(0xFF152238);
  static const darkText = Color(0xFFF1F5F9);
  static const darkMuted = Color(0xFF94A3B8);
  static const darkBorder = Color(0xFF26354D);
}

/// Theme-aware colour lookups, so widgets need no brightness checks of their own.
class InnoPalette {
  final bool dark;
  const InnoPalette(this.dark);

  static InnoPalette of(BuildContext context) =>
      InnoPalette(Theme.of(context).brightness == Brightness.dark);

  Color get primary => dark ? InnoColors.darkPrimary : InnoColors.primary;
  Color get primaryHover =>
      dark ? const Color(0xFF7AA2FF) : InnoColors.primaryHover;
  Color get primarySurface =>
      dark ? const Color(0xFF1B2C4A) : InnoColors.primarySurface;
  Color get background =>
      dark ? InnoColors.darkBackground : InnoColors.background;
  Color get sidebar => dark ? InnoColors.darkSidebar : InnoColors.surface;
  Color get surface => dark ? InnoColors.darkSurface : InnoColors.surface;
  Color get text => dark ? InnoColors.darkText : InnoColors.text;
  Color get muted => dark ? InnoColors.darkMuted : InnoColors.muted;
  Color get border => dark ? InnoColors.darkBorder : InnoColors.border;
  Color get success => InnoColors.success;
  Color get warning => InnoColors.warning;
  Color get error => InnoColors.error;
  Color get hover => dark ? const Color(0xFF1C2B45) : const Color(0xFFF1F5F9);
}

/// 8-point spacing with 4 px half steps.
abstract final class InnoSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class InnoRadius {
  static const double control = 6;
  static const double card = 10;
  static const double dialog = 14;
}

/// Type scale (spec section 8). Segoe UI is the Windows system face; Flutter on Windows
/// already defaults to it, the family is named so other platforms fall back sensibly.
abstract final class InnoType {
  static const String family = 'Segoe UI';
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle pageTitle(Color c) => TextStyle(
      fontFamily: family, fontSize: 22, fontWeight: FontWeight.w600, color: c);
  static TextStyle cardTitle(Color c) => TextStyle(
      fontFamily: family, fontSize: 15, fontWeight: FontWeight.w600, color: c);
  static TextStyle label(Color c) =>
      TextStyle(fontFamily: family, fontSize: 13, color: c, height: 1.35);
  static TextStyle labelStrong(Color c) => TextStyle(
      fontFamily: family, fontSize: 13, fontWeight: FontWeight.w600, color: c);
  static TextStyle support(Color c) =>
      TextStyle(fontFamily: family, fontSize: 12, color: c, height: 1.4);
  static TextStyle overline(Color c) => TextStyle(
      fontFamily: family,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.6,
      color: c);
  static TextStyle deviceId(Color c, {double size = 32}) => TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.0,
      color: c,
      fontFeatures: tabular);
}
