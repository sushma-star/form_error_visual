import 'package:flutter/widgets.dart';

import 'common.dart';
import 'form_error.dart';
import 'form_error_field.dart';

/// A panel that lists every error. Tap one to go to its field.
class FormErrorSummary extends StatelessWidget {
  const FormErrorSummary({
    super.key,
    this.titleBuilder = defaultTitle,
    this.maxVisible,
    this.moreBuilder = defaultMore,
    this.margin = EdgeInsets.zero,
  }) : assert(maxVisible == null || maxVisible > 0);

  final String Function(int count) titleBuilder;

  final int? maxVisible;

  final String Function(int hiddenCount) moreBuilder;

  final EdgeInsetsGeometry margin;

  static String defaultTitle(int count) =>
      count == 1 ? '1 field needs attention' : '$count fields need attention';

  static String defaultMore(int hiddenCount) => '+$hiddenCount more';

  @override
  Widget build(BuildContext context) {
    final scope = FormErrorScope.of(context);
    final errors = scope.controller.errors;
    return Reveal(
      visible: errors.isNotEmpty,
      child: Padding(
        key: const ValueKey('summary'),
        padding: margin,
        child: _panel(context, scope, errors),
      ),
    );
  }

  Widget _panel(
    BuildContext context,
    FormErrorScope scope,
    List<FormError> errors,
  ) {
    final style = scope.style;
    final shown = errors.take(maxVisible ?? errors.length).toList();
    final hidden = errors.length - shown.length;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      decoration: BoxDecoration(
        color: style.errorColor.withAlpha(18),
        border: Border.all(color: style.errorColor.withAlpha(90)),
        borderRadius: BorderRadius.circular(style.borderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
            child: Row(
              children: [
                GlyphIcon(Glyph.alert, color: style.errorColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      titleBuilder(errors.length),
                      style: TextStyle(
                        color: style.errorColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final error in shown) _row(scope, error),
          if (hidden > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(38, 6, 8, 6),
              child: Text(
                moreBuilder(hidden),
                style: TextStyle(color: style.errorColor, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(FormErrorScope scope, FormError error) {
    final label = error.label;
    final text = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(38, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (label != null)
                    TextSpan(
                      text: '$label  ',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  TextSpan(text: error.message),
                ],
              ),
              style: const TextStyle(fontSize: 14),
            ),
          ),
          if (label != null)
            GlyphIcon(Glyph.forward, color: scope.style.errorColor, size: 18),
        ],
      ),
    );
    if (label == null) return text;
    return Tappable(
      label: '$label, ${error.message}',
      color: scope.style.errorColor,
      onTap: () => scope.controller.goTo(error.id),
      child: text,
    );
  }
}
