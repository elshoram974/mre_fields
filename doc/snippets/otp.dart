// Compiled snippets embedded in the OTP API docs and guide.
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

/// Stand-in for verifying a submitted code.
void verifyCode(String code) {}

/// Basic 6-digit verification code input with SMS autofill enabled.
Widget basicOtp() {
  // #region basic
  final field = MREOtpField(
    labelText: 'Verification code',
    length: 6,
    onCompleted: (code) => verifyCode(code),
  );
  // #endregion basic

  return field;
}

/// Filtering Android SMS User Consent to a specific sender number.
Widget smsConsentOtp() {
  // #region sms
  final field = MREOtpField(
    labelText: 'SMS code',
    length: 6,
    enableSmsAutofill: true,
    smsSenderPhoneNumber: '+15550199',
    onCompleted: verifyCode,
  );
  // #endregion sms

  return field;
}

/// Validated OTP form field.
Widget otpForm(GlobalKey<FormState> formKey) {
  // #region form
  final form = Form(
    key: formKey,
    child: MREOtpFormField(
      labelText: 'Enter 6-digit code',
      length: 6,
      onCompleted: verifyCode,
    ),
  );
  // #endregion form

  return form;
}
