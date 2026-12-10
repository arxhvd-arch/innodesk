// Applies the InnoDesk look (Navy Desktop kit) on top of upstream's ThemeData (MyTheme.lightTheme
// / darkTheme in common.dart wrap their definitions with these functions), so every window - main,
// remote session, file transfer, connection manager - shares one palette.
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
    onPrimary: p.onPrimary,
    secondary: p.primary,
    surface: p.surface,
    onSurface: p.text,
    background: p.background,
    error: p.error,
    outline: p.border,
    outlineVariant: p.border,
  );
  const buttonText = TextStyle(
      fontFamily: InnoType.family, fontWeight: FontWeight.w400, fontSize: 13.5);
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
      bodyColor: p.text,
      displayColor: p.text,
    ),
    dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: p.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(InnoRadius.dialog),
        side: BorderSide(color: p.border),
      ),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      filled: true,
      fillColor: p.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.primary, width: 2)),
      hintStyle: TextStyle(color: p.muted),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
      side: BorderSide(color: p.muted, width: 1.4),
      fillColor: MaterialStateProperty.resolveWith((s) =>
          s.contains(MaterialState.selected) ? p.primary : Colors.transparent),
      checkColor: MaterialStatePropertyAll(p.onPrimary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.resolveWith((s) =>
            s.contains(MaterialState.disabled)
                ? p.primary.withOpacity(0.45)
                : p.primary),
        foregroundColor: MaterialStatePropertyAll(p.onPrimary),
        overlayColor: MaterialStatePropertyAll(Colors.black.withOpacity(0.08)),
        elevation: const MaterialStatePropertyAll(0),
        minimumSize: const MaterialStatePropertyAll(Size(72, InnoSize.control)),
        shape: MaterialStatePropertyAll(controlShape),
        textStyle: const MaterialStatePropertyAll(buttonText),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: p.surface,
        foregroundColor: p.text,
        side: BorderSide(color: p.border),
        minimumSize: const Size(72, InnoSize.control),
        shape: controlShape,
        textStyle: buttonText,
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
        color: InnoColors.commandBar,
        borderRadius: BorderRadius.circular(InnoRadius.control),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12),
    ),
    tabBarTheme: base.tabBarTheme.copyWith(labelColor: p.text),
    focusColor: p.primary.withOpacity(0.22),
  );
}
