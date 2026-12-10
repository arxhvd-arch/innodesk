// Brand kit assets for Flutter (copied into flutter/assets/innodesk by
// innodesk/scripts/apply_branding.py).
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'inno_tokens.dart';

/// Icon set: Phosphor (MIT, phosphor_flutter) in the duotone weight - a solid tint behind a
/// 1.5 px outline - which reads richer than plain outlines at small sizes. Names are InnoDesk's own;
/// a name without a mapping falls back to the brand kit's outline SVG (04_UI_Icons).
const Map<String, IconData> kInnoIcons = {
  'home': PhosphorIconsDuotone.house,
  'settings': PhosphorIconsDuotone.gearSix,
  'info': PhosphorIconsDuotone.info,
  'copy': PhosphorIconsDuotone.copy,
  'shield': PhosphorIconsDuotone.shieldCheck,
  'shield-warning': PhosphorIconsDuotone.shieldWarning,
  'verified': PhosphorIconsDuotone.sealCheck,
  'monitor': PhosphorIconsDuotone.monitor,
  'desktop': PhosphorIconsDuotone.desktop,
  'lock': PhosphorIconsDuotone.lockSimple,
  'key': PhosphorIconsDuotone.key,
  'arrow-right': PhosphorIconsBold.arrowRight,
  'mouse': PhosphorIconsDuotone.cursorClick,
  'eye': PhosphorIconsDuotone.eye,
  'folder': PhosphorIconsDuotone.folderOpen,
  'file': PhosphorIconsDuotone.folderOpen,
  'user': PhosphorIconsDuotone.user,
  'staff': PhosphorIconsDuotone.identificationBadge,
  'phone': PhosphorIconsDuotone.phone,
  'whatsapp': PhosphorIconsDuotone.whatsappLogo,
  'chat': PhosphorIconsDuotone.chatCircleDots,
  'close': PhosphorIconsBold.x,
  'power': PhosphorIconsDuotone.power,
  'check': PhosphorIconsBold.check,
  'warning': PhosphorIconsDuotone.warning,
  'clock': PhosphorIconsDuotone.clock,
  'refresh': PhosphorIconsDuotone.arrowsClockwise,
  'clipboard': PhosphorIconsDuotone.clipboardText,
  'volume': PhosphorIconsDuotone.speakerHigh,
  'audio': PhosphorIconsDuotone.speakerHigh,
  'keyboard': PhosphorIconsDuotone.keyboard,
  'sign-in': PhosphorIconsDuotone.signIn,
  'sign-out': PhosphorIconsDuotone.signOut,
  'email': PhosphorIconsDuotone.envelopeSimple,
  'headset': PhosphorIconsDuotone.headset,
  'network': PhosphorIconsDuotone.globeHemisphereEast,
  'devices': PhosphorIconsDuotone.devices,
  'history': PhosphorIconsDuotone.clockCounterClockwise,
  'spinner': PhosphorIconsBold.circleNotch,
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
      return PhosphorIcon(icon,
          size: size + 1, color: c, duotoneSecondaryOpacity: 0.24);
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
