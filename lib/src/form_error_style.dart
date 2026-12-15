import 'package:flutter/widgets.dart';

/// Colors, sizes and timings for all widgets in this package.
@immutable
class FormErrorStyle {
  const FormErrorStyle({
    this.errorColor = const Color(0xFFD32F2F),
    this.validColor = const Color(0xFF2E7D32),
    this.untouchedColor = const Color(0xFF9E9E9E),
    this.activeColor = const Color(0xFF1565C0),
    this.borderRadius = 12,
    this.shakeOffset = 8,
    this.shakeDuration = const Duration(milliseconds: 450),
    this.highlightDuration = const Duration(milliseconds: 1200),
    this.scrollDuration = const Duration(milliseconds: 350),
    this.scrollCurve = Curves.easeOutCubic,
    this.scrollAlignment = 0.2,
  });

  final Color errorColor;

  final Color validColor;

  final Color untouchedColor;

  final Color activeColor;

  final double borderRadius;

  final double shakeOffset;

  final Duration shakeDuration;

  final Duration highlightDuration;

  final Duration scrollDuration;

  final Curve scrollCurve;

  final double scrollAlignment;
}
