// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:form_error_visualizer/form_error_visualizer.dart';

import 'app_strings.dart';
import 'app_text_field.dart';

class AccountFormPage extends StatefulWidget {
  const AccountFormPage({super.key});

  @override
  State<AccountFormPage> createState() => _AccountFormPageState();
}

class _AccountFormPageState extends State<AccountFormPage> {
  final _errors = FormErrorController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _errors.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_errors.validate()) return;

    if (_email.text == AppStrings.takenEmail) {
      _errors.setServerErrors({'email': AppStrings.emailTaken});
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.created)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.accountTitle)),
      body: FormErrorVisualizer(
        controller: _errors,
        style: FormErrorStyle(errorColor: Theme.of(context).colorScheme.error),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const FormErrorMap(),
              const FormErrorSummary(margin: EdgeInsets.only(bottom: 20)),
              const AppTextField(
                id: 'name',
                label: AppStrings.name,
                textCapitalization: TextCapitalization.words,
              ),
              AppTextField(
                id: 'email',
                label: AppStrings.email,
                controller: _email,
                helper: AppStrings.emailHint,
                keyboardType: TextInputType.emailAddress,
                validator: (value) => RegExp(r'^\S+@\S+\.\S+$').hasMatch(value)
                    ? null
                    : AppStrings.invalidEmail,
              ),
              AppTextField(
                id: 'phone',
                label: AppStrings.phone,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (value) =>
                    value.length == 10 ? null : AppStrings.invalidPhone,
              ),
              const FormErrorNavigator(margin: EdgeInsets.only(bottom: 12)),
              FilledButton(
                onPressed: _submit,
                child: const Text(AppStrings.createAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
