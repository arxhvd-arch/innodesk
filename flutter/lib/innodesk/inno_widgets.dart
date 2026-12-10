// Shared InnoDesk UI building blocks (soft style). Presentational only: no FFI calls, so they can
// be rendered in widget tests (see flutter/test/innodesk_preview_test.dart).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';

/// Borderless surface lifted by a soft shadow (hairline border in dark mode).
class InnoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final bool expand;
  const InnoCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.expand = false,
    this.padding = const EdgeInsets.all(InnoSpace.xl - 4),
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(InnoRadius.card),
        border: p.dark ? Border.all(color: p.hairline) : null,
        boxShadow: p.softShadow,
      ),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: InnoSpace.lg),
              child: Row(children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title!, style: InnoType.cardTitle(p.text)),
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(subtitle!,
                                style: InnoType.support(p.muted)),
                          ),
                      ]),
                ),
                if (trailing != null) trailing!,
              ]),
            ),
          if (expand) Expanded(child: child) else child,
        ],
      ),
    );
  }
}

/// Decoration drawn from the InnoDesk mark: two open screen corners and the two-way arrow,
/// large and faint, bleeding off the hero card's right edge.
class InnoMarkPainter extends CustomPainter {
  final Color color;
  const InnoMarkPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height * 1.15;
    final ox = size.width - s * 0.62;
    final oy = -s * 0.08;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset o(double x, double y) => Offset(ox + x * s, oy + y * s);
    // upper-left open corner
    canvas.drawPath(
        Path()
          ..moveTo(o(0.18, 0.52).dx, o(0.18, 0.52).dy)
          ..lineTo(o(0.18, 0.22).dx, o(0.18, 0.22).dy)
          ..lineTo(o(0.48, 0.22).dx, o(0.48, 0.22).dy),
        paint);
    // lower-right open corner
    canvas.drawPath(
        Path()
          ..moveTo(o(0.82, 0.40).dx, o(0.82, 0.40).dy)
          ..lineTo(o(0.82, 0.70).dx, o(0.82, 0.70).dy)
          ..lineTo(o(0.52, 0.70).dx, o(0.52, 0.70).dy),
        paint);
    // two-way arrow
    canvas.drawLine(o(0.36, 0.56), o(0.64, 0.36), paint);
    canvas.drawPath(
        Path()
          ..moveTo(o(0.52, 0.34).dx, o(0.52, 0.34).dy)
          ..lineTo(o(0.66, 0.34).dx, o(0.66, 0.34).dy)
          ..lineTo(o(0.66, 0.48).dx, o(0.66, 0.48).dy),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(o(0.34, 0.44).dx, o(0.34, 0.44).dy)
          ..lineTo(o(0.34, 0.58).dx, o(0.34, 0.58).dy)
          ..lineTo(o(0.48, 0.58).dx, o(0.48, 0.58).dy),
        paint);
    // stand
    canvas.drawLine(o(0.40, 0.86), o(0.60, 0.86), paint);
  }

  @override
  bool shouldRepaint(covariant InnoMarkPainter old) => old.color != color;
}

/// Cobalt hero surface with the mark decoration.
class InnoHero extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? radius;
  const InnoHero(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(InnoSpace.xl),
      this.radius});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final r = radius ?? BorderRadius.circular(InnoRadius.hero);
    return Container(
      decoration: BoxDecoration(
        gradient: p.hero,
        borderRadius: r,
        boxShadow: p.primaryGlow,
      ),
      child: ClipRRect(
        borderRadius: r,
        child: CustomPaint(
          painter: const InnoMarkPainter(Color(0x12FFFFFF)),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Is an incoming request from signed-in Innobrains staff? (Quick Support, see inno_account.dart.)
enum InnoVerifyState { checking, verified, notVerified, unavailable }

/// Connection / readiness states shown to people. Each maps to a real signal (inno_live.dart).
enum InnoConnState {
  initializing,
  connectingToServer,
  ready,
  serverUnavailable,
  serviceStopped,
  notConfigured,
}

extension InnoConnStateText on InnoConnState {
  String get label => switch (this) {
        InnoConnState.initializing => 'Starting',
        InnoConnState.connectingToServer => 'Connecting to server',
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
}

class InnoStatusDot extends StatelessWidget {
  final Color color;
  final double size;
  final bool halo;
  const InnoStatusDot(this.color, {super.key, this.size = 8, this.halo = false});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: halo
              ? [BoxShadow(color: color.withOpacity(0.35), blurRadius: 0, spreadRadius: 3)]
              : null,
        ),
      );
}

/// Status chip. [onHero] renders it for the cobalt hero surface.
class InnoStatusPill extends StatelessWidget {
  final InnoConnState state;
  final bool onHero;
  const InnoStatusPill(this.state, {super.key, this.onHero = false});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final c = state.color(p);
    final bg = onHero
        ? Colors.white.withOpacity(0.16)
        : c.withOpacity(p.dark ? 0.16 : 0.10);
    final fg = onHero ? Colors.white : p.text;
    return Tooltip(
      message: state.detail,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          InnoStatusDot(onHero && state == InnoConnState.ready
              ? const Color(0xFF4ADE80)
              : c),
          const SizedBox(width: 6),
          Text(state.label,
              style: InnoType.support(fg).copyWith(fontWeight: FontWeight.w600)),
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
  const InnoChip(this.label, {super.key, this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: color.withOpacity(p.dark ? 0.18 : 0.10),
          borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          InnoIcon(icon!, size: 13, color: color),
          const SizedBox(width: 4),
        ],
        Text(label,
            style: InnoType.support(color).copyWith(fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

/// Primary call to action: solid cobalt with a soft glow.
class InnoPrimaryButton extends StatefulWidget {
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final double height;
  const InnoPrimaryButton(
      {super.key,
      required this.label,
      this.icon,
      this.onPressed,
      this.height = 44});

  @override
  State<InnoPrimaryButton> createState() => _InnoPrimaryButtonState();
}

class _InnoPrimaryButtonState extends State<InnoPrimaryButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: InnoSpace.lg),
            decoration: BoxDecoration(
              color: !enabled
                  ? p.primary.withOpacity(0.4)
                  : (_hover ? p.primaryHover : p.primary),
              borderRadius: BorderRadius.circular(InnoRadius.control + 2),
              boxShadow: enabled ? p.primaryGlow : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  InnoIcon(widget.icon!, size: 17, color: Colors.white),
                  const SizedBox(width: InnoSpace.sm),
                ],
                Text(widget.label,
                    style: InnoType.labelStrong(Colors.white)
                        .copyWith(fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary soft button (tinted fill, no border).
class InnoSoftButton extends StatefulWidget {
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final Color? color; // accent; default text colour
  final double height;
  final bool onHero;
  const InnoSoftButton(
      {super.key,
      required this.label,
      this.icon,
      this.onPressed,
      this.color,
      this.height = 40,
      this.onHero = false});

  @override
  State<InnoSoftButton> createState() => _InnoSoftButtonState();
}

class _InnoSoftButtonState extends State<InnoSoftButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final Color fg;
    final Color bg;
    if (widget.onHero) {
      fg = InnoColors.primary;
      bg = _hover ? const Color(0xFFEFF4FF) : Colors.white;
    } else {
      fg = widget.color ?? p.text;
      final base = widget.color ?? p.muted;
      bg = base.withOpacity(_hover ? (p.dark ? 0.24 : 0.14) : (p.dark ? 0.14 : 0.08));
    }
    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: InnoSpace.lg),
            decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(InnoRadius.control + 2)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  InnoIcon(widget.icon!, size: 16, color: fg),
                  const SizedBox(width: InnoSpace.sm),
                ],
                Flexible(
                  child: Text(widget.label,
                      overflow: TextOverflow.ellipsis,
                      style: InnoType.labelStrong(fg)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Square icon button with tooltip, hover and focus states.
class InnoIconButton extends StatefulWidget {
  final String icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final bool onHero;
  const InnoIconButton(
      {super.key,
      required this.icon,
      required this.tooltip,
      this.onPressed,
      this.size = 34,
      this.onHero = false});

  @override
  State<InnoIconButton> createState() => _InnoIconButtonState();
}

class _InnoIconButtonState extends State<InnoIconButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final fg = widget.onHero ? Colors.white : (_hover ? p.text : p.muted);
    final bg = widget.onHero
        ? Colors.white.withOpacity(_hover ? 0.26 : 0.16)
        : (_hover ? p.hover : Colors.transparent);
    return Tooltip(
      message: widget.tooltip,
      child: InkWell(
        onTap: widget.onPressed,
        onHover: (v) => setState(() => _hover = v),
        borderRadius: BorderRadius.circular(InnoRadius.control),
        child: Container(
          width: widget.size,
          height: widget.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(InnoRadius.control),
          ),
          child: InnoIcon(widget.icon, size: 17, color: fg),
        ),
      ),
    );
  }
}

/// Selectable tile (connection modes, permissions).
class InnoChoiceTile extends StatefulWidget {
  final String icon;
  final String label;
  final String? detail;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;
  final bool checkmark;
  /// Icon above a centred label (narrow tiles).
  final bool vertical;
  /// Placed directly on the page canvas (not inside a card): unselected tiles get a surface.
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
  State<InnoChoiceTile> createState() => _InnoChoiceTileState();
}

class _InnoChoiceTileState extends State<InnoChoiceTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final sel = widget.selected;
    final accent = p.primary;
    return Semantics(
      selected: sel,
      button: true,
      enabled: widget.enabled,
      label: widget.label,
      child: MouseRegion(
        cursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.all(InnoSpace.md),
            decoration: BoxDecoration(
              color: sel
                  ? p.primarySurface
                  : (_hover
                      ? p.hover
                      : (widget.onCanvas ? p.surface : p.surfaceSunken)),
              borderRadius: BorderRadius.circular(InnoRadius.control + 2),
              border: Border.all(
                  color: sel ? accent.withOpacity(0.55) : Colors.transparent,
                  width: 1.4),
              boxShadow: widget.onCanvas && !sel && !p.dark ? p.softShadow : null,
            ),
            child: widget.vertical
                ? Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: sel ? accent : p.surface,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: InnoIcon(widget.icon,
                          size: 16, color: sel ? Colors.white : p.muted),
                    ),
                    const SizedBox(height: 6),
                    Text(widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: InnoType.labelStrong(sel ? p.primary : p.text)),
                  ])
                : Row(children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: sel ? accent : p.surface,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: InnoIcon(widget.icon,
                    size: 16, color: sel ? Colors.white : p.muted),
              ),
              const SizedBox(width: InnoSpace.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: InnoType.labelStrong(sel ? p.text : p.text)),
                    if (widget.detail != null)
                      Text(widget.detail!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: InnoType.support(p.muted).copyWith(fontSize: 11)),
                  ],
                ),
              ),
              if (widget.checkmark)
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 140),
                  opacity: sel ? 1 : 0,
                  child: Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration:
                        BoxDecoration(color: accent, shape: BoxShape.circle),
                    child: const InnoIcon('check', size: 12, color: Colors.white),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Initials avatar with a colour derived from the name.
class InnoAvatar extends StatelessWidget {
  final String name;
  final double size;
  const InnoAvatar(this.name, {super.key, this.size = 40});

  static const _tints = [
    Color(0xFF245BEB),
    Color(0xFF0E9F6E),
    Color(0xFF7C3AED),
    Color(0xFFD97706),
    Color(0xFF0891B2),
    Color(0xFFDB2777),
  ];

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final words = name
        .replaceAll(RegExp(r'[^A-Za-z0-9\s]'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final initials = words.isEmpty
        ? '?'
        : (words.length == 1
                ? words[0].substring(0, math.min(2, words[0].length))
                : '${words[0][0]}${words[1][0]}')
            .toUpperCase();
    final tint = _tints[name.codeUnits.fold<int>(0, (a, b) => a + b) % _tints.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint.withOpacity(p.dark ? 0.24 : 0.12),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Text(initials,
          style: TextStyle(
              fontFamily: InnoType.family,
              fontSize: size * 0.36,
              fontWeight: FontWeight.w700,
              color: p.dark ? Color.lerp(tint, Colors.white, 0.35) : tint)),
    );
  }
}

/// Avatar wrapped in a countdown ring (fraction 1 = full time left).
class InnoCountdownAvatar extends StatelessWidget {
  final String name;
  final double fraction;
  final double size;
  const InnoCountdownAvatar(
      {super.key, required this.name, required this.fraction, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final ring = fraction > 0.3 ? p.primary : p.warning;
    return SizedBox(
      width: size + 12,
      height: size + 12,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox(
          width: size + 12,
          height: size + 12,
          child: CircularProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            strokeWidth: 3,
            backgroundColor: p.hairline,
            valueColor: AlwaysStoppedAnimation(ring),
          ),
        ),
        InnoAvatar(name, size: size),
      ]),
    );
  }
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
            width: labelWidth, child: Text(label, style: InnoType.label(p.muted))),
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

/// Side navigation item: soft pill, white lifted surface when selected.
class InnoNavItem extends StatefulWidget {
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
  State<InnoNavItem> createState() => _InnoNavItemState();
}

class _InnoNavItemState extends State<InnoNavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final sel = widget.selected;
    final fg = sel ? p.primary : (_hover ? p.text : p.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: InnoSpace.md),
            decoration: BoxDecoration(
              color: sel ? p.surface : (_hover ? p.hover : Colors.transparent),
              borderRadius: BorderRadius.circular(InnoRadius.control + 2),
              boxShadow: sel ? p.softShadow : null,
            ),
            child: Row(children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: sel ? p.primarySurface : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: InnoIcon(widget.icon, size: 17, color: fg),
              ),
              const SizedBox(width: InnoSpace.sm + 2),
              Text(widget.label,
                  style: InnoType.label(sel ? p.text : fg).copyWith(
                      fontWeight: sel ? FontWeight.w600 : FontWeight.w500)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A recent/saved device: avatar, name, ID, online state, connect action.
class InnoPeerTile extends StatefulWidget {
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
  State<InnoPeerTile> createState() => _InnoPeerTileState();
}

class _InnoPeerTileState extends State<InnoPeerTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onSelect,
        onDoubleTap: widget.onConnect,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(
              InnoSpace.md, InnoSpace.md, InnoSpace.sm, InnoSpace.md),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(InnoRadius.card - 2),
            border: p.dark ? Border.all(color: p.hairline) : null,
            boxShadow: _hover ? p.liftShadow : p.softShadow,
          ),
          transform: Matrix4.translationValues(0, _hover ? -2 : 0, 0),
          child: Row(children: [
            Stack(clipBehavior: Clip.none, children: [
              InnoAvatar(widget.name, size: 40),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration:
                      BoxDecoration(color: p.surface, shape: BoxShape.circle),
                  child: InnoStatusDot(widget.online ? p.success : p.subtle,
                      size: 9),
                ),
              ),
            ]),
            const SizedBox(width: InnoSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InnoType.labelStrong(p.text)),
                  const SizedBox(height: 2),
                  Text(
                      widget.platform.isEmpty
                          ? widget.id
                          : '${widget.id}  ·  ${widget.platform}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InnoType.support(p.muted)
                          .copyWith(fontFeatures: InnoType.tabular)),
                ],
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 140),
              opacity: _hover ? 1 : 0.0,
              child: InnoIconButton(
                  icon: 'arrow-right',
                  tooltip: 'Connect',
                  size: 30,
                  onPressed: widget.onConnect),
            ),
          ]),
        ),
      ),
    );
  }
}
