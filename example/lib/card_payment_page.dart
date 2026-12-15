// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:form_error_visualizer/form_error_visualizer.dart';

import 'app_strings.dart';
import 'app_text_field.dart';
import 'card_preview.dart';
import 'card_rules.dart';

class CardPaymentPage extends StatefulWidget {
  const CardPaymentPage({super.key});

  @override
  State<CardPaymentPage> createState() => _CardPaymentPageState();
}

class _CardPaymentPageState extends State<CardPaymentPage> {
  final _errors = FormErrorController();
  final _number = TextEditingController();
  final _holder = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  final _cvvFocus = FocusNode();

  late final _preview = Listenable.merge(
    [_errors, _number, _holder, _expiry, _cvv, _cvvFocus],
  );

  @override
  void dispose() {
    _errors.dispose();
    _number.dispose();
    _holder.dispose();
    _expiry.dispose();
    _cvv.dispose();
    _cvvFocus.dispose();
    super.dispose();
  }

  void _pay() {
    if (!_errors.validate()) return;

    if (_number.text == AppStrings.declinedCard) {
      _errors.setServerErrors({'number': AppStrings.declined});
      return;
    }
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.paid)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.paymentTitle)),
      body: FormErrorVisualizer(
        controller: _errors,
        autovalidateMode: AutovalidateMode.onUnfocus,
        style: FormErrorStyle(errorColor: Theme.of(context).colorScheme.error),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ListenableBuilder(
                listenable: _preview,
                builder: (context, _) => CardPreview(
                  number: _number.text,
                  holder: _holder.text,
                  expiry: _expiry.text,
                  cvvLength: _cvv.text.length,
                  showBack: _cvvFocus.hasFocus,
                  invalidIds: {for (final error in _errors.errors) error.id},
                ),
              ),
              const SizedBox(height: 20),
              const FormErrorMap(),
              const FormErrorSummary(margin: EdgeInsets.only(bottom: 20)),
              AppTextField(
                id: 'number',
                label: AppStrings.cardNumber,
                controller: _number,
                helper: AppStrings.cardHint,
                keyboardType: TextInputType.number,
                autofillHint: AutofillHints.creditCardNumber,
                inputFormatters: const [
                  GroupedDigitsFormatter(
                    separator: ' ',
                    groupSize: 4,
                    maxDigits: 19,
                  ),
                ],
                validator: CardRules.number,
              ),
              AppTextField(
                id: 'holder',
                label: AppStrings.cardHolder,
                controller: _holder,
                autofillHint: AutofillHints.creditCardName,
                textCapitalization: TextCapitalization.words,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      id: 'expiry',
                      label: AppStrings.expiry,
                      hint: AppStrings.expiryFormat,
                      controller: _expiry,
                      keyboardType: TextInputType.number,
                      autofillHint: AutofillHints.creditCardExpirationDate,
                      inputFormatters: const [
                        GroupedDigitsFormatter(
                          separator: '/',
                          groupSize: 2,
                          maxDigits: 4,
                        ),
                      ],
                      validator: CardRules.expiry,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AppTextField(
                      id: 'cvv',
                      label: AppStrings.cvv,
                      controller: _cvv,
                      focusNode: _cvvFocus,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      autofillHint: AutofillHints.creditCardSecurityCode,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      validator: CardRules.cvv,
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _pay,
                  child: const Text(AppStrings.pay),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
