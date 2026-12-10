// InnoDesk motion: ambient (aurora, pulse) and one-shot (entrance, rolling ID) animations.
// Everything respects Windows' "Animation effects" setting (MediaQuery.disableAnimations);
// [InnoMotion.ambient] = false freezes ambient loops (used by the preview tests).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'inno_tokens.dart';

abstract final class InnoMotion {
  /// Endless animations (aurora, pulses, spinners). Tests switch this off.
  static bool ambient = true;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static bool loops(BuildContext context) => ambient && !reduced(context);
}

/// A repeating 0..1 clock for ambient effects; frozen at [still] when loops are off.
class _Loop extends StatefulWidget {
  final Duration period;
  final double still;
  final Widget Function(BuildContext context, double t) builder;
  const _Loop({required this.period, required this.builder, this.still = 0.3});

  @override
  State<_Loop> createState() => _LoopState();
}

class _LoopState extends State<_Loop> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (InnoMotion.loops(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) =>
            widget.builder(context, _c.isAnimating ? _c.value : widget.still),
      );
}

/// Solid navy brand surface (headers, brand bands). No decoration: AgroPOS-style flat colour.
class InnoAurora extends StatelessWidget {
  final Widget child;
  final BorderRadius? radius;
  final bool grid;
  const InnoAurora(
      {super.key, required this.child, this.radius, this.grid = false});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [InnoColors.ink2, InnoColors.ink],
          ),
        ),
        child: child,
      );
}

/// Status dot with expanding rings (live "signal").
class InnoPulseDot extends StatelessWidget {
  final Color color;
  final double size;
  final bool pulse;
  const InnoPulseDot(this.color, {super.key, this.size = 8, this.pulse = true});

  @override
  Widget build(BuildContext context) {
    final box = size * 3;
    final dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withOpacity(0.6), blurRadius: size)],
      ),
    );
    if (!pulse) return SizedBox(width: size, height: size, child: dot);
    return SizedBox(
      width: size,
      height: size,
      child: OverflowBox(
        maxWidth: box,
        maxHeight: box,
        child: SizedBox(
          width: box,
          height: box,
          child: _Loop(
            period: const Duration(milliseconds: 2200),
            still: 0.35,
            builder: (context, t) => CustomPaint(
              painter: _RingsPainter(color, t, size / 2, box / 2, 2),
              child: Center(child: dot),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  final Color color;
  final double t;
  final double from;
  final double to;
  final int rings;
  final double stroke;
  const _RingsPainter(this.color, this.t, this.from, this.to, this.rings,
      {this.stroke = 1.5});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < rings; i++) {
      final p = (t + i / rings) % 1.0;
      final r = from + (to - from) * Curves.easeOut.transform(p);
      canvas.drawCircle(
          c,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..color = color.withOpacity((1 - p) * 0.55));
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter old) =>
      old.t != t || old.color != color;
}

/// Radar rings behind an avatar (incoming request: someone is asking to connect).
class InnoRadar extends StatelessWidget {
  final Color color;
  final double inner;
  final double outer;
  final Widget child;
  const InnoRadar(
      {super.key,
      required this.color,
      required this.inner,
      required this.outer,
      required this.child});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: outer * 2,
        height: outer * 2,
        child: _Loop(
          period: const Duration(milliseconds: 2600),
          still: 0.45,
          builder: (context, t) => CustomPaint(
            painter: _RingsPainter(color, t, inner, outer, 3, stroke: 1.2),
            child: Center(child: child),
          ),
        ),
      );
}

/// Rotating child (spinner icons).
class InnoSpin extends StatelessWidget {
  final Widget child;
  const InnoSpin({super.key, required this.child});

  @override
  Widget build(BuildContext context) => _Loop(
        period: const Duration(milliseconds: 900),
        still: 0,
        builder: (context, t) =>
            Transform.rotate(angle: t * 2 * math.pi, child: child),
      );
}

/// Fades and lifts its child in once, after [delay].
class InnoEntrance extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double offset;
  const InnoEntrance(
      {super.key,
      required this.child,
      this.delay = Duration.zero,
      this.offset = 14});

  @override
  State<InnoEntrance> createState() => _InnoEntranceState();
}

class _InnoEntranceState extends State<InnoEntrance>
    with SingleTickerProviderStateMixin {
  // The delay is part of the animation (no timers), so it starts and stops with the ticker.
  late final AnimationController _c = AnimationController(
      vsync: this, duration: widget.delay + InnoMotionSpec.slow)
    ..forward();
  late final Animation<double> _a = CurvedAnimation(
      parent: _c,
      curve: Interval(
          widget.delay.inMilliseconds /
              (widget.delay + InnoMotionSpec.slow).inMilliseconds,
          1,
          curve: InnoMotionSpec.ease));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (InnoMotion.reduced(context)) _c.value = 1;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = _a;
    return AnimatedBuilder(
      animation: a,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: a.value,
        child: Transform.translate(
            offset: Offset(0, (1 - a.value) * widget.offset), child: child),
      ),
    );
  }
}

/// The device ID: digits roll up one after another when it first appears or changes.
class InnoRollingId extends StatefulWidget {
  final String id;
  final TextStyle style;
  final TextAlign align;
  const InnoRollingId(this.id,
      {super.key, required this.style, this.align = TextAlign.start});

  @override
  State<InnoRollingId> createState() => _InnoRollingIdState();
}

class _InnoRollingIdState extends State<InnoRollingId>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..forward();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (InnoMotion.reduced(context)) _c.value = 1;
  }

  @override
  void didUpdateWidget(InnoRollingId old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id && !InnoMotion.reduced(context))
      _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chars = widget.id.split('');
    final n = math.max(1, chars.length);
    final fontSize = widget.style.fontSize ?? 32;
    return Semantics(
      label: widget.id,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => ClipRect(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: widget.align == TextAlign.center
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                for (var i = 0; i < chars.length; i++)
                  if (chars[i] == ' ')
                    SizedBox(width: fontSize * 0.28)
                  else
                    Builder(builder: (context) {
                      final start = (i / n) * 0.45;
                      final p = Curves.easeOutCubic.transform(
                          ((_c.value - start) / 0.55).clamp(0.0, 1.0));
                      return Opacity(
                        opacity: p,
                        child: Transform.translate(
                          offset: Offset(0, (1 - p) * fontSize * 0.6),
                          child: Text(chars[i], style: widget.style),
                        ),
                      );
                    }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kept for API compatibility; the shimmer effect is no longer used.
class InnoShimmer extends StatelessWidget {
  final bool active;
  final Widget child;
  final BorderRadius radius;
  const InnoShimmer(
      {super.key,
      required this.active,
      required this.child,
      required this.radius});

  @override
  Widget build(BuildContext context) => child;
}
