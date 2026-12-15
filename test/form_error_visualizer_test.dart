// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_error_visualizer/form_error_visualizer.dart';

String? required(String? v) => v == null || v.isEmpty ? 'Required' : null;

void main() {
  late FormErrorController controller;
  setUp(() => controller = FormErrorController());
  tearDown(() => controller.dispose());

  Widget app({
    AutovalidateMode? mode,
    bool showPhone = true,
    bool reduceMotion = false,
    double gap = 600,
  }) {
    Widget input(String id, String label) => FormErrorField(
          key: ValueKey('field-$id'),
          id: id,
          label: label,
          child: TextFormField(key: ValueKey(id), validator: required),
        );
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(
          body: FormErrorVisualizer(
            controller: controller,
            autovalidateMode: mode,
            child: Column(
              children: [
                const FormErrorMap(),
                const FormErrorSummary(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        input('name', 'Name'),
                        SizedBox(height: gap),
                        FormErrorField.builder(
                          id: 'email',
                          label: 'Email',
                          builder: (context, serverError) => TextFormField(
                            key: const ValueKey('email'),
                            forceErrorText: serverError,
                            validator: required,
                          ),
                        ),
                        SizedBox(height: gap),
                        if (showPhone) input('phone', 'Phone'),
                      ],
                    ),
                  ),
                ),
                const FormErrorNavigator(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<String> ids() => [for (final e in controller.errors) e.id];
  List<FormFieldStatus> statuses() => [
        for (final f in controller.fields) f.status,
      ];
  bool focused(WidgetTester tester, String id) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(ValueKey(id)),
          matching: find.byType(EditableText),
        ),
      )
      .focusNode
      .hasFocus;

  testWidgets('starts with untouched fields and no panels', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(statuses(), List.filled(3, FormFieldStatus.untouched));
    expect(controller.hasErrors, isFalse);
    expect(find.textContaining('attention'), findsNothing);
  });

  testWidgets('validate lists errors in order and focuses the first', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(controller.validate(), isFalse);
    expect(ids(), ['name', 'email', 'phone']);
    await tester.pumpAndSettle();
    expect(find.text('3 fields need attention'), findsOneWidget);
    expect(find.textContaining('Error 1 of 3'), findsOneWidget);
    expect(focused(tester, 'name'), isTrue);
  });

  testWidgets('a valid form returns true', (tester) async {
    await tester.pumpWidget(app());
    for (final id in ['name', 'email', 'phone']) {
      await tester.ensureVisible(find.byKey(ValueKey(id)));
      await tester.enterText(find.byKey(ValueKey(id)), 'x');
    }
    expect(controller.validate(), isTrue);
    await tester.pumpAndSettle();
    expect(statuses(), List.filled(3, FormFieldStatus.valid));
  });

  testWidgets('tapping a summary row scrolls to the field', (tester) async {
    await tester.pumpWidget(app());
    controller.validate();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('phone')).hitTestable(), findsNothing);
    await tester.tap(find.textContaining('Phone', findRichText: true).first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('phone')).hitTestable(), findsOneWidget);
    expect(focused(tester, 'phone'), isTrue);
  });

  testWidgets('order stays correct after scrolling', (tester) async {
    await tester.pumpWidget(app());
    controller.validate();
    await tester.pumpAndSettle();
    await controllerGo(tester, controller.goTo('phone'));
    controller.refresh();
    expect(ids(), ['name', 'email', 'phone']);
  });

  testWidgets('next and previous wrap around', (tester) async {
    await tester.pumpWidget(app());
    controller.validate();
    await tester.pumpAndSettle();
    expect(controller.currentIndex, 0);
    await controllerGo(tester, controller.previous());
    expect(controller.currentIndex, 2);
    await controllerGo(tester, controller.next());
    expect(controller.currentIndex, 0);
  });

  testWidgets('server errors show, and clear only for the edited field', (
    tester,
  ) async {
    await tester.pumpWidget(app(gap: 10));
    await tester.enterText(find.byKey(const ValueKey('name')), 'a');
    await tester.enterText(find.byKey(const ValueKey('email')), 'b');
    await tester.enterText(find.byKey(const ValueKey('phone')), 'c');
    expect(controller.validate(), isTrue);
    controller.setServerErrors({
      'email': 'Taken',
      'phone': 'Blocked',
      'plan': 'Plan expired',
    });
    await tester.pumpAndSettle();
    expect(ids(), ['email', 'phone', 'plan']);
    expect(controller.errors.last.label, isNull);
    expect(find.text('Taken'), findsOneWidget);
    expect(find.text('Blocked'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('name')), 'aa');
    await tester.pumpAndSettle();
    expect(ids(), ['email', 'phone', 'plan']);

    await tester.enterText(find.byKey(const ValueKey('email')), 'bb');
    await tester.pumpAndSettle();
    expect(ids(), ['phone', 'plan']);
    expect(find.text('Taken'), findsNothing);

    expect(controller.validate(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.hasErrors, isFalse);
  });

  testWidgets('resubmitting unchanged values clears a forced error', (
    tester,
  ) async {
    await tester.pumpWidget(app(gap: 10));
    for (final id in ['name', 'email', 'phone']) {
      await tester.enterText(find.byKey(ValueKey(id)), 'x');
    }
    controller.setServerErrors({'email': 'Taken'});
    await tester.pumpAndSettle();
    expect(controller.validate(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.hasErrors, isFalse);
  });

  testWidgets('a validator error replaces a server error on submit',
      (tester) async {
    var limit = 10;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FormErrorVisualizer(
            controller: controller,
            child: FormErrorField.builder(
              id: 'amount',
              label: 'Amount',
              builder: (context, serverError) => TextFormField(
                initialValue: '5',
                forceErrorText: serverError,
                validator: (v) => int.parse(v!) > limit ? 'Too much' : null,
              ),
            ),
          ),
        ),
      ),
    );
    controller.setServerErrors({'amount': 'Declined'});
    await tester.pumpAndSettle();
    limit = 1;
    expect(controller.validate(), isFalse);
    expect(controller.errorFor('amount'), 'Too much');
    await tester.pumpAndSettle();
    expect(controller.errorFor('amount'), 'Too much');
    expect(find.text('Too much'), findsOneWidget);
  });

  testWidgets('follows autovalidation while typing', (tester) async {
    await tester.pumpWidget(
      app(mode: AutovalidateMode.onUserInteraction, gap: 10),
    );
    await tester.enterText(find.byKey(const ValueKey('email')), 'b');
    await tester.pumpAndSettle();
    expect(controller.fields[1].status, FormFieldStatus.valid);
    await tester.enterText(find.byKey(const ValueKey('email')), '');
    await tester.pumpAndSettle();
    expect(controller.errorFor('email'), 'Required');
  });

  testWidgets('follows validation on unfocus', (tester) async {
    await tester.pumpWidget(app(mode: AutovalidateMode.onUnfocus, gap: 10));
    await tester.tap(find.byKey(const ValueKey('name')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('email')));
    await tester.pumpAndSettle();
    expect(controller.errorFor('name'), 'Required');
  });

  testWidgets('a removed field takes its error with it', (tester) async {
    await tester.pumpWidget(app());
    controller.validate();
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(showPhone: false));
    await tester.pumpAndSettle();
    expect(ids(), ['name', 'email']);
  });

  testWidgets('reset clears everything', (tester) async {
    await tester.pumpWidget(app(gap: 10));
    await tester.enterText(find.byKey(const ValueKey('name')), 'a');
    controller.validate();
    controller.setServerErrors({'email': 'Taken'});
    await tester.pumpAndSettle();
    controller.reset();
    await tester.pumpAndSettle();
    expect(controller.hasErrors, isFalse);
    expect(statuses(), List.filled(3, FormFieldStatus.untouched));
  });

  testWidgets('shakes, but not with reduced motion', (tester) async {
    Future<double> maxShift({required bool reduceMotion}) async {
      await tester.pumpWidget(app(reduceMotion: reduceMotion));
      await tester.pumpAndSettle();
      final start = tester.getTopLeft(find.byKey(const ValueKey('name'))).dx;
      controller.validate();
      var shift = 0.0;
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final dx = tester.getTopLeft(find.byKey(const ValueKey('name'))).dx;
        if ((dx - start).abs() > shift) shift = (dx - start).abs();
      }
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(const ValueKey('name'))).dx, start);
      return shift;
    }

    expect(await maxShift(reduceMotion: false), greaterThan(3));
    expect(await maxShift(reduceMotion: true), 0);
  });

  testWidgets('summary rows are buttons for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app());
    controller.validate();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Phone, Required'), findsOneWidget);
    expect(find.bySemanticsLabel('Name, has an error'), findsOneWidget);
    handle.dispose();
  });

  test('using a detached controller explains the problem', () {
    expect(() => controller.validate(), throwsStateError);
  });
}

Future<void> controllerGo(WidgetTester tester, Future<bool> move) async {
  await tester.pumpAndSettle();
  expect(await move, isTrue);
}
