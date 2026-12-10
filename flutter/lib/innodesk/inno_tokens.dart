// InnoDesk design tokens: the Navy Desktop kit (innodesk/branding/navy-kit). A native Windows
// look - navy command bar, flat panes with a 1 px neutral border and 4 px corners, solid fills,
// Segoe UI, visible focus. No glass, glows or decorative gradients.
import 'package:flutter/material.dart';

abstract final class InnoColors {
  /// Command bar (both themes).
  static const commandBar = Color(0xFF203958);
  static const commandBarText = Color(0xFFFFFFFF);
  static const commandBarMuted = Color(0xFFC9D6E6);
  static const tabUnderline = Color(0xFF8FBDF0);

  // Light
  static const background = Color(0xFFF4F5F6);
  static const surface = Color(0xFFFFFFFF);
  static const heading = Color(0xFF233F61);
  static const text = Color(0xFF202327);
  static const muted = Color(0xFF525A62);
  static const border = Color(0xFFCDD1D6);
  static const divider = Color(0xFFE3E5E8);
  static const selected = Color(0xFFE8F0F9);
  static const primary = Color(0xFF235B93);
  static const onPrimary = Color(0xFFFFFFFF);
  static const success = Color(0xFF31754C);
  static const warningText = Color(0xFF926200);
  static const warningFill = Color(0xFFFBF3E4);
  static const warningBorder = Color(0xFFE5CF9E);
  static const error = Color(0xFFB3261E);
  static const headerFill = Color(0xFFF0F2F4);

  // Dark
  static const darkBackground = Color(0xFF25272A);
  static const darkSurface = Color(0xFF202225);
  static const darkHeading = Color(0xFFC1D7F2);
  static const darkText = Color(0xFFEDEFF2);
  static const darkMuted = Color(0xFFB7BEC7);
  static const darkBorder = Color(0xFF54585D);
  static const darkDivider = Color(0xFF3C4045);
  static const darkSelected = Color(0xFF324252);
  static const darkPrimary = Color(0xFF9AC3F3);
  static const darkOnPrimary = Color(0xFF162738);
  static const darkSuccess = Color(0xFF8AC9A0);
  static const darkWarningText = Color(0xFFEFC975);
  static const darkWarningFill = Color(0xFF3A3324);
  static const darkWarningBorder = Color(0xFF6E5B2E);
  static const darkError = Color(0xFFF2B8B5);
  static const darkHeaderFill = Color(0xFF2B2E32);

  // Kept for callers outside the InnoDesk views.
  static const navy = commandBar;
  static const whatsapp = success;
}

/// Theme-aware colours.
class InnoPalette {
  final bool dark;
  const InnoPalette(this.dark);

  static InnoPalette of(BuildContext context) =>
      InnoPalette(Theme.of(context).brightness == Brightness.dark);

  Color get background =>
      dark ? InnoColors.darkBackground : InnoColors.background;
  Color get surface => dark ? InnoColors.darkSurface : InnoColors.surface;
  Color get heading => dark ? InnoColors.darkHeading : InnoColors.heading;
  Color get text => dark ? InnoColors.darkText : InnoColors.text;
  Color get muted => dark ? InnoColors.darkMuted : InnoColors.muted;
  Color get border => dark ? InnoColors.darkBorder : InnoColors.border;
  Color get divider => dark ? InnoColors.darkDivider : InnoColors.divider;
  Color get selected => dark ? InnoColors.darkSelected : InnoColors.selected;
  Color get primary => dark ? InnoColors.darkPrimary : InnoColors.primary;
  Color get onPrimary => dark ? InnoColors.darkOnPrimary : InnoColors.onPrimary;
  Color get success => dark ? InnoColors.darkSuccess : InnoColors.success;
  Color get warningText =>
      dark ? InnoColors.darkWarningText : InnoColors.warningText;
  Color get warningFill =>
      dark ? InnoColors.darkWarningFill : InnoColors.warningFill;
  Color get warningBorder =>
      dark ? InnoColors.darkWarningBorder : InnoColors.warningBorder;
  Color get error => dark ? InnoColors.darkError : InnoColors.error;
  Color get headerFill =>
      dark ? InnoColors.darkHeaderFill : InnoColors.headerFill;
  Color get hover => dark ? const Color(0xFF2C3035) : const Color(0xFFF2F4F6);
  Color get pressed => dark ? const Color(0xFF34383D) : const Color(0xFFE7EAED);

  // Names used by older call sites.
  Color get subtle => muted;
  Color get hairline => divider;
  Color get warning => warningText;
  Color get sidebar => InnoColors.commandBar;
  Color get surfaceSunken => headerFill;
  Color get primarySurface => selected;
  Color get primaryHover => primary;
}

/// Spacing at the kit's 1080x720 reference.
abstract final class InnoSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double insetX = 26;
  static const double insetTop = 23;
  static const double gap = 18;
}

abstract final class InnoRadius {
  static const double control = 4;
  static const double card = 4;
  static const double dialog = 4;
}

abstract final class InnoSize {
  static const double commandBar = 49;
  static const double statusBar = 29;
  static const double control = 34;
  static const double row = 39;
}

/// Segoe UI (installed with Windows; never bundled), platform font elsewhere.
abstract final class InnoType {
  static const String family = 'Segoe UI';
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle _t(double size, FontWeight w, Color c, {double? height}) =>
      TextStyle(
          fontFamily: family,
          fontSize: size,
          fontWeight: w,
          height: height,
          color: c);

  /// 18 px semibold pane heading.
  static TextStyle heading(Color c) => _t(18, FontWeight.w600, c, height: 1.25);
  static TextStyle title(Color c) => _t(22, FontWeight.w600, c, height: 1.25);
  static TextStyle subheading(Color c) => _t(14, FontWeight.w600, c);
  static TextStyle body(Color c) => _t(13.5, FontWeight.w400, c, height: 1.35);
  static TextStyle bodyStrong(Color c) =>
      _t(13.5, FontWeight.w600, c, height: 1.35);
  static TextStyle label(Color c) => _t(12, FontWeight.w400, c, height: 1.3);
  static TextStyle status(Color c) => _t(11.5, FontWeight.w400, c);

  /// Device identity: 29-32 px semibold grouped digits.
  static TextStyle deviceId(Color c, {double size = 32}) => TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: FontWeight.w600,
      letterSpacing: 1,
      height: 1.15,
      color: c,
      fontFeatures: tabular);
}
