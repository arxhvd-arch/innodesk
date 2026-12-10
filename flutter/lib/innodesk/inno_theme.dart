// Applies the InnoDesk look on top of upstream's ThemeData (MyTheme.lightTheme / darkTheme in
// common.dart wrap their definitions with these functions), so every window - main, remote
// session, file transfer, connection manager - shares one palette.
import 'package:flutter/material.dart';

import 'inno_tokens.dart';

ThemeData innoApplyLight(ThemeData base) =>
    _apply(base, const InnoPalette(false));
ThemeData innoApplyDark(ThemeData base) =>
    _apply(base, const InnoPalette(true));

ThemeData _apply(ThemeData base, InnoPalette p) {
  final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(InnoRadius.control));
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(InnoRadius.control),
    borderSide: BorderSide(color: p.border),
  );
  final scheme = base.colorScheme.copyWith(
    primary: p.primary,
    secondary: p.primary,
    surface: p.surface,
    background: p.background,
    error: p.error,
    onPrimary: Colors.white,
  );
  return base.copyWith(
    colorScheme: scheme,
    primaryColor: p.primary,
    scaffoldBackgroundColor: p.background,
    canvasColor: p.surface,
    dialogBackgroundColor: p.surface,
    dividerColor: p.border,
    hoverColor: p.hover,
    hintColor: p.muted,
    textTheme: base.textTheme.apply(
      fontFamily: InnoType.family,
      fontFamilyFallback: InnoType.fallback,
      bodyColor: p.text,
      displayColor: p.text,
    ),
    dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: p.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(InnoRadius.dialog),
        side: BorderSide(color: p.border),
      ),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      filled: true,
      fillColor: p.surface,
      isDense: true,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.primary, width: 1.5)),
      hintStyle: TextStyle(color: p.muted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.resolveWith((s) {
          if (s.contains(MaterialState.disabled)) {
            return p.primary.withOpacity(0.4);
          }
          if (s.contains(MaterialState.hovered) ||
              s.contains(MaterialState.pressed)) {
            return p.primaryHover;
          }
          return p.primary;
        }),
        foregroundColor: const MaterialStatePropertyAll(Colors.white),
        elevation: const MaterialStatePropertyAll(0),
        shape: MaterialStatePropertyAll(controlShape),
        textStyle: const MaterialStatePropertyAll(TextStyle(
            fontFamily: InnoType.family,
            fontWeight: FontWeight.w600,
            fontSize: 13)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: p.surface,
        foregroundColor: p.text,
        side: BorderSide(color: p.border),
        shape: controlShape,
        textStyle: const TextStyle(
            fontFamily: InnoType.family,
            fontWeight: FontWeight.w600,
            fontSize: 13),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style:
          TextButton.styleFrom(foregroundColor: p.primary, shape: controlShape),
    ),
    popupMenuTheme: base.popupMenuTheme.copyWith(
      color: p.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: p.border),
        borderRadius: BorderRadius.circular(InnoRadius.card),
      ),
    ),
    tooltipTheme: base.tooltipTheme.copyWith(
      decoration: BoxDecoration(
        color: InnoColors.navy,
        borderRadius: BorderRadius.circular(InnoRadius.control),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12),
    ),
    tabBarTheme: base.tabBarTheme.copyWith(labelColor: p.text),
    focusColor: p.primary.withOpacity(0.18),
  );
}
