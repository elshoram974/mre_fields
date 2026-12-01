// Compiled snippets embedded in the Validation & Autofill API docs and guide.
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

/// Composing general-purpose validators on a form field.
Widget composeValidators() {
  // #region compose
  final emailField = MRETextFormField(
    labelText: 'Work email',
    autofillKind: MREAutofillKind.email,
    validator: MREValidators.all([
      MREValidators.required(),
      MREValidators.email(),
    ]),
  );
  // #endregion compose

  return emailField;
}

/// Customizing how validation errors look, or handling them via a callback.
Widget customValidationUi(ValueChanged<String?> onEmailError) {
  // #region custom_error
  // 1. Custom error widget (per field, or globally on MREFieldsTheme.errorBuilder):
  final styledField = MRETextFormField(
    labelText: 'Email',
    autofillKind: MREAutofillKind.email,
    validator: MREValidators.email(),
    errorBuilder: (context, message) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 16,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(message)),
        ],
      ),
    ),
  );

  // 2. Callback-only mode (hide built-in text and send errors to BLoC / Cubit / banner):
  final callbackField = MREPhoneFormField(
    labelText: 'Phone',
    showErrorText: false,
    onValidationChanged: onEmailError,
  );
  // #endregion custom_error

  return Column(children: [styledField, callbackField]);
}

/// Calling validation rules directly in a BLoC, Cubit, or service with no widget.
List<String> headlessChecks(String email, String phone, String amount) {
  // #region headless
  final emailOk = MREValidators.isEmail(email);
  final allEmailErrors = MREValidators.checkAll(email, [
    MREValidators.required(),
    MREValidators.email(),
  ]);
  final phoneError = MREPhoneValidators.check(phone);
  final amountError = MREAmountValidators.check(amount, min: 10, max: 5000);
  // #endregion headless

  return [if (!emailOk) ...allEmailErrors, ?phoneError, ?amountError];
}

/// Grouping autofillable fields and committing credentials on submit.
Widget autofillForm(GlobalKey<FormState> formKey) {
  // #region autofill
  final form = MREAutofillScope(
    child: Form(
      key: formKey,
      child: Column(
        children: [
          MRETextFormField(
            labelText: 'Full name',
            autofillKind: MREAutofillKind.name,
            validator: MREValidators.required(),
          ),
          MRETextFormField(
            labelText: 'Email',
            autofillKind: MREAutofillKind.email,
            validator: MREValidators.email(),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                mreFinishAutofill();
              }
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    ),
  );
  // #endregion autofill

  return form;
}

/// Translating validation messages through MREFieldsStrings.
MREFieldsTheme translateValidation() {
  // #region translate
  const theme = MREFieldsTheme(
    strings: MREFieldsStrings(
      validation: MREValidationStrings(
        requiredField: 'هذا الحقل مطلوب',
        emailInvalid: 'أدخل بريداً إلكترونياً صحيحاً',
        passwordMismatch: 'كلمتا المرور غير متطابقتين',
      ),
    ),
  );
  // #endregion translate

  return theme;
}
