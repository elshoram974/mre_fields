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
