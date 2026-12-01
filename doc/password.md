# Password field

`MREPasswordField` and `MREPasswordFormField` wrap `MRETextField` with a
visibility toggle button, left-to-right direction lock inside RTL interfaces,
and live hardware Caps Lock warnings on desktop and web.

![Toggling password visibility and checking minimum length](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/password-field.gif)

<!-- snippet: basic -->
```dart
const field = MREPasswordField(labelText: 'Password', showClearButton: true);
```

## Validate inside a form

`MREPasswordFormField` checks required input and optional `minLength` using
`MREFieldsStrings` (`passwordEmpty` and `passwordTooShort`):

<!-- snippet: form -->
```dart
final form = Form(
  key: formKey,
  child: MREPasswordFormField(
    labelText: 'Create password',
    minLength: 8,
    autofillHints: const [AutofillHints.newPassword],
  ),
);
```

## Toggle button on its own

Use `MREPasswordVisibilityButton` directly when building a custom input:

<!-- snippet: toggle -->
```dart
final button = MREPasswordVisibilityButton(
  obscured: obscured,
  onPressed: toggle,
);
```
