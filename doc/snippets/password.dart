// Compiled snippets embedded in the Password API docs and guide.
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

/// Basic password input with visibility toggle and clear button.
Widget basicPassword() {
  // #region basic
  const field = MREPasswordField(labelText: 'Password', showClearButton: true);
  // #endregion basic

  return field;
}

/// Validated password form field with minimum length.
Widget passwordForm(GlobalKey<FormState> formKey) {
  // #region form
  final form = Form(
    key: formKey,
    child: MREPasswordFormField(
      labelText: 'Create password',
      minLength: 8,
      autofillHints: const [AutofillHints.newPassword],
    ),
  );
  // #endregion form

  return form;
}

/// Standalone visibility toggle button.
Widget standaloneToggle(bool obscured, VoidCallback toggle) {
  // #region toggle
  final button = MREPasswordVisibilityButton(
    obscured: obscured,
    onPressed: toggle,
  );
  // #endregion toggle

  return button;
}
