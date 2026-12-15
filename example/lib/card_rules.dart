import 'package:flutter/services.dart';

import 'app_strings.dart';

abstract final class CardRules {
  static String digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  static String? number(String value) {
    final number = digits(value);
    if (number.length < 13) return AppStrings.invalidCardNumber;
    var sum = 0;
    for (var i = 0; i < number.length; i++) {
      var digit = int.parse(number[number.length - 1 - i]);
      if (i.isOdd) digit = digit > 4 ? digit * 2 - 9 : digit * 2;
      sum += digit;
    }
    return sum % 10 == 0 ? null : AppStrings.invalidCardNumber;
  }

  static String? expiry(String value) {
    final text = digits(value);
    if (text.length != 4) return AppStrings.invalidExpiry;
    final month = int.parse(text.substring(0, 2));
    if (month < 1 || month > 12) return AppStrings.invalidExpiry;
    final year = 2000 + int.parse(text.substring(2));
    final firstInvalidDay = DateTime(year, month + 1);
    return DateTime.now().isBefore(firstInvalidDay) ? null : AppStrings.expired;
  }

  static String? cvv(String value) =>
      value.length < 3 ? AppStrings.invalidCvv : null;
}

class GroupedDigitsFormatter extends TextInputFormatter {
  const GroupedDigitsFormatter({
    required this.separator,
    required this.groupSize,
    required this.maxDigits,
  });

  final String separator;
  final int groupSize;
  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = CardRules.digits(newValue.text);
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    final cursor = newValue.selection.baseOffset.clamp(0, newValue.text.length);
    final digitsBeforeCursor =
        CardRules.digits(newValue.text.substring(0, cursor)).length;
    return TextEditingValue(
      text: _group(digits),
      selection: TextSelection.collapsed(
        offset: _group(
          digits.substring(0, digitsBeforeCursor.clamp(0, digits.length)),
        ).length,
      ),
    );
  }

  String _group(String digits) => [
        for (var i = 0; i < digits.length; i += groupSize)
          digits.substring(i, (i + groupSize).clamp(0, digits.length)),
      ].join(separator);
}
