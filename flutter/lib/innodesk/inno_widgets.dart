// Shared InnoDesk UI building blocks (compact, AgroPOS-family style). Presentational only: no FFI
// calls, so they can be rendered in widget tests (see flutter/test/innodesk_preview_test.dart).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_motion.dart';
import 'inno_tokens.dart';

/// Panel: white, 1 px border, 12 px radius, optional compact header with a divider.
class InnoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final String? title;
  final String? subtitle;
  final String? icon;
  final Widget? trailing;
  final bool expand;
  const InnoCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.expand = false,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final body = Padding(padding: padding, child: child);
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(InnoRadius.card),
        border: Border.all(color: p.border),
        boxShadow: p.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(children: [
                if (icon != null) ...[
                  InnoIconTile(icon!, size: 28, soft: true),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title!, style: InnoType.cardTitle(p.text)),
                        if (subtitle != null)
                          Text(subtitle!,
                              style: InnoType.support(p.muted)
                                  .copyWith(fontSize: 11.5)),
                      ]),
                ),
                if (trailing != null) trailing!,
              ]),
            ),
            Divider(height: 1, thickness: 1, color: p.hairline),
          ],
          if (expand) Expanded(child: body) else body,
        ],
      ),
    );
  }
}

/// Icon in a small rounded square: tinted ([soft]) or solid brand.
class InnoIconTile extends StatelessWidget {
  final String icon;
  final double size;
  final bool soft;
  final Color? color;
  const InnoIconTile(this.icon,
      {super.key, this.size = 32, this.soft = true, this.color});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final c = color ?? p.primary;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: soft ? c.withOpacity(p.dark ? 0.16 : 0.09) : c,
        borderRadius: BorderRadius.circular(size * 0.26),
      ),
      child: InnoIcon(icon, size: size * 0.52, color: soft ? c : Colors.white),
    );
  }
}

/// Faint InnoDesk mark; kept for API compatibility (not drawn by the compact design).
class InnoMarkPainter extends CustomPainter {
  final Color color;
  const InnoMarkPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {}
  @override
  bool shouldRepaint(covariant InnoMarkPainter old) => false;
}

/// Solid navy brand surface.
class InnoHero extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? radius;
  final bool mark;
  const InnoHero(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(InnoSpace.lg),
      this.radius,
      this.mark = false});

  @override
  Widget build(BuildContext context) => InnoAurora(
        radius: radius ?? BorderRadius.circular(InnoRadius.hero),
        child: Padding(padding: padding, child: child),
      );
}

/// Connection / readiness states shown to people. Each maps to a real signal (inno_live.dart).
enum InnoConnState {
  initializing,
  connectingToServer,
  ready,
  serverUnavailable,
  serviceStopped,
  notConfigured,
}

/// Is an incoming request from signed-in Innobrains staff? (Quick Support, see inno_account.dart.)
enum InnoVerifyState { checking, verified, notVerified, unavailable }

extension InnoConnStateText on InnoConnState {
  String get label => switch (this) {
        InnoConnState.initializing => 'Starting',
        InnoConnState.connectingToServer => 'Connecting',
        InnoConnState.ready => 'Ready for support',
        InnoConnState.serverUnavailable => 'Server unavailable',
        InnoConnState.serviceStopped => 'Incoming access off',
        InnoConnState.notConfigured => 'Server not configured',
      };

  String get detail => switch (this) {
        InnoConnState.initializing => 'Preparing this device.',
        InnoConnState.connectingToServer =>
          'Registering this device with the Innobrains server.',
        InnoConnState.ready =>
          'Registered with the Innobrains server. This device can receive support requests.',
        InnoConnState.serverUnavailable =>
          'Check the internet connection. InnoDesk keeps retrying automatically.',
        InnoConnState.serviceStopped =>
          'Start the service to receive support requests.',
        InnoConnState.notConfigured =>
          'This build has no server configured. Contact Innobrains support.',
      };

  Color color(InnoPalette p) => switch (this) {
        InnoConnState.ready => p.success,
        InnoConnState.initializing ||
        InnoConnState.connectingToServer =>
          p.warning,
        _ => p.error,
      };

  bool get live =>
      this == InnoConnState.ready || this == InnoConnState.connectingToServer;
}

class InnoStatusDot extends StatelessWidget {
  final Color color;
  final double size;
  final bool halo;
  const InnoStatusDot(this.color,
      {super.key, this.size = 8, this.halo = false});

  @override
  Widget build(BuildContext context) =>
      InnoPulseDot(color, size: size, pulse: halo);
}

/// Status chip. [onHero] renders it on the navy surfaces.
class InnoStatusPill extends StatelessWidget {
  final InnoConnState state;
  final bool onHero;
  const InnoStatusPill(this.state, {super.key, this.onHero = false});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final c = onHero && state == InnoConnState.ready
        ? InnoColors.successBright
        : state.color(p);
    return Tooltip(
      message: state.detail,
      child: AnimatedContainer(
        duration: InnoMotionSpec.medium,
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: onHero
              ? const Color(0x1AFFFFFF)
              : c.withOpacity(p.dark ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          InnoPulseDot(c, size: 7, pulse: state.live),
          const SizedBox(width: 7),
          AnimatedSwitcher(
            duration: InnoMotionSpec.medium,
            child: Text(state.label,
                key: ValueKey(state),
                style: InnoType.support(onHero ? InnoColors.onInk : c)
                    .copyWith(fontWeight: FontWeight.w600, fontSize: 11.5)),
          ),
        ]),
      ),
    );
  }
}

/// Small chip (e.g. "Not verified").
class InnoChip extends StatelessWidget {
  final String label;
  final String? icon;
  final Color color;
  final bool spin;
  const InnoChip(this.label,
      {super.key, this.icon, required this.color, this.spin = false});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    Widget? ic = icon == null ? null : InnoIcon(icon!, size: 12, color: color);
    if (ic != null && spin) ic = InnoSpin(child: ic);
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(p.dark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (ic != null) ...[ic, const SizedBox(width: 5)],
        Text(label,
            style: InnoType.support(color)
                .copyWith(fontWeight: FontWeight.w600, fontSize: 11.5)),
      ]),
    );
  }
}

/// Shared hover / press behaviour for buttons.
class _Pressable extends StatefulWidget {
  final VoidCallback? onTap;
  final Widget Function(bool hover, bool pressed) builder;
  final String? semantics;
  const _Pressable(
      {required this.onTap, required this.builder, this.semantics});

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semantics,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() {
          _hover = false;
          _down = false;
        }),
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapUp: enabled ? (_) => setState(() => _down = false) : null,
          onTapCancel: () => setState(() => _down = false),
          child: AnimatedScale(
            scale: _down ? 0.98 : 1,
            duration: const Duration(milliseconds: 100),
            child: widget.builder(_hover && enabled, _down),
          ),
        ),
      ),
    );
  }
}

/// Primary call to action: solid cobalt.
class InnoPrimaryButton extends StatelessWidget {
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final double height;
  final bool busy;
  final bool brand; // navy-to-cobalt (sign-in)
  const InnoPrimaryButton(
      {super.key,
      required this.label,
      this.icon,
      this.onPressed,
      this.height = 38,
      this.busy = false,
      this.brand = false});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final enabled = onPressed != null;
    final arrow = icon == 'arrow-right';
    return _Pressable(
      onTap: onPressed,
      semantics: label,
      builder: (hover, _) => AnimatedContainer(
        duration: InnoMotionSpec.fast,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: brand ? p.hero : (hover ? null : p.primaryFill),
          color: brand ? null : (hover ? InnoColors.primaryDark : null),
          borderRadius: BorderRadius.circular(InnoRadius.control),
          boxShadow: enabled ? p.primaryGlow : null,
        ),
        foregroundDecoration: enabled
            ? null
            : BoxDecoration(
                color: p.surface.withOpacity(0.45),
                borderRadius: BorderRadius.circular(InnoRadius.control)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy) ...[
              const InnoSpin(
                  child: InnoIcon('spinner', size: 15, color: Colors.white)),
              const SizedBox(width: 8),
            ] else if (icon != null && !arrow) ...[
              InnoIcon(icon!, size: 15, color: Colors.white),
              const SizedBox(width: 8),
            ],
            Text(label, style: InnoType.labelStrong(Colors.white)),
            if (arrow)
              AnimatedPadding(
                duration: InnoMotionSpec.fast,
                padding: EdgeInsets.only(left: hover ? 10 : 7),
                child: const InnoIcon('arrow-right',
                    size: 15, color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }
}

/// Secondary button: outlined neutral, or tinted with [color]; white on navy with [onHero].
class InnoSoftButton extends StatelessWidget {
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final Color? color;
  final double height;
  final bool onHero;
  const InnoSoftButton(
      {super.key,
      required this.label,
      this.icon,
      this.onPressed,
      this.color,
      this.height = 36,
      this.onHero = false});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return _Pressable(
      onTap: onPressed,
      semantics: label,
      builder: (hover, _) {
        final Color fg;
        final Color bg;
        final Color? line;
        if (onHero) {
          fg = InnoColors.ink;
          bg = hover ? const Color(0xFFE8EEFF) : Colors.white;
          line = null;
        } else if (color != null) {
          fg = color!;
          bg = color!.withOpacity(
              hover ? (p.dark ? 0.20 : 0.12) : (p.dark ? 0.12 : 0.06));
          line = color!.withOpacity(0.30);
        } else {
          fg = p.text;
          bg = hover ? p.hover : p.surface;
          line = p.border;
        }
        return AnimatedContainer(
          duration: InnoMotionSpec.fast,
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(InnoRadius.control),
            border: line == null ? null : Border.all(color: line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                InnoIcon(icon!, size: 15, color: fg),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: InnoType.labelStrong(fg)),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Square icon button with tooltip, hover and press states.
class InnoIconButton extends StatelessWidget {
  final String icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final bool onHero;
  final Color? color;
  final bool outlined;
  const InnoIconButton(
      {super.key,
      required this.icon,
      required this.tooltip,
      this.onPressed,
      this.size = 32,
      this.onHero = false,
      this.color,
      this.outlined = false});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: _Pressable(
        onTap: onPressed,
        semantics: tooltip,
        builder: (hover, _) => AnimatedContainer(
          duration: InnoMotionSpec.fast,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: onHero
                ? Colors.white.withOpacity(hover ? 0.16 : 0.0)
                : (hover
                    ? p.hover
                    : (outlined ? p.surface : Colors.transparent)),
            borderRadius: BorderRadius.circular(InnoRadius.control),
            border: outlined ? Border.all(color: p.border) : null,
          ),
          child: InnoIcon(icon,
              size: 16,
              color: color ??
                  (onHero
                      ? InnoColors.onInkMuted
                      : (hover ? p.text : p.muted))),
        ),
      ),
    );
  }
}

/// On/off switch.
class InnoSwitch extends StatelessWidget {
  final bool value;
  final bool enabled;
  const InnoSwitch({super.key, required this.value, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: AnimatedContainer(
        duration: InnoMotionSpec.medium,
        curve: InnoMotionSpec.ease,
        width: 34,
        height: 20,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: value
              ? p.primary
              : (p.dark ? const Color(0xFF2A3650) : const Color(0xFFCBD2DD)),
          borderRadius: BorderRadius.circular(999),
        ),
        child: AnimatedAlign(
          duration: InnoMotionSpec.medium,
          curve: InnoMotionSpec.spring,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 15,
            height: 15,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: Color(0x33111827),
                    blurRadius: 2,
                    offset: Offset(0, 1))
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Permission row: icon, label, detail, switch.
class InnoChoiceTile extends StatelessWidget {
  final String icon;
  final String label;
  final String? detail;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;
  final bool checkmark;
  final bool vertical;
  final bool onCanvas;
  const InnoChoiceTile({
    super.key,
    required this.icon,
    required this.label,
    this.detail,
    required this.selected,
    this.onTap,
    this.enabled = true,
    this.checkmark = false,
    this.vertical = false,
    this.onCanvas = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final sel = selected;
    return _Pressable(
      onTap: enabled ? onTap : null,
      semantics: label,
      builder: (hover, _) => AnimatedContainer(
        duration: InnoMotionSpec.fast,
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        decoration: BoxDecoration(
          color: hover ? p.hover : p.surface,
          borderRadius: BorderRadius.circular(InnoRadius.control + 2),
          border:
              Border.all(color: sel ? p.primary.withOpacity(0.5) : p.border),
        ),
        child: Row(children: [
          InnoIconTile(icon,
              size: 30, soft: true, color: sel ? p.primary : p.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: InnoType.labelStrong(p.text)),
                if (detail != null)
                  Text(detail!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          InnoType.support(p.muted).copyWith(fontSize: 11.5)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InnoSwitch(value: sel, enabled: enabled),
        ]),
      ),
    );
  }
}

/// Initials avatar: tinted circle with a coloured letter (as AgroPOS).
class InnoAvatar extends StatelessWidget {
  final String name;
  final double size;
  final bool onDark;
  const InnoAvatar(this.name, {super.key, this.size = 36, this.onDark = false});

  static const _tints = [
    Color(0xFF245BEB),
    Color(0xFF15803D),
    Color(0xFF7C3AED),
    Color(0xFFC2410C),
    Color(0xFF0369A1),
    Color(0xFFBE185D),
  ];

  static String initials(String name) {
    final words = name
        .replaceAll(RegExp(r'[^A-Za-z0-9\s]'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    return (words.length == 1
            ? words[0].substring(0, math.min(2, words[0].length))
            : '${words[0][0]}${words[1][0]}')
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final t =
        _tints[name.codeUnits.fold<int>(0, (a, b) => a + b) % _tints.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withOpacity(0.12)
            : t.withOpacity(p.dark ? 0.22 : 0.10),
        shape: BoxShape.circle,
      ),
      child: Text(initials(name),
          style: TextStyle(
              fontFamily: InnoType.family,
              fontFamilyFallback: InnoType.fallback,
              fontSize: size * 0.38,
              fontWeight: FontWeight.w700,
              color: onDark
                  ? Colors.white
                  : (p.dark ? Color.lerp(t, Colors.white, 0.4) : t))),
    );
  }
}

/// Avatar inside a countdown ring, with soft radar pulses while waiting.
class InnoCountdownAvatar extends StatelessWidget {
  final String name;
  final double fraction;
  final double size;
  final Color? accent;
  const InnoCountdownAvatar(
      {super.key,
      required this.name,
      required this.fraction,
      this.size = 44,
      this.accent});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final ring = accent ?? (fraction > 0.3 ? p.primary : p.warning);
    final ringSize = size + 10;
    return InnoRadar(
      color: ring.withOpacity(0.6),
      inner: ringSize / 2,
      outer: ringSize / 2 + 10,
      child: SizedBox(
        width: ringSize,
        height: ringSize,
        child: Stack(alignment: Alignment.center, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: fraction.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 900),
            builder: (context, v, _) => CustomPaint(
              size: Size.square(ringSize),
              painter: _RingPainter(v, ring, p.hairline),
            ),
          ),
          InnoAvatar(name, size: size),
        ]),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final Color color;
  final Color track;
  const _RingPainter(this.v, this.color, this.track);

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(1.25);
    canvas.drawArc(
        r,
        0,
        math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = track);
    canvas.drawArc(
        r,
        -math.pi / 2,
        math.pi * 2 * v,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.v != v || old.color != color;
}

class InnoKeyValue extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;
  final double labelWidth;
  const InnoKeyValue(this.label, this.value,
      {super.key, this.trailing, this.labelWidth = 112});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        SizedBox(
            width: labelWidth,
            child: Text(label, style: InnoType.label(p.muted))),
        Expanded(
            child: Text(value,
                overflow: TextOverflow.ellipsis,
                style: InnoType.label(p.text)
                    .copyWith(fontWeight: FontWeight.w600))),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

/// Sidebar navigation item (AgroPOS style): icon in a tile; the active item is filled.
class InnoNavItem extends StatelessWidget {
  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const InnoNavItem(
      {super.key,
      required this.icon,
      required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final sel = selected;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: _Pressable(
        onTap: onTap,
        semantics: label,
        builder: (hover, _) => AnimatedContainer(
          duration: InnoMotionSpec.fast,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: sel
                ? InnoColors.primary
                : (hover ? const Color(0x12FFFFFF) : Colors.transparent),
            borderRadius: BorderRadius.circular(InnoRadius.control + 2),
          ),
          child: Row(children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sel ? const Color(0x2EFFFFFF) : const Color(0x0FFFFFFF),
                borderRadius: BorderRadius.circular(7),
              ),
              child: InnoIcon(icon,
                  size: 15,
                  color: sel || hover ? Colors.white : InnoColors.onInkMuted),
            ),
            const SizedBox(width: 10),
            Text(label,
                style: InnoType.label(
                        sel || hover ? Colors.white : InnoColors.onInkMuted)
                    .copyWith(
                        fontWeight: sel ? FontWeight.w600 : FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}

/// A recent device as a table row: avatar, name, ID, platform, status, connect.
class InnoPeerTile extends StatelessWidget {
  final String name;
  final String id;
  final String platform;
  final bool online;
  final VoidCallback onSelect;
  final VoidCallback onConnect;
  const InnoPeerTile({
    super.key,
    required this.name,
    required this.id,
    required this.platform,
    required this.online,
    required this.onSelect,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return GestureDetector(
      onDoubleTap: onConnect,
      child: _Pressable(
        onTap: onSelect,
        semantics: name,
        builder: (hover, _) => AnimatedContainer(
          duration: InnoMotionSpec.fast,
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: hover ? p.hover : p.surface,
            border: Border(bottom: BorderSide(color: p.hairline)),
          ),
          child: Row(children: [
            InnoAvatar(name, size: 30),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InnoType.labelStrong(p.text)),
            ),
            Expanded(
              flex: 3,
              child: Text(id,
                  style: InnoType.label(p.text).copyWith(
                      fontFeatures: InnoType.tabular,
                      fontWeight: FontWeight.w500)),
            ),
            Expanded(
              flex: 2,
              child: Text(platform.isEmpty ? '—' : platform,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InnoType.label(p.muted)),
            ),
            SizedBox(
              width: 86,
              child: Row(children: [
                InnoPulseDot(online ? p.success : p.subtle,
                    size: 7, pulse: false),
                const SizedBox(width: 6),
                Text(online ? 'Online' : 'Offline',
                    style: InnoType.support(online ? p.success : p.subtle)
                        .copyWith(fontWeight: FontWeight.w600)),
              ]),
            ),
            AnimatedOpacity(
              duration: InnoMotionSpec.fast,
              opacity: hover ? 1 : 0.0,
              child: InnoSoftButton(
                  label: 'Connect',
                  height: 28,
                  color: p.primary,
                  onPressed: onConnect),
            ),
          ]),
        ),
      ),
    );
  }
}
