import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import '../../text/field/mre_text_field.dart';
import '../../theme/mre_fields_strings.dart';
import '../model/mre_phone_as_you_type_formatter.dart';
import '../model/mre_phone_digits.dart';
import '../model/mre_phone_number.dart';
import 'mre_dial_button.dart';
import 'mre_phone_controller.dart';
import 'mre_phone_field.dart';

/// Builds the phone editor without changing the surrounding text direction.
@internal
Widget mreBuildPhoneSurface({
  required MREPhoneField field,
  required MREPhoneController phone,
  required MREFieldsStrings strings,
  required bool rtl,
  required String? resolvedHint,
  required VoidCallback onPick,
  required MREPhoneNumber Function() readNumber,
}) {
  final dialButton = ListenableBuilder(
    listenable: phone,
    builder: (context, _) {
      final country = phone.country;
      return MREDialButton(
        country: country,
        name: country == null
            ? strings.countryPickerTitle
            : field.countryNameBuilder?.call(country) ?? country.name,
        showFlag: field.showFlags,
        onPressed: field.enabled && !field.readOnly ? onPick : null,
      );
    },
  );
  return MRETextField(
    controller: phone.text,
    focusNode: field.focusNode,
    labelText: field.labelText,
    hintText: resolvedHint,
    helperText: field.helperText,
    errorText: field.errorText,
    errorBuilder: field.errorBuilder,
    showErrorText: field.showErrorText,
    showErrorBorder: field.showErrorBorder,
    decoration: (field.decoration ?? const InputDecoration()).copyWith(
      hintTextDirection:
          field.decoration?.hintTextDirection ?? TextDirection.ltr,
    ),
    prefixIcon: rtl ? field.decoration?.suffixIcon : dialButton,
    suffixIcon: rtl ? dialButton : null,
    keyboardType: TextInputType.phone,
    inputFormatters: field.formatAsYouType
        ? [MREPhoneAsYouTypeFormatter(countryResolver: () => phone.country)]
        : const [MREPhoneInputFormatter()],
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.left,
    autofillHints: field.autofillHints,
    textInputAction: field.textInputAction,
    onFieldSubmitted: (_) => field.onFieldSubmitted?.call(readNumber()),
    enabled: field.enabled,
    readOnly: field.readOnly,
    autofocus: field.autofocus,
    style: field.style,
    borderRadius: field.borderRadius,
    contentPadding: field.contentPadding,
    showClearButton: field.showClearButton,
  );
}
