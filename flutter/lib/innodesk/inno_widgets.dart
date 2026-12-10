// Shared InnoDesk UI building blocks. Presentational only: no FFI calls, so they can be rendered
// in widget tests (see flutter/test/innodesk_preview_test.dart).
import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';

class InnoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final String? title;
  final Widget? trailing;
  const InnoCard(
      {super.key,
      required this.child,
      this.title,
      this.trailing,
      this.padding = const EdgeInsets.all(InnoSpace.lg)});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(InnoRadius.card),
        border: Border.all(color: p.border),
        boxShadow: p.dark
            ? null
            : const [
                BoxShadow(
                    color: Color(0x0A14213D),
                    blurRadius: 6,
                    offset: Offset(0, 1)),
              ],
      ),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: InnoSpace.md),
              child: Row(children: [
                Expanded(
                    child: Text(title!, style: InnoType.cardTitle(p.text))),
                if (trailing != null) trailing!,
              ]),
            ),
          child,
        ],
      ),
    );
  }
}

/// Connection / readiness states shown to people. Each maps to a real signal (see
/// inno_status.dart); nothing here is shown without one.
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
        InnoConnState.connectingToServer => 'Connecting to private server',
        InnoConnState.ready => 'Ready',
        InnoConnState.serverUnavailable => 'Server unavailable',
        InnoConnState.serviceStopped => 'Incoming connections are off',
        InnoConnState.notConfigured => 'Private server not configured',
      };

  String get detail => switch (this) {
        InnoConnState.initializing => 'Preparing this device.',
        InnoConnState.connectingToServer =>
          'Registering this device with the Innobrains server.',
        InnoConnState.ready => 'This device can receive support requests.',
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
  const InnoStatusDot(this.color, {super.key, this.size = 8});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class InnoStatusPill extends StatelessWidget {
  final InnoConnState state;
  const InnoStatusPill(this.state, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final c = state.color(p);
    return Tooltip(
      message: state.detail,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: c.withOpacity(p.dark ? 0.18 : 0.10),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          InnoStatusDot(c),
          const SizedBox(width: 6),
          Text(state.label,
              style: InnoType.support(p.text)
                  .copyWith(fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

/// Small square icon button with tooltip, hover and focus states.
class InnoIconButton extends StatefulWidget {
  final String icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  const InnoIconButton(
      {super.key,
      required this.icon,
      required this.tooltip,
      this.onPressed,
      this.size = 32});

  @override
  State<InnoIconButton> createState() => _InnoIconButtonState();
}

class _InnoIconButtonState extends State<InnoIconButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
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
            color: _hover ? p.hover : Colors.transparent,
            borderRadius: BorderRadius.circular(InnoRadius.control),
          ),
          child: InnoIcon(widget.icon,
              size: 18, color: _hover ? p.text : p.muted),
        ),
      ),
    );
  }
}

/// Segmented choice, used for the connection mode.
class InnoSegmented<T> extends StatelessWidget {
  final List<(T, String, String)> options; // value, icon, label
  final T value;
  final ValueChanged<T> onChanged;
  const InnoSegmented(
      {super.key,
      required this.options,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: BorderRadius.circular(InnoRadius.control + 2),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: options.map((o) {
          final selected = o.$1 == value;
          return Expanded(
            child: Semantics(
              selected: selected,
              button: true,
              label: o.$3,
              child: InkWell(
                onTap: () => onChanged(o.$1),
                borderRadius: BorderRadius.circular(InnoRadius.control),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  height: 32,
                  decoration: BoxDecoration(
                    color: selected ? p.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(InnoRadius.control),
                    border: Border.all(
                        color: selected ? p.border : Colors.transparent),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InnoIcon(o.$2,
                          size: 16, color: selected ? p.primary : p.muted),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(o.$3,
                            overflow: TextOverflow.ellipsis,
                            style: InnoType.label(selected ? p.text : p.muted)
                                .copyWith(
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class InnoKeyValue extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;
  const InnoKeyValue(this.label, this.value, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        SizedBox(
            width: 112, child: Text(label, style: InnoType.label(p.muted))),
        Expanded(
            child: Text(value,
                overflow: TextOverflow.ellipsis,
                style: InnoType.label(p.text)
                    .copyWith(fontWeight: FontWeight.w500))),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

/// Side navigation item.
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
    final fg = widget.selected ? p.primary : (_hover ? p.text : p.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: widget.onTap,
        onHover: (v) => setState(() => _hover = v),
        borderRadius: BorderRadius.circular(InnoRadius.control),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: InnoSpace.md),
          decoration: BoxDecoration(
            color: widget.selected
                ? p.primarySurface
                : (_hover ? p.hover : Colors.transparent),
            borderRadius: BorderRadius.circular(InnoRadius.control),
          ),
          child: Row(children: [
            InnoIcon(widget.icon, size: 18, color: fg),
            const SizedBox(width: InnoSpace.md),
            Text(widget.label,
                style: InnoType.label(fg).copyWith(
                    fontWeight:
                        widget.selected ? FontWeight.w600 : FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}
