import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

const deskNavy = Color(0xFF203958);

ThemeData desktopTheme(Brightness mode) {
  final dark = mode == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF235B93), brightness: mode).copyWith(
    primary: dark ? const Color(0xFF9AC3F3) : const Color(0xFF235B93),
    onPrimary: dark ? const Color(0xFF162738) : Colors.white,
    surface: dark ? const Color(0xFF202225) : Colors.white,
    onSurface: dark ? const Color(0xFFEDEFF2) : const Color(0xFF202327),
    onSurfaceVariant: dark ? const Color(0xFFB7BEC7) : const Color(0xFF525A62),
    outlineVariant: dark ? const Color(0xFF54585D) : const Color(0xFFCDD1D6),
  );
  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: scheme.outlineVariant),
  );
  return ThemeData(
    colorScheme: scheme, brightness: mode, fontFamily: 'Segoe UI',
    scaffoldBackgroundColor: dark ? const Color(0xFF25272A) : const Color(0xFFF4F5F6),
    dividerColor: scheme.outlineVariant,
    inputDecorationTheme: InputDecorationTheme(
      isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      filled: true, fillColor: scheme.surface, border: outline, enabledBorder: outline,
      focusedBorder: outline.copyWith(borderSide: BorderSide(color: scheme.primary, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      minimumSize: const Size(72,34), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    )),
  );
}

class DeskIcon extends StatelessWidget {
  final String name;
  final Color? color;
  final double size;
  const DeskIcon(this.name, {super.key, this.color, this.size = 18});
  @override
  Widget build(BuildContext context) => SvgPicture.asset('assets/icons/$name.svg',
    width: size, height: size, excludeFromSemantics: true,
    colorFilter: ColorFilter.mode(color ?? Theme.of(context).colorScheme.primary, BlendMode.srcIn),
  );
}

// Supply localized labels and the existing canonical clipboard value from the app.
class LocalIdentity extends StatelessWidget {
  final String formattedId, canonicalId, label, copyLabel;
  final ValueChanged<bool> onCopyResult;
  const LocalIdentity({super.key, required this.formattedId, required this.canonicalId,
    required this.label, required this.copyLabel, required this.onCopyResult});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: Theme.of(context).textTheme.bodySmall),
    Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
      SelectableText(formattedId, style: const TextStyle(fontSize: 32, letterSpacing: 1, fontWeight: FontWeight.w600)),
      IconButton(tooltip: copyLabel, icon: const DeskIcon('copy'), onPressed: canonicalId.isEmpty ? null : () async {
        try {
          await Clipboard.setData(ClipboardData(text: canonicalId));
        } on PlatformException {
          if (context.mounted) onCopyResult(false);
          return;
        }
        if (context.mounted) onCopyResult(true);
      }),
    ]),
  ]);
}

// The caller owns each capability value and decides which capabilities are available.
class PermissionOption extends StatelessWidget {
  const PermissionOption({super.key, required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => CheckboxListTile(
    controlAffinity: ListTileControlAffinity.leading,
    dense: true, contentPadding: EdgeInsets.zero, visualDensity: VisualDensity.compact,
    title: Text(label, style: const TextStyle(fontSize: 13)),
    value: value, onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
  );
}
