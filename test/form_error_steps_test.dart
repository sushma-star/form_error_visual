// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_error_visualizer/form_error_visualizer.dart';

String? required(String? v) => v == null || v.isEmpty ? 'Required' : null;

void main() {
  late FormErrorController controller;
  setUp(() => controller = FormErrorController());
  tearDown(() => controller.dispose());

  Widget input(String id, AutovalidateMode? mode) => FormErrorField.builder(
        id: id,
        label: id.toUpperCase(),
        builder: (context, serverError) => TextFormField(
          key: ValueKey(id),
          forceErrorText: serverError,
          autovalidateMode: mode,
          validator: required,
        ),
      );

  Widget app({AutovalidateMode? mode, int count = 3, double gap = 10}) {
    final steps = [
      FormErrorStep(
        label: 'Contact',
        child: Column(
          children: [
            input('name', mode),
            SizedBox(height: gap),
            input('email', mode)
          ],
        ),
      ),
      FormErrorStep(
        label: 'Address',
        child: Column(
          children: [
            input('city', mode),
            TextFormField(key: const ValueKey('plain'), validator: required),
          ],
        ),
      ),
      FormErrorStep(label: 'Pay', child: input('upi', mode)),
    ];
    return MaterialApp(
      home: Scaffold(
        body: FormErrorVisualizer(
          controller: controller,
          child: SingleChildScrollView(
            child: Column(
              children: [
                const FormErrorStepBar(),
                const FormErrorSummary(),
                FormErrorSteps(steps: steps.take(count).toList()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Finder key(String id) => find.byKey(ValueKey(id));
  List<FormFieldStatus> statuses() =>
      [for (final s in controller.steps) s.status];
  bool focused(WidgetTester tester, String id) => tester
      .widget<EditableText>(
        find.descendant(of: key(id), matching: find.byType(EditableText)),
      )
      .focusNode
      .hasFocus;

  Future<void> fill(WidgetTester tester, List<String> ids) async {
    for (final id in ids) {
      await tester.enterText(key(id), 'x');
    }
    await tester.pumpAndSettle();
  }

  testWidgets('next checks only the current step', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(controller.steps.map((s) => s.label), ['Contact', 'Address', 'Pay']);
    expect(key('city'), findsNothing);

    expect(controller.nextStep(), isFalse);
    await tester.pumpAndSettle();
    expect(controller.currentStep, 0);
    expect([for (final e in controller.errors) e.id], ['name', 'email']);
    expect(controller.steps.first.errorCount, 2);
    expect(focused(tester, 'name'), isTrue);
    expect(statuses(), [
      FormFieldStatus.invalid,
      FormFieldStatus.untouched,
      FormFieldStatus.untouched,
    ]);

    await fill(tester, ['name', 'email']);
    expect(controller.nextStep(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.currentStep, 1);
    expect(controller.hasErrors, isFalse);
    expect(statuses().first, FormFieldStatus.valid);
    expect(key('city'), findsOneWidget);
    expect(key('name'), findsNothing);
  });

  testWidgets('next also checks inputs without a FormErrorField',
      (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    controller.goToStep(1);
    await tester.pumpAndSettle();
    await fill(tester, ['city']);
    expect(controller.nextStep(), isFalse);
    await fill(tester, ['plain']);
    expect(controller.nextStep(), isTrue);
  });

  testWidgets('validate opens the first step with an error', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await fill(tester, ['name', 'email']);
    controller.goToStep(2);
    await tester.pumpAndSettle();
    expect(controller.isLastStep, isTrue);
    expect(controller.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(controller.currentStep, 1);
    expect(focused(tester, 'city'), isTrue);
    expect([for (final e in controller.errors) e.id], ['city', 'upi']);

    await tester.tap(find.textContaining('UPI', findRichText: true).first);
    await tester.pumpAndSettle();
    expect(controller.currentStep, 2);
    expect(focused(tester, 'upi'), isTrue);
  });

  testWidgets('a server error opens its step and keeps all values',
      (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await fill(tester, ['name', 'email']);
    controller.nextStep();
    await tester.pumpAndSettle();
    await fill(tester, ['city', 'plain']);
    controller.nextStep();
    await tester.pumpAndSettle();
    await fill(tester, ['upi']);
    expect(controller.validate(), isTrue);

    controller.setServerErrors({'email': 'Taken'});
    await tester.pumpAndSettle();
    expect(controller.currentStep, 0);
    expect(statuses().first, FormFieldStatus.invalid);
    expect(find.text('Taken'), findsOneWidget);
    expect(find.text('x'), findsNWidgets(2));

    expect(controller.nextStep(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.hasErrors, isFalse);
    expect(controller.validate(), isTrue);
  });

  testWidgets('the bar opens only steps already reached', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay'));
    await tester.pumpAndSettle();
    expect(controller.currentStep, 0);

    await fill(tester, ['name', 'email']);
    controller.nextStep();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contact'));
    await tester.pumpAndSettle();
    expect(controller.currentStep, 0);
    await tester.tap(find.text('Address'));
    await tester.pumpAndSettle();
    expect(controller.currentStep, 1);
    controller.previousStep();
    expect(controller.currentStep, 0);
  });

  testWidgets('reset returns to the first step', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    controller.goToStep(2);
    controller.validate();
    await tester.pumpAndSettle();
    controller.reset();
    await tester.pumpAndSettle();
    expect(controller.currentStep, 0);
    expect(controller.canOpenStep(1), isFalse);
    expect(statuses(), List.filled(3, FormFieldStatus.untouched));
  });

  testWidgets('removing the open step shows the last one', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    controller.goToStep(2);
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(count: 2));
    await tester.pumpAndSettle();
    expect(controller.currentStep, 1);
    expect(key('city'), findsOneWidget);
  });

  testWidgets('opening a step scrolls back to its top', (tester) async {
    await tester.pumpWidget(app(gap: 900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(key('email'));
    await tester.pumpAndSettle();
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    expect(position.pixels, greaterThan(100));
    controller.goToStep(1);
    await tester.pumpAndSettle();
    expect(key('city').hitTestable(), findsOneWidget);
  });

  for (final mode in [
    AutovalidateMode.onUnfocus,
    AutovalidateMode.onUserInteraction,
  ]) {
    testWidgets('${mode.name} on the inputs leaves other steps alone',
        (tester) async {
      await tester.pumpWidget(app(mode: mode));
      await tester.pumpAndSettle();
      await tester.enterText(key('name'), 'x');
      await tester.enterText(key('name'), '');
      await tester.tap(key('email'));
      await tester.pumpAndSettle();
      expect([for (final e in controller.errors) e.id], ['name']);
    });
  }

  testWidgets('steps describe themselves to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    controller.nextStep();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Step 1 of 3, Contact, 2 errors'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Step 3 of 3, Pay'), findsOneWidget);
    handle.dispose();
  });
}
