import 'package:flutter/widgets.dart';

import 'form_error_controller.dart';
import 'form_error_steps.dart';
import 'form_error_style.dart';

typedef FormErrorFieldBuilder = Widget Function(
  BuildContext context,
  String? serverError,
);

/// Connects one input to the surrounding form.
class FormErrorField extends StatefulWidget {
  const FormErrorField({
    super.key,
    required this.id,
    required this.label,
    required Widget this.child,
  }) : builder = null;

  const FormErrorField.builder({
    super.key,
    required this.id,
    required this.label,
    required FormErrorFieldBuilder this.builder,
  }) : child = null;

  final String id;

  final String label;

  final Widget? child;

  final FormErrorFieldBuilder? builder;

  @override
  State<FormErrorField> createState() => FormErrorFieldState();
}

abstract interface class FormErrorRegistry {
  void register(FormErrorFieldState field);

  void unregister(FormErrorFieldState field);

  void scheduleSync();

  void attachSteps(FormErrorStepsState steps);

  void detachSteps(FormErrorStepsState steps);
}

class FormErrorStepScope extends InheritedWidget {
  const FormErrorStepScope({
    super.key,
    required this.index,
    required super.child,
  });

  final int index;

  @override
  bool updateShouldNotify(FormErrorStepScope oldWidget) =>
      index != oldWidget.index;
}

class FormErrorScope extends InheritedNotifier<FormErrorController> {
  const FormErrorScope({
    super.key,
    required this.controller,
    required this.registry,
    required this.style,
    required super.child,
  }) : super(notifier: controller);

  final FormErrorController controller;

  final FormErrorRegistry registry;

  final FormErrorStyle style;

  static FormErrorScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FormErrorScope>();
    if (scope == null) {
      throw FlutterError(
        '${context.widget.runtimeType} must be below a FormErrorVisualizer.',
      );
    }
    return scope;
  }

  @override
  bool updateShouldNotify(FormErrorScope oldWidget) =>
      super.updateShouldNotify(oldWidget) ||
      style != oldWidget.style ||
      registry != oldWidget.registry;
}

class FormErrorFieldState extends State<FormErrorField>
    with TickerProviderStateMixin {
  late final _shake = AnimationController(vsync: this);
  late final _glow = AnimationController(vsync: this);
  final _focusNode = FocusNode(
    debugLabel: 'FormErrorField',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final _contentKey = GlobalKey();

  late FormErrorScope _scope;
  int? _step;
  FormErrorRegistry? _registry;
  bool _checked = false;
  String? _serverError;
  Object? _valueAtServerError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = FormErrorScope.of(context);
    _step =
        context.dependOnInheritedWidgetOfExactType<FormErrorStepScope>()?.index;
    if (_registry != _scope.registry) {
      _registry?.unregister(this);
      _registry = _scope.registry..register(this);
    }
    _serverError = _scope.controller.serverErrors[widget.id];
  }

  @override
  void didUpdateWidget(FormErrorField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id || oldWidget.label != widget.label) {
      _registry?.scheduleSync();
    }
  }

  @override
  void dispose() {
    _registry?.unregister(this);
    _shake.dispose();
    _glow.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  FormFieldState<dynamic>? findInput() {
    FormFieldState<dynamic>? first;
    FormFieldState<dynamic>? withError;
    void visit(Element element) {
      if (withError != null) return;
      if (element is StatefulElement && element.state is FormFieldState) {
        final state = element.state as FormFieldState<dynamic>;
        first ??= state;
        if (state.hasError) withError = state;
        return;
      }
      element.visitChildElements(visit);
    }

    _contentKey.currentContext?.visitChildElements(visit);
    return withError ?? first;
  }

  int? get step => _step;

  String? get validatorMessage {
    final input = findInput();
    if (input == null) return null;
    if (!hasStaleServerError) return input.errorText;
    if (!_checked) return null;
    final dynamic field = input.widget;
    return field.validator?.call(input.value) as String?;
  }

  bool get hasStaleServerError {
    final forced = findInput()?.widget.forceErrorText;
    return forced != null &&
        forced == _serverError &&
        _scope.controller.serverErrors[widget.id] == null;
  }

  void rememberValue() => _valueAtServerError = findInput()?.value;

  bool get isKnownValid {
    final input = findInput();
    if (input == null) return false;
    return (_checked || input.hasInteractedByUser) && input.isValid;
  }

  bool get valueChanged => findInput()?.value != _valueAtServerError;

  Offset? get position {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero);
  }

  void markChecked() => _checked = true;

  void markUnchecked() => _checked = false;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void shake() {
    if (_reduceMotion || _scope.style.shakeOffset == 0) return;
    _shake
      ..duration = _scope.style.shakeDuration
      ..forward(from: 0);
  }

  Future<void> reveal({required bool focus}) async {
    final style = _scope.style;
    if (style.highlightDuration > Duration.zero) {
      _glow
        ..duration = style.highlightDuration
        ..forward(from: 0);
    }
    await Scrollable.ensureVisible(
      context,
      alignment: style.scrollAlignment,
      duration: _reduceMotion ? Duration.zero : style.scrollDuration,
      curve: style.scrollCurve,
    );
    if (!mounted || !focus) return;
    for (final node in _focusNode.traversalDescendants) {
      if (node.canRequestFocus) {
        node.requestFocus();
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _scope.style;
    Widget content = KeyedSubtree(
      key: _contentKey,
      child: widget.builder?.call(context, _serverError) ?? widget.child!,
    );
    if (widget.builder == null) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          content,
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            child: _serverError == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        _serverError!,
                        style: TextStyle(color: style.errorColor, fontSize: 12),
                      ),
                    ),
                  ),
          ),
        ],
      );
    }
    return Focus(
      focusNode: _focusNode,
      onFocusChange: (_) => _registry?.scheduleSync(),
      child: AnimatedBuilder(
        animation: _shake,
        builder: (context, child) => Transform.translate(
          offset: Offset(_shakeDx(style.shakeOffset), 0),
          child: child,
        ),
        child: CustomPaint(painter: _GlowPainter(_glow, style), child: content),
      ),
    );
  }

  double _shakeDx(double distance) {
    final t = _shake.value;
    if (t == 0 || t == 1) return 0;
    final swing = Curves.easeInOut.transform(1 - ((t * 6) % 2 - 1).abs());
    final side = (t * 3).floor().isEven ? 1 : -1;
    return side * swing * distance * (1 - t);
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.animation, this.style) : super(repaint: animation);

  final Animation<double> animation;
  final FormErrorStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t == 0 || t == 1) return;
    final strength = t < 0.15 ? t / 0.15 : 1 - (t - 0.15) / 0.85;
    final shape = RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(6),
      Radius.circular(style.borderRadius),
    );
    canvas
      ..drawRRect(
        shape,
        Paint()..color = style.errorColor.withAlpha((36 * strength).round()),
      )
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = style.errorColor.withAlpha((170 * strength).round()),
      );
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.animation != animation;
}
