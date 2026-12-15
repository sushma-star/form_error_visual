import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class Tappable extends StatefulWidget {
  const Tappable({
    super.key,
    required this.onTap,
    required this.label,
    required this.color,
    required this.child,
  });

  final VoidCallback onTap;
  final String label;

  final Color color;
  final Widget child;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _active = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final alpha = _pressed ? 40 : (_active ? 22 : 0);
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        onShowHoverHighlight: (value) => setState(() => _active = value),
        onShowFocusHighlight: (value) => setState(() => _active = value),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            decoration: BoxDecoration(
              color: widget.color.withAlpha(alpha),
              borderRadius: BorderRadius.circular(8),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: visible ? child : const SizedBox(width: double.infinity),
    );
  }
}

enum Glyph { alert, mark, check, back, forward }

class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph, {super.key, required this.color, this.size = 20});

  final Glyph glyph;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(glyph, color, rtl),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color, this.rtl);

  final Glyph glyph;
  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 20;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * u
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (glyph == Glyph.alert) {
      canvas
        ..drawCircle(Offset(10 * u, 10 * u), 8 * u, line)
        ..drawLine(Offset(10 * u, 6 * u), Offset(10 * u, 10.6 * u), line)
        ..drawCircle(Offset(10 * u, 13.8 * u), 1.1 * u, Paint()..color = color);
      return;
    }
    if (glyph == Glyph.mark) {
      line.strokeWidth = 2.4 * u;
      canvas
        ..drawLine(Offset(10 * u, 4 * u), Offset(10 * u, 11 * u), line)
        ..drawCircle(Offset(10 * u, 15.5 * u), 1.5 * u, Paint()..color = color);
      return;
    }
    if (glyph == Glyph.check) {
      line.strokeWidth = 2.4 * u;
      canvas.drawPath(
        Path()
          ..moveTo(4.5 * u, 10.5 * u)
          ..lineTo(8.5 * u, 14.5 * u)
          ..lineTo(15.5 * u, 6 * u),
        line,
      );
      return;
    }
    final right = (glyph == Glyph.forward) != rtl;
    final x = right ? 8.0 : 12.0;
    final tip = right ? 12.5 : 7.5;
    canvas.drawPath(
      Path()
        ..moveTo(x * u, 5.5 * u)
        ..lineTo(tip * u, 10 * u)
        ..lineTo(x * u, 14.5 * u),
      line,
    );
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color || old.rtl != rtl;
}
