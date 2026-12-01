# Password field

`MREPasswordField` and `MREPasswordFormField` wrap `MRETextField` with a
visibility toggle button, left-to-right direction lock inside RTL interfaces,
live hardware Caps Lock warnings on desktop and web, and password-creation
strength rules with a live requirement checklist.

![Creating a strong password with live rule checklist and visibility toggle](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/password-field.gif)

<!-- snippet: basic -->
```dart
const field = MREPasswordField(labelText: 'Password', showClearButton: true);
```

## Password creation rules & confirmation

When registering a new account, pass `isNewPassword: true` (`AutofillHints.newPassword`),
`rules: MREPasswordRules.strong` (or a custom `MREPasswordRules(...)`), and
`showChecklist: true` to render `MREPasswordChecklist` underneath. Pair a second
`MREPasswordFormField` with `confirmOf: passwordController` to verify matching
input:

<!-- snippet: rules -->
```dart
final form = MREAutofillScope(
  child: Form(
    key: formKey,
    child: Column(
      children: [
        MREPasswordFormField(
          controller: passwordController,
          labelText: 'Create password',
          isNewPassword: true,
          rules: MREPasswordRules.strong,
          identity: [email],
          showChecklist: true,
        ),
        const SizedBox(height: 12),
        MREPasswordFormField(
          labelText: 'Confirm password',
          isNewPassword: true,
          confirmOf: () => passwordController.text,
        ),
      ],
    ),
  ),
);
```

`MREPasswordRules` checks minimum/maximum length, uppercase, lowercase, digits,
symbols, whitespace rejection, common breached passwords (`mreCommonPasswords`),
and similarity against `identity` (such as the user's email or username).

## Custom checklist UI, callbacks & headless evaluation

Replace the default checklist with your own strength bar or chips via
`checklistBuilder`, listen to live `MREPasswordEvaluation` updates via
`onEvaluationChanged`, or call `MREPasswordValidators.evaluate(password)`
directly inside a Cubit/BLoC with no widget on screen:

<!-- snippet: custom_checklist -->
```dart
final field = MREPasswordFormField(
  labelText: 'Create password',
  isNewPassword: true,
  rules: MREPasswordRules.strong,
  onEvaluationChanged: onEvaluation,
  checklistBuilder: (context, eval) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      LinearProgressIndicator(value: eval.progress),
      Text('${eval.satisfiedCount} / ${eval.totalCount} requirements met'),
    ],
  ),
);
```

## Sign-in validation

For sign-in screens where you only want non-empty or minimum-length checks
without revealing creation rules:

<!-- snippet: form -->
```dart
final form = Form(
  key: formKey,
  child: MREPasswordFormField(labelText: 'Sign-in password', minLength: 8),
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
