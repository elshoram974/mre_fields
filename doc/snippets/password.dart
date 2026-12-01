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
    child: MREPasswordFormField(labelText: 'Sign-in password', minLength: 8),
  );
  // #endregion form

  return form;
}

/// Account-creation password + confirmation with live rule checklist.
Widget passwordRulesForm(
  GlobalKey<FormState> formKey,
  TextEditingController passwordController,
  String email,
) {
  // #region rules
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
  // #endregion rules

  return form;
}

/// Custom strength meter UI and live evaluation callback.
Widget customPasswordChecklist(
  ValueChanged<MREPasswordEvaluation> onEvaluation,
) {
  // #region custom_checklist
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
  // #endregion custom_checklist

  return field;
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
