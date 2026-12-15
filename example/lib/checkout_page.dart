// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:form_error_visualizer/form_error_visualizer.dart';

import 'app_strings.dart';
import 'app_text_field.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _errors = FormErrorController();
  final _pinCode = TextEditingController();

  @override
  void dispose() {
    _errors.dispose();
    _pinCode.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_errors.isLastStep) {
      _errors.nextStep();
      return;
    }
    if (!_errors.validate()) return;

    if (_pinCode.text == AppStrings.blockedPinCode) {
      _errors.setServerErrors({'pinCode': AppStrings.noDelivery});
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.ordered)),
    );
  }

  List<TextInputFormatter> _digits(int length) => [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(length),
      ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.checkoutTitle)),
      body: FormErrorVisualizer(
        controller: _errors,
        style: FormErrorStyle(
          errorColor: colors.error,
          activeColor: colors.primary,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const FormErrorStepBar(),
              const SizedBox(height: 20),
              const FormErrorSummary(margin: EdgeInsets.only(bottom: 20)),
              FormErrorSteps(
                steps: [
                  FormErrorStep(label: AppStrings.contact, child: _contact()),
                  FormErrorStep(label: AppStrings.address, child: _address()),
                  FormErrorStep(label: AppStrings.payment, child: _payment()),
                ],
              ),
              ListenableBuilder(
                listenable: _errors,
                builder: (context, _) => _buttons(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contact() {
    return Column(
      children: [
        const AppTextField(
          id: 'name',
          label: AppStrings.name,
          textCapitalization: TextCapitalization.words,
        ),
        AppTextField(
          id: 'phone',
          label: AppStrings.phone,
          keyboardType: TextInputType.phone,
          inputFormatters: _digits(10),
          validator: (value) =>
              value.length == 10 ? null : AppStrings.invalidPhone,
        ),
      ],
    );
  }

  Widget _address() {
    return Column(
      children: [
        const AppTextField(id: 'street', label: AppStrings.street),
        const AppTextField(id: 'city', label: AppStrings.city),
        AppTextField(
          id: 'pinCode',
          label: AppStrings.pinCode,
          controller: _pinCode,
          helper: AppStrings.pinCodeHint,
          keyboardType: TextInputType.number,
          inputFormatters: _digits(6),
          validator: (value) =>
              value.length == 6 ? null : AppStrings.invalidPinCode,
        ),
      ],
    );
  }

  Widget _payment() {
    return AppTextField(
      id: 'upi',
      label: AppStrings.upi,
      hint: AppStrings.upiFormat,
      keyboardType: TextInputType.emailAddress,
      validator: (value) => RegExp(r'^[\w.-]+@[a-zA-Z]+$').hasMatch(value)
          ? null
          : AppStrings.invalidUpi,
    );
  }

  Widget _buttons() {
    return Row(
      children: [
        if (_errors.currentStep > 0) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: _errors.previousStep,
              child: const Text(AppStrings.back),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: FilledButton(
            onPressed: _continue,
            child: Text(
              _errors.isLastStep ? AppStrings.placeOrder : AppStrings.next,
            ),
          ),
        ),
      ],
    );
  }
}
