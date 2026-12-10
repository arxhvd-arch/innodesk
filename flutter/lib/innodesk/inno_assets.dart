// Brand kit assets for Flutter (copied into flutter/assets/innodesk by
// innodesk/scripts/apply_branding.py).
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'inno_tokens.dart';

/// Icon set: Lucide (ISC, lucide_icons_flutter) - the outline family used across Innobrains
/// apps (AgroPOS). Names are InnoDesk's own; a name without a mapping falls back to the brand
/// kit's outline SVG (04_UI_Icons).
const Map<String, IconData> kInnoIcons = {
  'home': LucideIcons.house,
  'settings': LucideIcons.settings,
  'info': LucideIcons.info,
  'copy': LucideIcons.copy,
  'shield': LucideIcons.shieldCheck,
  'shield-warning': LucideIcons.shieldAlert,
  'verified': LucideIcons.badgeCheck,
  'monitor': LucideIcons.monitor,
  'desktop': LucideIcons.monitor,
  'lock': LucideIcons.lock,
  'key': LucideIcons.keyRound,
  'arrow-right': LucideIcons.arrowRight,
  'mouse': LucideIcons.mousePointerClick,
  'eye': LucideIcons.eye,
  'folder': LucideIcons.folderOpen,
  'file': LucideIcons.folderOpen,
  'user': LucideIcons.user,
  'staff': LucideIcons.idCard,
  'phone': LucideIcons.phone,
  'whatsapp': LucideIcons.messageCircle,
  'chat': LucideIcons.messageCircle,
  'close': LucideIcons.x,
  'power': LucideIcons.power,
  'check': LucideIcons.check,
  'check-circle': LucideIcons.circleCheck,
  'warning': LucideIcons.triangleAlert,
  'clock': LucideIcons.clock,
  'refresh': LucideIcons.refreshCw,
  'clipboard': LucideIcons.clipboard,
  'volume': LucideIcons.volume2,
  'audio': LucideIcons.volume2,
  'keyboard': LucideIcons.keyboard,
  'sign-in': LucideIcons.logIn,
  'sign-out': LucideIcons.logOut,
  'email': LucideIcons.mail,
  'headset': LucideIcons.headset,
  'network': LucideIcons.globe,
  'devices': LucideIcons.monitorSmartphone,
  'history': LucideIcons.history,
  'spinner': LucideIcons.loaderCircle,
  'user-check': LucideIcons.userCheck,
  'server': LucideIcons.server,
};

class InnoIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  const InnoIcon(this.name, {super.key, this.size = 18, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? InnoPalette.of(context).text;
    final icon = kInnoIcons[name];
    if (icon != null) {
      return Icon(icon, size: size, color: c);
    }
    return SvgPicture.asset(
      'assets/innodesk/icons/light/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}

/// State illustrations (05_Illustrations), light or dark by theme.
class InnoIllustration extends StatelessWidget {
  final String name;
  final double width;
  const InnoIllustration(this.name, {super.key, this.width = 240});

  @override
  Widget build(BuildContext context) {
    final mode = InnoPalette.of(context).dark ? 'dark' : 'light';
    return SvgPicture.asset(
      'assets/innodesk/illustrations/$mode/$name.svg',
      width: width,
      height: width * 300 / 480,
    );
  }
}

/// Edition logo (icon + wordmark + edition label), light or dark by theme.
class InnoLogo extends StatelessWidget {
  final double height;

  /// All-white logo for cobalt hero surfaces.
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

class InnoAppIcon extends StatelessWidget {
  final double size;
  const InnoAppIcon({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/innodesk/app_icon.svg',
          width: size, height: size);
}
