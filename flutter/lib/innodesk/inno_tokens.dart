// InnoDesk design tokens. Same family as Innobrains' AgroPOS V2: a solid brand sidebar, white
// header and panels with 1 px borders, compact controls, Lucide icons and Inter. InnoDesk's brand
// is navy + cobalt (innodesk/branding/kit/08_Developer). No glass, glows or decorative gradients.
import 'package:flutter/material.dart';

abstract final class InnoColors {
  // Brand
  static const primary = Color(0xFF245BEB);
  static const primaryHover = Color(0xFF1D4ED8);
  static const primaryDark = Color(0xFF1A44B8);
  static const primarySoft = Color(0xFF4F7DF5);
  static const primarySurface = Color(0xFFEEF3FF);
  static const navy = Color(0xFF14213D);

  // Sidebar / brand bands (solid navy)
  static const ink = Color(0xFF0E1A36);
  static const ink2 = Color(0xFF112042);
  static const inkRaised = Color(0xFF1A2B52);
  static const inkLine = Color(0xFF22345E);
  static const onInk = Color(0xFFFFFFFF);
  static const onInkMuted = Color(0xFFA9B6D3);
  static const onInkSubtle = Color(0xFF7584A8);

  // Light canvas
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF5F7FA);
  static const text = Color(0xFF111827);
  static const muted = Color(0xFF4B5563);
  static const border = Color(0xFFE3E7EE);

  static const success = Color(0xFF15803D);
  static const successBright = Color(0xFF22C55E);
  static const warning = Color(0xFFD97706);
  static const warningText = Color(0xFF92400E);
  static const error = Color(0xFFDC2626);
  static const whatsapp = Color(0xFF15803D);

  // Dark canvas
  static const darkPrimary = Color(0xFF6B98FF);
  static const darkBackground = Color(0xFF0B1220);
  static const darkSidebar = ink;
  static const darkSurface = Color(0xFF111A2E);
  static const darkText = Color(0xFFEEF2F8);
  static const darkMuted = Color(0xFF9CA8C0);
  static const darkBorder = Color(0xFF223049);
}

/// Theme-aware colours and effects.
class InnoPalette {
  final bool dark;
  const InnoPalette(this.dark);

  static InnoPalette of(BuildContext context) =>
      InnoPalette(Theme.of(context).brightness == Brightness.dark);

  Color get primary => dark ? InnoColors.darkPrimary : InnoColors.primary;
  Color get primaryHover =>
      dark ? const Color(0xFF8AAEFF) : InnoColors.primaryHover;
  Color get primarySurface =>
      dark ? const Color(0xFF16244A) : InnoColors.primarySurface;
  Color get background =>
      dark ? InnoColors.darkBackground : InnoColors.background;
  Color get sidebar => InnoColors.ink2;
  Color get surface => dark ? InnoColors.darkSurface : InnoColors.surface;
  Color get surfaceSunken =>
      dark ? const Color(0xFF0D1526) : const Color(0xFFF3F5F9);
  Color get text => dark ? InnoColors.darkText : InnoColors.text;
  Color get muted => dark ? InnoColors.darkMuted : InnoColors.muted;
  Color get subtle => dark ? const Color(0xFF6B7794) : const Color(0xFF6B7280);
  Color get border => dark ? InnoColors.darkBorder : InnoColors.border;
  Color get hairline =>
      dark ? const Color(0xFF1A253B) : const Color(0xFFEEF1F5);
  Color get success => dark ? const Color(0xFF4ADE80) : InnoColors.success;
  Color get warning => InnoColors.warning;
  Color get warningText =>
      dark ? const Color(0xFFFBBF24) : InnoColors.warningText;
  Color get error => InnoColors.error;
  Color get hover => dark ? const Color(0xFF16213A) : const Color(0xFFF3F6FB);

  /// Panels: a hairline shadow under the border.
  List<BoxShadow> get softShadow => dark
      ? const []
      : const [
          BoxShadow(
              color: Color(0x0A111827), blurRadius: 3, offset: Offset(0, 1)),
        ];

  /// Popovers and dialogs.
  List<BoxShadow> get liftShadow => dark
      ? const [
          BoxShadow(
              color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10)),
        ]
      : const [
          BoxShadow(
              color: Color(0x1F111827), blurRadius: 24, offset: Offset(0, 10)),
        ];

  List<BoxShadow> get primaryGlow => [
        BoxShadow(
            color: InnoColors.primary.withOpacity(dark ? 0.35 : 0.22),
            blurRadius: 8,
            offset: const Offset(0, 3)),
      ];

  /// Primary button: a barely-there vertical gradient keeps it from looking flat.
  LinearGradient get primaryFill => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2A62F0), Color(0xFF2152DD)],
      );

  /// Sign-in button (as AgroPOS' sign-in: brand dark to brand).
  LinearGradient get hero => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [InnoColors.ink2, InnoColors.primary],
      );
}

/// 4-point spacing.
abstract final class InnoSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
}

abstract final class InnoRadius {
  static const double control = 8;
  static const double card = 12;
  static const double hero = 12;
  static const double dialog = 16;
}

abstract final class InnoMotionSpec {
  static const fast = Duration(milliseconds: 140);
  static const medium = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 420);
  static const Curve ease = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;
}

/// Type scale: Inter throughout (bundled, SIL OFL).
abstract final class InnoType {
  static const String family = 'Inter';
  static const String display = 'Inter';
  static const List<String> fallback = ['Segoe UI'];
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle _t(double size, FontWeight w, Color c,
          {double? height, double spacing = 0}) =>
      TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: size,
          fontWeight: w,
          height: height,
          letterSpacing: spacing,
          color: c);

  static TextStyle hero(Color c) =>
      _t(20, FontWeight.w700, c, spacing: -0.4, height: 1.2);
  static TextStyle pageTitle(Color c) =>
      _t(18, FontWeight.w700, c, spacing: -0.3, height: 1.2);
  static TextStyle cardTitle(Color c) =>
      _t(14, FontWeight.w600, c, spacing: -0.1);
  static TextStyle label(Color c) => _t(13, FontWeight.w400, c, height: 1.4);
  static TextStyle labelStrong(Color c) => _t(13, FontWeight.w600, c);
  static TextStyle support(Color c) => _t(12, FontWeight.w400, c, height: 1.4);
  static TextStyle overline(Color c) =>
      _t(10.5, FontWeight.w600, c, spacing: 0.9);
  static TextStyle deviceId(Color c, {double size = 32}) => TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: 1.15,
      color: c,
      fontFeatures: tabular);
}
