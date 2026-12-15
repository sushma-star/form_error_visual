# form_error_visualizer

Show every error in a Flutter form at a glance, and take the user straight to it.

- **Summary:** a panel listing all errors. Tap one to go to its field.
- **Status map:** one segment per field, grey, green or red.
- **Navigator:** previous and next buttons for long forms.
- **Multi-step forms:** a step bar that marks the steps with errors.
- **Effects:** invalid fields shake, and the field you jump to glows.
- **Server errors:** show what your API rejected, on the right field. Each error disappears when the user edits that field.
- Works with any `FormField`: text fields, dropdowns, checkboxes and your own.
- Works with Material, Cupertino or your own design. No third-party dependencies.
- Supports screen readers, keyboard use and reduced motion.

## Install

```sh
flutter pub add form_error_visualizer
```

Needs Flutter 3.24 or later.

## Use

Replace `Form` with `FormErrorVisualizer`, and wrap each input in a `FormErrorField`.

```dart
class _SignUpState extends State<SignUp> {
  final _errors = FormErrorController();

  @override
  void dispose() {
    _errors.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormErrorVisualizer(
      controller: _errors,
      child: Column(
        children: [
          const FormErrorMap(),
          const FormErrorSummary(),
          FormErrorField(
            id: 'email',
            label: 'Email',
            child: TextFormField(
              validator: (v) => v!.contains('@') ? null : 'Enter a valid email',
            ),
          ),
          FilledButton(
            onPressed: () {
              if (_errors.validate()) {
                submitForm();
              }
            },
            child: const Text('Sign up'),
          ),
        ],
      ),
    );
  }
}
```

`validate()` runs all validators. If something is wrong, the invalid fields shake and the first one is scrolled into view and focused.

## Server errors

Pass a map from field id to message:

```dart
_errors.setServerErrors({'email': 'This email already has an account'});
```

With BLoC, do this in a listener:

```dart
BlocListener<SignUpBloc, SignUpState>(
  listener: (context, state) {
    if (state is SignUpRejected) _errors.setServerErrors(state.fieldErrors);
  },
  child: ...,
)
```

`FormErrorField` shows the message on a line below the input. To show it in the input's own error style, use the builder:

```dart
FormErrorField.builder(
  id: 'email',
  label: 'Email',
  builder: (context, serverError) => TextFormField(
    forceErrorText: serverError,
    validator: validateEmail,
  ),
)
```

A key that matches no field is still listed in the summary, so no message is lost.

## Multi-step forms

Put each step in a `FormErrorStep`, and show a `FormErrorStepBar` above them:

```dart
FormErrorVisualizer(
  controller: _errors,
  child: Column(
    children: [
      const FormErrorStepBar(),
      const FormErrorSummary(),
      FormErrorSteps(
        steps: [
          FormErrorStep(label: 'Contact', child: contactFields()),
          FormErrorStep(label: 'Address', child: addressFields()),
          FormErrorStep(label: 'Payment', child: paymentFields()),
        ],
      ),
      FilledButton(onPressed: _continue, child: const Text('Continue')),
    ],
  ),
)

void _continue() {
  if (!_errors.isLastStep) {
    _errors.nextStep();
  } else if (_errors.validate()) {
    submitForm();
  }
}
```

- `nextStep()` checks only the current step, and opens the next one if it is valid.
- `validate()` checks all steps, and opens the first one with an error.
- Tapping an error, or calling `goTo` or `setServerErrors`, opens the right step.
- All steps keep their values. Users can tap the bar to return to steps they have reached.
- To validate while the user is typing, set `autovalidateMode` on each input instead of on the form. On the form, Flutter can check later steps too early.

## Controller

| Member | What it does |
| --- | --- |
| `validate()` | Runs the validators and returns whether the form is valid |
| `setServerErrors(map)` | Shows errors from your API |
| `clearServerErrors([id])` | Removes one server error, or all |
| `errors`, `fields` | The current errors, and the status of every field |
| `errorFor(id)` | The message for one field |
| `goTo(id)`, `next()`, `previous()` | Moves to a field or error |
| `nextStep()`, `previousStep()`, `goToStep(index)` | Moves between steps |
| `steps`, `currentStep`, `isLastStep` | The status of every step, and where the user is |
| `reset()` | Restores initial values and removes all errors |

The controller is a `ChangeNotifier`, so you can listen to it to build your own widgets.

## Style and text

```dart
FormErrorVisualizer(
  controller: _errors,
  style: const FormErrorStyle(
    errorColor: Color(0xFFB00020),
    borderRadius: 16,
    shakeOffset: 0,
  ),
  child: ...,
)

FormErrorSummary(titleBuilder: (count) => 'Please fix $count fields')
```

## Good to know

- Only fields which are built can be validated. A lazy `ListView` removes fields that are off screen, so use `SingleChildScrollView` with a `Column` for forms. This is how Flutter's own `Form` works too.
- Inputs without a `FormErrorField` are validated, but are not listed.
- If you call `Form.of(context).validate()` yourself, call `controller.refresh()` afterwards.

See the [example](example/lib) for a multi-step checkout, a card payment form and a sign-up form.
