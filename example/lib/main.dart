// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:form_error_visualizer/form_error_visualizer.dart';

import 'app_strings.dart';

void main() => runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.teal,
          inputDecorationTheme:
              const InputDecorationTheme(border: OutlineInputBorder()),
        ),
        home: const AccountFormPage(),
      ),
    );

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

  Widget _field(
    String id,
    String label, {
    TextEditingController? controller,
    String? helper,
    String pattern = '.',
    String message = AppStrings.required,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: FormErrorField.builder(
        id: id,
        label: label,
        builder: (context, serverError) => TextFormField(
          controller: controller,
          forceErrorText: serverError,
          decoration: InputDecoration(labelText: label, helperText: helper),
          validator: (value) {
            if (value == null || value.isEmpty) return AppStrings.required;
            return RegExp(pattern).hasMatch(value) ? null : message;
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.title)),
      body: FormErrorVisualizer(
        controller: _errors,
        style: FormErrorStyle(errorColor: Theme.of(context).colorScheme.error),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const FormErrorMap(),
              const FormErrorSummary(margin: EdgeInsets.only(bottom: 20)),
              _field('name', AppStrings.name),
              _field(
                'email',
                AppStrings.email,
                controller: _email,
                helper: AppStrings.emailHint,
                pattern: r'^\S+@\S+\.\S+$',
                message: AppStrings.invalidEmail,
              ),
              _field(
                'phone',
                AppStrings.phone,
                pattern: r'^\d{10}$',
                message: AppStrings.invalidPhone,
              ),
              const FormErrorNavigator(margin: EdgeInsets.only(bottom: 12)),
              FilledButton(
                onPressed: _submit,
                child: const Text(AppStrings.submit),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
