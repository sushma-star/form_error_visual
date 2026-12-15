// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:form_error_visualizer/form_error_visualizer.dart';

import 'app_strings.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.id,
    required this.label,
    this.controller,
    this.focusNode,
    this.helper,
    this.hint,
    this.validator,
    this.keyboardType,
    this.autofillHint,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
  });

  final String id;
  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? helper;
  final String? hint;
  final String? Function(String value)? validator;
  final TextInputType? keyboardType;
  final String? autofillHint;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: FormErrorField.builder(
        id: id,
        label: label,
        builder: (context, serverError) => TextFormField(
          controller: controller,
          focusNode: focusNode,
          forceErrorText: serverError,
          keyboardType: keyboardType,
          autofillHints: autofillHint == null ? null : [autofillHint!],
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          obscureText: obscureText,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: label,
            helperText: helper,
            hintText: hint,
          ),
          validator: (value) {
            final text = value?.trim() ?? '';
            return text.isEmpty ? AppStrings.required : validator?.call(text);
          },
        ),
      ),
    );
  }
}
