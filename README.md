# form_error_visualizer

Show every error in a Flutter form at a glance, and take the user straight to it.

![A form with the error summary, status map and navigator](https://raw.githubusercontent.com/YOUR_GITHUB_NAME/form_error_visualizer/main/screenshots/errors.png)
![A card payment form with a declined card](https://raw.githubusercontent.com/YOUR_GITHUB_NAME/form_error_visualizer/main/screenshots/payment.png)

- **Summary:** a panel listing all errors. Tap one to go to its field.
- **Status map:** one segment per field, grey, green or red.
- **Navigator:** previous and next buttons for long forms.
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
                // Send the form.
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

## Controller

| Member | What it does |
| --- | --- |
| `validate()` | Runs the validators and returns whether the form is valid |
| `setServerErrors(map)` | Shows errors from your API |
| `clearServerErrors([id])` | Removes one server error, or all |
| `errors`, `fields` | The current errors, and the status of every field |
| `errorFor(id)` | The message for one field |
| `goTo(id)`, `next()`, `previous()` | Moves to a field or error |
| `reset()` | Restores initial values and removes all errors |

The controller is a `ChangeNotifier`, so you can listen to it to build your own widgets.

## Style and translation

```dart
FormErrorVisualizer(
  controller: _errors,
  style: const FormErrorStyle(
    errorColor: Color(0xFFB00020), // or your theme's error color
    borderRadius: 16,
    shakeOffset: 0, // no shaking
  ),
  child: ...,
)

FormErrorSummary(titleBuilder: (count) => '$count తప్పులు ఉన్నాయి')
```

## Good to know

- Only fields which are built can be validated. A lazy `ListView` removes fields that are off screen, so use `SingleChildScrollView` with a `Column` for forms. This is how Flutter's own `Form` works too.
- Inputs without a `FormErrorField` are validated, but are not listed.
- If you call `Form.of(context).validate()` yourself, call `controller.refresh()` afterwards.

See the [example](example/lib) for a card payment form and a sign-up form.
