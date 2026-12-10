// InnoDesk design tokens: brand kit colours (innodesk/branding/kit/08_Developer) with a soft
// visual language - tinted canvas, borderless surfaces lifted by diffuse navy shadows, generous
// radii, one cobalt "hero" gradient per screen.
import 'package:flutter/material.dart';

abstract final class InnoColors {
  // Brand (light)
  static const primary = Color(0xFF245BEB);
  static const primaryHover = Color(0xFF1D4ED8);
  static const primarySoft = Color(0xFF4F7DF5);
  static const primarySurface = Color(0xFFEEF4FF);
  static const navy = Color(0xFF14213D);
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF3F6FC);
  static const text = Color(0xFF172033);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFD97706);
  static const error = Color(0xFFDC2626);
  static const whatsapp = Color(0xFF16A34A);

  // Brand (dark)
  static const darkPrimary = Color(0xFF5B8CFF);
  static const darkBackground = Color(0xFF0B1220);
  static const darkSidebar = Color(0xFF101A2D);
  static const darkSurface = Color(0xFF152238);
  static const darkText = Color(0xFFF1F5F9);
  static const darkMuted = Color(0xFF94A3B8);
  static const darkBorder = Color(0xFF26354D);
}

/// Theme-aware colours and effects.
class InnoPalette {
  final bool dark;
  const InnoPalette(this.dark);

  static InnoPalette of(BuildContext context) =>
      InnoPalette(Theme.of(context).brightness == Brightness.dark);

  Color get primary => dark ? InnoColors.darkPrimary : InnoColors.primary;
  Color get primaryHover =>
      dark ? const Color(0xFF7AA2FF) : InnoColors.primaryHover;
  Color get primarySurface =>
      dark ? const Color(0xFF1A2B4B) : InnoColors.primarySurface;
  Color get background =>
      dark ? InnoColors.darkBackground : InnoColors.background;
  Color get sidebar => dark ? InnoColors.darkSidebar : InnoColors.background;
  Color get surface => dark ? InnoColors.darkSurface : InnoColors.surface;
  Color get surfaceSunken =>
      dark ? const Color(0xFF0F1A2E) : const Color(0xFFF4F7FC);
  Color get text => dark ? InnoColors.darkText : InnoColors.text;
  Color get muted => dark ? InnoColors.darkMuted : InnoColors.muted;
  Color get subtle => dark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
  Color get border => dark ? InnoColors.darkBorder : InnoColors.border;
  Color get hairline => dark ? const Color(0xFF1E2C45) : const Color(0xFFEDF1F7);
  Color get success => InnoColors.success;
  Color get warning => InnoColors.warning;
  Color get error => InnoColors.error;
  Color get hover => dark ? const Color(0xFF1C2B45) : const Color(0xFFE9EEF8);

  /// Diffuse, navy-tinted elevation instead of borders.
  List<BoxShadow> get softShadow => dark
      ? const [
          BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 10)),
        ]
      : const [
          BoxShadow(color: Color(0x0F14213D), blurRadius: 28, offset: Offset(0, 10)),
          BoxShadow(color: Color(0x0814213D), blurRadius: 4, offset: Offset(0, 1)),
        ];

  List<BoxShadow> get liftShadow => dark
      ? const [
          BoxShadow(color: Color(0x55000000), blurRadius: 28, offset: Offset(0, 14)),
        ]
      : const [
          BoxShadow(color: Color(0x1A14213D), blurRadius: 32, offset: Offset(0, 14)),
          BoxShadow(color: Color(0x0A14213D), blurRadius: 6, offset: Offset(0, 2)),
        ];

  /// Glow under primary buttons.
  List<BoxShadow> get primaryGlow => [
        BoxShadow(
            color: primary.withOpacity(dark ? 0.35 : 0.30),
            blurRadius: 18,
            offset: const Offset(0, 8)),
      ];

  /// The one brand gradient (hero surfaces only).
  LinearGradient get hero => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1F4FD8), Color(0xFF3B6EF2), Color(0xFF5B8CFF)],
        stops: [0.0, 0.55, 1.0],
      );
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
  static const double control = 10;
  static const double card = 16;
  static const double hero = 20;
  static const double dialog = 18;
}

/// Type scale. Segoe UI is the Windows UI face.
abstract final class InnoType {
  static const String family = 'Segoe UI';
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle pageTitle(Color c) => TextStyle(
      fontFamily: family,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: c);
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
      letterSpacing: 0.8,
      color: c);
  static TextStyle deviceId(Color c, {double size = 32}) => TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      color: c,
      fontFeatures: tabular);
}
