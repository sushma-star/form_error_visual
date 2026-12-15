import 'package:flutter/widgets.dart';

import 'common.dart';
import 'form_error_field.dart';

/// A bar with buttons for the previous and next error.
class FormErrorNavigator extends StatelessWidget {
  const FormErrorNavigator({
    super.key,
    this.positionBuilder = defaultPosition,
    this.previousLabel = 'Previous error',
    this.nextLabel = 'Next error',
    this.margin = EdgeInsets.zero,
  });

  final String Function(int current, int total) positionBuilder;

  final String previousLabel;

  final String nextLabel;

  final EdgeInsetsGeometry margin;

  static String defaultPosition(int current, int total) {
    if (current > 0) return 'Error $current of $total';
    return total == 1 ? '1 error' : '$total errors';
  }

  @override
  Widget build(BuildContext context) {
    final scope = FormErrorScope.of(context);
    final controller = scope.controller;
    final style = scope.style;
    final errors = controller.errors;
    final message =
        controller.currentIndex < 0 ? null : errors[controller.currentIndex];

    Widget button(Glyph glyph, String label, VoidCallback onTap) => Tappable(
          label: label,
          color: style.errorColor,
          onTap: onTap,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: GlyphIcon(glyph, color: style.errorColor, size: 22),
            ),
          ),
        );

    return Reveal(
      visible: errors.isNotEmpty,
      child: Padding(
        key: const ValueKey('navigator'),
        padding: margin,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4),
          decoration: BoxDecoration(
            color: style.errorColor.withAlpha(18),
            border: Border.all(color: style.errorColor.withAlpha(90)),
            borderRadius: BorderRadius.circular(style.borderRadius),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: positionBuilder(
                          controller.currentIndex + 1,
                          errors.length,
                        ),
                        style: TextStyle(
                          color: style.errorColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (message != null)
                        TextSpan(text: '  ${message.label ?? message.message}'),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              button(Glyph.back, previousLabel, controller.previous),
              button(Glyph.forward, nextLabel, controller.next),
            ],
          ),
        ),
      ),
    );
  }
}
