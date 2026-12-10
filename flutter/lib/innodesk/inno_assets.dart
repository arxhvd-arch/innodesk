// InnoDesk assets for Flutter: the Navy Desktop kit's line icons and app mark
// (flutter/assets/innodesk/navy, from innodesk/branding/navy-kit), plus the brand kit's logos.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'inno_tokens.dart';

/// InnoDesk icon names -> the kit's 24-unit line glyphs (assets/innodesk/navy/icons).
const Map<String, String> kInnoIcons = {
  'home': 'screen',
  'monitor': 'screen',
  'desktop': 'screen',
  'screen': 'screen',
  'settings': 'settings',
  'info': 'info',
  'copy': 'copy',
  'shield': 'shield',
  'shield-warning': 'warning',
  'verified': 'shield',
  'lock': 'lock',
  'key': 'key',
  'arrow-right': 'connect',
  'connect': 'connect',
  'mouse': 'control',
  'control': 'control',
  'eye': 'view',
  'view': 'view',
  'folder': 'files',
  'file': 'files',
  'files': 'files',
  'phone': 'phone',
  'whatsapp': 'chat',
  'chat': 'chat',
  'close': 'close',
  'power': 'exit',
  'sign-out': 'exit',
  'sign-in': 'open',
  'check': 'check',
  'warning': 'warning',
  'clock': 'clock',
  'clipboard': 'clipboard',
  'volume': 'sound',
  'audio': 'sound',
  'network': 'network',
  'history': 'history',
  'search': 'search',
  'stop': 'stop',
  'user': 'screen',
  'staff': 'key',
};

/// Line icon from the kit, recoloured with [color] (default: primary).
class InnoIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  const InnoIcon(this.name, {super.key, this.size = 18, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? InnoPalette.of(context).primary;
    final kit = kInnoIcons[name];
    return SvgPicture.asset(
      kit != null
          ? 'assets/innodesk/navy/icons/$kit.svg'
          : 'assets/innodesk/icons/light/$name.svg',
      width: size,
      height: size,
      excludeFromSemantics: true,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}

/// The InnoDesk desktop mark (two screens), full colour.
class InnoAppIcon extends StatelessWidget {
  final double size;
  const InnoAppIcon({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/innodesk/navy/innodesk.svg',
          width: size, height: size, excludeFromSemantics: true);
}

/// Edition logo from the brand kit (icon + wordmark), light or dark by theme.
class InnoLogo extends StatelessWidget {
  final double height;
  final bool onDark;
  const InnoLogo({super.key, this.height = 36, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    if (onDark) {
      return SvgPicture.asset('assets/innodesk/logo_white.svg', height: height);
    }
    final mode = InnoPalette.of(context).dark ? 'dark' : 'light';
    return SvgPicture.asset('assets/innodesk/logo_$mode.svg', height: height);
  }
}
