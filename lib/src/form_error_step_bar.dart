import 'package:flutter/widgets.dart';

import 'common.dart';
import 'form_error.dart';
import 'form_error_controller.dart';
import 'form_error_field.dart';
import 'form_error_style.dart';

/// Shows all steps and marks the ones with errors.
class FormErrorStepBar extends StatelessWidget {
  const FormErrorStepBar({
    super.key,
    this.semanticLabelBuilder = defaultSemanticLabel,
  });

  final String Function(FormStepInfo step, int stepCount) semanticLabelBuilder;

  static String defaultSemanticLabel(FormStepInfo step, int stepCount) {
    final position = 'Step ${step.index + 1} of $stepCount, ${step.label}';
    return switch (step.errorCount) {
      0 => position,
      1 => '$position, 1 error',
      final count => '$position, $count errors',
    };
  }

  @override
  Widget build(BuildContext context) {
    final scope = FormErrorScope.of(context);
    final controller = scope.controller;
    final steps = controller.steps;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final step in steps)
          Expanded(
            child: controller.canOpenStep(step.index)
                ? Tappable(
                    label: semanticLabelBuilder(step, steps.length),
                    color: const Color(0x00000000),
                    onTap: () => controller.goToStep(step.index),
                    child: _step(controller, scope.style, step),
                  )
                : Semantics(
                    label: semanticLabelBuilder(step, steps.length),
                    excludeSemantics: true,
                    child: _step(controller, scope.style, step),
                  ),
          ),
      ],
    );
  }

  Widget _step(
    FormErrorController controller,
    FormErrorStyle style,
    FormStepInfo step,
  ) {
    const duration = Duration(milliseconds: 250);
    final current = step.index == controller.currentStep;
    final invalid = step.status == FormFieldStatus.invalid;
    final done = step.status == FormFieldStatus.valid && !current;
    final color = invalid
        ? style.errorColor
        : done
            ? style.validColor
            : current
                ? style.activeColor
                : style.untouchedColor;
    final filled = current || invalid || done;
    const onColor = Color(0xFFFFFFFF);

    Widget line({required bool visible, required bool reached}) => Expanded(
          child: AnimatedContainer(
            duration: duration,
            height: 2,
            color: !visible
                ? const Color(0x00000000)
                : reached
                    ? style.activeColor
                    : style.untouchedColor.withAlpha(90),
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              line(
                visible: step.index > 0,
                reached: step.index <= controller.currentStep,
              ),
              AnimatedContainer(
                duration: duration,
                width: 32,
                height: 32,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled ? color : color.withAlpha(0),
                  border: Border.all(color: color, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: color.withAlpha(current ? 70 : 0),
                      spreadRadius: current ? 4 : 0,
                    ),
                  ],
                ),
                child: invalid
                    ? const GlyphIcon(Glyph.mark, color: onColor, size: 18)
                    : done
                        ? const GlyphIcon(Glyph.check, color: onColor, size: 18)
                        : Text(
                            '${step.index + 1}',
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              color: filled ? onColor : color,
                              fontSize: 14,
                              height: 1,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
              ),
              line(
                visible: step.index < controller.steps.length - 1,
                reached: step.index < controller.currentStep,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              step.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: invalid ? style.errorColor : null,
                fontWeight: current ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
