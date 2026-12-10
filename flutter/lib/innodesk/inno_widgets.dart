// Shared InnoDesk controls (Navy Desktop kit). Presentational only: no FFI calls, so they can be
// rendered in widget tests (see flutter/test/innodesk_preview_test.dart).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';

/// Connection / readiness states shown to people. Each maps to a real signal (inno_live.dart).
/// Labels differ in wording, not only in colour.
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
        InnoConnState.initializing => 'Starting…',
        InnoConnState.connectingToServer => 'Connecting to server…',
        InnoConnState.ready => 'Ready for support',
        InnoConnState.serverUnavailable => 'Server unavailable — retrying',
        InnoConnState.serviceStopped => 'Incoming access is off',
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
          p.warningText,
        _ => p.error,
      };
}

/// Is an incoming request from signed-in Innobrains staff? (Quick Support, see inno_account.dart.)
enum InnoVerifyState { checking, verified, notVerified, unavailable }

/// Flat pane: white (or dark) surface, 1 px border, 4 px corners.
class InnoPane extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const InnoPane(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 18)});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(InnoRadius.card),
        border: Border.all(color: p.border),
      ),
      padding: padding,
      child: child,
    );
  }
}

/// Pane heading: one 20 px blue line icon beside an 18 px semibold title.
class InnoPaneHeading extends StatelessWidget {
  final String icon;
  final String title;
  final Widget? trailing;
  const InnoPaneHeading(this.icon, this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Row(children: [
      InnoIcon(icon, size: 20, color: p.primary),
      const SizedBox(width: 12),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InnoType.heading(p.heading)),
        ),
      ),
      if (trailing != null) trailing!,
    ]);
  }
}

class InnoStatusDot extends StatelessWidget {
  final Color color;
  final double size;
  const InnoStatusDot(this.color, {super.key, this.size = 8});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// Base for the kit's 34 px desktop buttons: hover, press and a visible focus ring.
class _DeskButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final Color fill;
  final Color? hoverFill;
  final Color? border;
  final double height;
  final EdgeInsetsGeometry padding;
  final String? semantics;
  final double? width;
  const _DeskButton({
    required this.onPressed,
    required this.child,
    required this.fill,
    this.hoverFill,
    this.border,
    this.height = InnoSize.control,
    this.padding = const EdgeInsets.symmetric(horizontal: 18),
    this.semantics,
    this.width,
  });

  @override
  State<_DeskButton> createState() => _DeskButtonState();
}

class _DeskButtonState extends State<_DeskButton> {
  bool _hover = false;
  bool _focus = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final enabled = widget.onPressed != null;
    Color fill = widget.fill;
    if (enabled && _hover)
      fill = widget.hoverFill ??
          Color.alphaBlend(Colors.black.withOpacity(0.06), fill);
    if (enabled && _down)
      fill = Color.alphaBlend(Colors.black.withOpacity(0.10), widget.fill);
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semantics,
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        mouseCursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => widget.onPressed?.call()),
        },
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapUp: enabled ? (_) => setState(() => _down = false) : null,
          onTapCancel: () => setState(() => _down = false),
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: Container(
              height: widget.height,
              width: widget.width,
              padding: widget.padding,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(InnoRadius.control),
                border: Border.all(
                    color: _focus ? p.primary : (widget.border ?? fill),
                    width: _focus ? 2 : 1),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Filled primary button (Connect, Accept).
class InnoPrimaryButton extends StatelessWidget {
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final double height;
  const InnoPrimaryButton(
      {super.key,
      required this.label,
      this.icon,
      this.onPressed,
      this.height = InnoSize.control});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return _DeskButton(
      onPressed: onPressed,
      semantics: label,
      fill: p.primary,
      height: height,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          InnoIcon(icon!, size: 16, color: p.onPrimary),
          const SizedBox(width: 8),
        ],
        Text(label, style: InnoType.body(p.onPrimary).copyWith(height: 1)),
      ]),
    );
  }
}

/// Outlined secondary button (Decline, Close, contact actions).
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
      this.height = InnoSize.control,
      this.onHero = false});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final fg = color ?? p.text;
    return _DeskButton(
      onPressed: onPressed,
      semantics: label,
      fill: p.surface,
      hoverFill: p.hover,
      border: p.border,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          InnoIcon(icon!, size: 18, color: fg),
          const SizedBox(width: 9),
        ],
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InnoType.body(fg).copyWith(height: 1)),
        ),
      ]),
    );
  }
}

/// Square outlined icon button with a tooltip (copy).
class InnoIconButton extends StatelessWidget {
  final String icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final bool onHero;
  final Color? color;
  const InnoIconButton(
      {super.key,
      required this.icon,
      required this.tooltip,
      this.onPressed,
      this.size = InnoSize.control,
      this.onHero = false,
      this.color});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: _DeskButton(
        onPressed: onPressed,
        semantics: tooltip,
        fill: onHero ? Colors.transparent : p.surface,
        hoverFill: onHero ? Colors.white.withOpacity(0.12) : p.hover,
        border: onHero ? Colors.transparent : p.border,
        height: size,
        width: size,
        padding: EdgeInsets.zero,
        child: InnoIcon(icon,
            size: size * 0.53,
            color: color ?? (onHero ? InnoColors.commandBarMuted : p.text)),
      ),
    );
  }
}

/// Checkbox option: the whole label area toggles it once; one accessible checkbox per option.
class InnoCheckOption extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  const InnoCheckOption(
      {super.key,
      required this.label,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        borderRadius: BorderRadius.circular(InnoRadius.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: value,
                onChanged:
                    onChanged == null ? null : (v) => onChanged!(v ?? false),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: InnoType.body(onChanged == null ? p.muted : p.text)
                      .copyWith(fontSize: 14)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Field with its label above it (kit: labels above 34 px controls).
class InnoLabeled extends StatelessWidget {
  final String label;
  final Widget child;
  const InnoLabeled({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: InnoType.body(p.muted)),
      const SizedBox(height: 6),
      child,
    ]);
  }
}

/// Plain text field in the kit's 34 px style.
class InnoTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hint;
  final String? prefixIcon;
  final bool obscure;
  final bool autofocus;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final String? semanticsLabel;
  const InnoTextField({
    super.key,
    this.controller,
    this.hint,
    this.prefixIcon,
    this.obscure = false,
    this.autofocus = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return SizedBox(
      height: InnoSize.control,
      child: TextField(
        controller: controller,
        obscureText: obscure,
        autofocus: autofocus,
        enabled: enabled,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: InnoType.body(p.text).copyWith(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: InnoType.body(p.muted).copyWith(fontSize: 14),
          labelText: null,
          semanticCounterText: semanticsLabel,
          prefixIcon: prefixIcon == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: 10, right: 8),
                  child: InnoIcon(prefixIcon!, size: 18, color: p.muted)),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
          suffixIcon: suffix,
          suffixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        ),
      ),
    );
  }
}

/// Initials avatar (kept for callers outside the main views).
class InnoAvatar extends StatelessWidget {
  final String name;
  final double size;
  const InnoAvatar(this.name, {super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final w =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    final initials = w.isEmpty
        ? '?'
        : (w.length == 1
                ? w[0].substring(0, w[0].length.clamp(1, 2))
                : '${w[0][0]}${w[1][0]}')
            .toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: p.selected,
          borderRadius: BorderRadius.circular(InnoRadius.control)),
      child: Text(initials,
          style: InnoType.bodyStrong(p.heading).copyWith(fontSize: size * 0.4)),
    );
  }
}
