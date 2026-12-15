import 'package:flutter/widgets.dart';

import 'common.dart';
import 'form_error.dart';
import 'form_error_field.dart';

/// A strip with one colored segment per field.
class FormErrorMap extends StatelessWidget {
  const FormErrorMap({
    super.key,
    this.thickness = 6,
    this.spacing = 4,
    this.semanticLabelBuilder = defaultSemanticLabel,
  });

  final double thickness;

  final double spacing;

  final String Function(FormFieldInfo field) semanticLabelBuilder;

  static String defaultSemanticLabel(FormFieldInfo field) =>
      '${field.label}, ${switch (field.status) {
        FormFieldStatus.untouched => 'not filled in yet',
        FormFieldStatus.valid => 'valid',
        FormFieldStatus.invalid => 'has an error',
      }}';

  @override
  Widget build(BuildContext context) {
    final scope = FormErrorScope.of(context);
    final style = scope.style;
    return Row(
      children: [
        for (final field in scope.controller.fields)
          Expanded(
            child: Tappable(
              key: ValueKey(('form_error_map', field.id)),
              label: semanticLabelBuilder(field),
              color: const Color(0x00000000),
              onTap: () => scope.controller.goTo(field.id),
              child: SizedBox(
                height: 32,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    margin: EdgeInsets.symmetric(horizontal: spacing / 2),
                    height: field.status == FormFieldStatus.invalid
                        ? thickness + 4
                        : thickness,
                    decoration: BoxDecoration(
                      color: switch (field.status) {
                        FormFieldStatus.untouched =>
                          style.untouchedColor.withAlpha(90),
                        FormFieldStatus.valid => style.validColor,
                        FormFieldStatus.invalid => style.errorColor,
                      },
                      borderRadius: BorderRadius.circular(thickness),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
