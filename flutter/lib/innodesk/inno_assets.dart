// Brand kit assets for Flutter (copied into flutter/assets/innodesk by
// innodesk/scripts/apply_branding.py).
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'inno_tokens.dart';

/// Icons from the kit's 24-unit outline set (04_UI_Icons). The SVG strokes are recoloured with
/// [color] (default: current text colour) so one set serves light and dark themes.
class InnoIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  const InnoIcon(this.name, {super.key, this.size = 18, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? InnoPalette.of(context).text;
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
  Widget build(BuildContext context) => SvgPicture.asset(
      'assets/innodesk/app_icon.svg',
      width: size,
      height: size);
}
