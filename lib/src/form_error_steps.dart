import 'package:flutter/widgets.dart';

import 'form_error_field.dart';

/// One step of a [FormErrorSteps] form.
@immutable
class FormErrorStep {
  const FormErrorStep({required this.label, required this.child});

  final String label;

  final Widget child;
}

/// Splits a form into steps and shows the current one.
class FormErrorSteps extends StatefulWidget {
  const FormErrorSteps({
    super.key,
    required this.steps,
    this.transitionDuration = const Duration(milliseconds: 280),
  });

  final List<FormErrorStep> steps;

  final Duration transitionDuration;

  @override
  State<FormErrorSteps> createState() => FormErrorStepsState();
}

class FormErrorStepsState extends State<FormErrorSteps> {
  FormErrorRegistry? _registry;

  List<String> get labels => [for (final step in widget.steps) step.label];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final registry = FormErrorScope.of(context).registry;
    if (_registry != registry) {
      _registry?.detachSteps(this);
      _registry = registry..attachSteps(this);
    }
  }

  @override
  void didUpdateWidget(FormErrorSteps oldWidget) {
    super.didUpdateWidget(oldWidget);
    _registry?.scheduleSync();
  }

  @override
  void dispose() {
    _registry?.detachSteps(this);
    super.dispose();
  }

  List<FormFieldState<dynamic>> inputsOf(int step) {
    final inputs = <FormFieldState<dynamic>>[];
    void visit(Element element, bool inside) {
      final widget = element.widget;
      if (widget is FormErrorStepScope) {
        if (widget.index != step) return;
        inside = true;
      }
      if (inside && element is StatefulElement) {
        final state = element.state;
        if (state is FormFieldState<dynamic>) inputs.add(state);
      }
      element.visitChildElements((child) => visit(child, inside));
    }

    context.visitChildElements((child) => visit(child, false));
    return inputs;
  }

  void scrollToTop() {
    final style = FormErrorScope.of(context).style;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    Scrollable.ensureVisible(
      context,
      duration: still ? Duration.zero : style.scrollDuration,
      curve: style.scrollCurve,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = FormErrorScope.of(context).controller.currentStep;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = still ? Duration.zero : widget.transitionDuration;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        for (var i = 0; i < widget.steps.length; i++)
          Offstage(
            offstage: i != current,
            child: ExcludeFocus(
              excluding: i != current,
              child: AnimatedSlide(
                duration: duration,
                curve: Curves.easeOutCubic,
                offset: Offset((i - current).sign * 0.06, 0),
                child: AnimatedOpacity(
                  duration: duration,
                  opacity: i == current ? 1 : 0,
                  child: FormErrorStepScope(
                    index: i,
                    child: widget.steps[i].child,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
