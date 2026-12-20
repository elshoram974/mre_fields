/// Flutter ordinary and form fields with Unicode-wide direction, checking phone
/// numbers for every country, and accept pasted images.
///
/// Fields use the colors and fonts of your `ThemeData`. Add the field-only
/// values with [MREFieldsTheme]:
///
/// {@example /doc/snippets/theme.dart#global}
///
/// Every rule is also a plain function or class, so you can use it without any
/// widget on screen: see the functions guide in the repository (`doc/functions.md`).
///
/// ## Guides
///
/// Each guide has runnable examples:
///
///  * [Theme](https://github.com/elshoram974/mre_fields/blob/main/doc/theme.md):
///    one place to set radius, padding and texts, dark mode, translation.
///  * [Text direction](https://github.com/elshoram974/mre_fields/blob/main/doc/text.md):
///    how the direction is chosen, `MREAutoText`, extensions.
///  * [Text field](https://github.com/elshoram974/mre_fields/blob/main/doc/text_field.md):
///    `MRETextField`, validation, suggestions, controllers.
///  * [Validation & autofill](https://github.com/elshoram974/mre_fields/blob/main/doc/validation.md):
///    `MREValidators`, `MREValidationStrings`, `MREAutofillKind`, `MREAutofillScope`.
///  * [Image paste](https://github.com/elshoram974/mre_fields/blob/main/doc/attachments.md):
///    behaviours, limits, where images come from.
///  * [Phone](https://github.com/elshoram974/mre_fields/blob/main/doc/phone.md):
///    `MREPhoneField`, country selection, validation for every country.
///  * [Amount](https://github.com/elshoram974/mre_fields/blob/main/doc/amount.md):
///    `MREAmountField`, live thousands grouping, exact minor units.
///  * [OTP](https://github.com/elshoram974/mre_fields/blob/main/doc/otp.md):
///    `MREOtpField`, always-LTR verification cells, paste and SMS autofill.
///  * [Password](https://github.com/elshoram974/mre_fields/blob/main/doc/password.md):
///    `MREPasswordField`, strength rules, live checklist, LTR lock and Caps Lock warning.
///  * [Functions](https://github.com/elshoram974/mre_fields/blob/main/doc/functions.md):
///    every rule without a widget.
///
/// ## Topics
///
///  * **Theme**: [MREFieldsTheme], [MREFieldsStrings], [MREValidationStrings],
///    [MREFieldErrorBuilder], [MREWindowSize].
///  * **Text**: [detectTextDirection], [detectStrongTextDirection],
///    [MREAutoText], [MREAutoDirectionText], [MRETextDirection],
///    [MREDirectionalWidget], [safeDisplayText].
///  * **Fields**: [MRETextField], [MRETextFormField], [MREAutofillKind],
///    [MREAutofillScope], [mreFinishAutofill], [MRESuggestionBar],
///    [MREFieldClearButton], [MRESafeTextEditingController], [MREDebouncer],
///    [mreFilterSuggestions].
///  * **Validation**: [MREValidators], [MREValidationStrings],
///    [MREFieldErrorBuilder].
///  * **Phone**: [MREPhoneField], [MREPhoneFormField], [MREPhoneController], [MREPhoneNumber],
///    [MREPhoneError], [MREPhoneType], [MREPhoneValidators], [MRECountrySelection],
///    [MRECountry], [MRECountries], [showMRECountryPicker],
///    [MRECountryPickerBody], [MREPhoneInputFormatter],
///    [MREPhoneAsYouTypeFormatter], [mreFoldSearchText].
///  * **Amount**: [MREAmountField], [MREAmountFormField], [MREAmountController],
///    [MREAmountValue], [MREAmountError], [MREAmountInputFormatter],
///    [MREAmountValidators], [MREAmountErrorText], [mreNormalizeAmountInput].
///  * **OTP**: [MREOtpField], [MREOtpFormField], [MREOtpMode], [MREOtpError],
///    [MREOtpValidators], [MREOtpErrorText], [MRESmsOtpReader],
///    [MREPlatformSmsOtpReader], [MREOtpInputFormatter], [mreNormalizeOtpInput],
///    [mreExtractOtpFromSms].
///  * **Password**: [MREPasswordField], [MREPasswordFormField],
///    [MREPasswordRules], [MREPasswordError], [MREPasswordEvaluation],
///    [MREPasswordRuleStatus], [MREPasswordChecklistBuilder],
///    [MREPasswordValidators], [MREPasswordErrorText], [MREPasswordChecklist],
///    [MREPasswordVisibilityButton], [mreCommonPasswords].
///  * **Attachments**: [MREImagePasteBehavior] with [MRENoImagePaste],
///    [MREImageCallbackPaste] and [MREImageAttachmentPaste]; [MREPastedImage],
///    [MREAttachmentsController], [MREAttachmentStrip], [MREImageViewer],
///    [MREImagePasteScope], [MREClipboardImageReader].
library;

export 'src/amount/field/mre_amount_controller.dart';
export 'src/amount/field/mre_amount_field.dart';
export 'src/amount/field/mre_amount_form_field.dart';
export 'src/amount/model/mre_amount_formatter.dart';
export 'src/amount/model/mre_amount_value.dart';
export 'src/amount/validation/mre_amount_validators.dart';
export 'src/attachments/model/mre_attachments_controller.dart';
export 'src/attachments/model/mre_pasted_image.dart';
export 'src/attachments/paste/mre_clipboard_image_reader.dart';
export 'src/attachments/paste/mre_image_paste_behavior.dart';
export 'src/attachments/paste/mre_image_paste_scope.dart';
export 'src/attachments/ui/mre_attachment_strip.dart';
export 'src/attachments/ui/mre_image_viewer.dart';
export 'src/otp/field/mre_otp_field.dart';
export 'src/otp/field/mre_otp_form_field.dart';
export 'src/otp/model/mre_otp_digits.dart';
export 'src/otp/model/mre_sms_otp_reader.dart';
export 'src/otp/validation/mre_otp_validators.dart';
export 'src/password/field/mre_password_checklist.dart';
export 'src/password/field/mre_password_field.dart';
export 'src/password/field/mre_password_form_field.dart';
export 'src/password/field/mre_password_visibility_button.dart';
export 'src/password/model/mre_common_passwords.dart';
export 'src/password/model/mre_password_rules.dart';
export 'src/password/validation/mre_password_evaluation.dart';
export 'src/password/validation/mre_password_validators.dart';
export 'src/phone/field/mre_phone_controller.dart';
export 'src/phone/field/mre_phone_field.dart';
export 'src/phone/field/mre_phone_form_field.dart';
export 'src/phone/model/mre_country.dart';
export 'src/phone/model/mre_country_search.dart';
export 'src/phone/model/mre_country_selection.dart';
export 'src/phone/model/mre_phone_as_you_type_formatter.dart';
export 'src/phone/model/mre_phone_digits.dart';
export 'src/phone/model/mre_phone_number.dart';
export 'src/phone/model/mre_phone_type.dart';
export 'src/phone/picker/mre_country_picker.dart';
export 'src/phone/picker/mre_country_picker_body.dart';
export 'src/phone/validation/mre_phone_validators.dart';
export 'src/text/direction/mre_auto_text.dart';
export 'src/text/direction/mre_directional_widget.dart';
export 'src/text/direction/mre_text_extensions.dart';
export 'src/text/direction/safe_display_text.dart';
export 'src/text/direction/text_direction.dart';
export 'src/text/field/mre_autofill.dart';
export 'src/text/field/mre_debouncer.dart';
export 'src/text/field/mre_field_clear_button.dart';
export 'src/text/field/mre_safe_text_editing_controller.dart';
export 'src/text/field/mre_suggestion_bar.dart';
export 'src/text/field/mre_text_field.dart';
export 'src/text/field/mre_text_form_field.dart';
export 'src/theme/mre_field_error_builder.dart';
export 'src/theme/mre_fields_strings.dart';
export 'src/theme/mre_fields_theme.dart';
export 'src/theme/mre_fields_translations.dart';
export 'src/theme/mre_validation_strings.dart';
export 'src/theme/mre_window_size.dart';
export 'src/validation/mre_validators.dart';
