import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

import '../../theme/mre_validation_strings.dart';

/// The "required" check of [MRETextFormField].
///
/// A form validator only receives the value, so it cannot read the locale. The
/// field state calls [bind] with the texts of the current locale, and the
/// check reads them when it runs.
@internal
final class MRERequiredText {
  MRERequiredText._(this._message, this._user);

  final String? _message;
  final FormFieldValidator<String>? _user;
  MREValidationStrings _strings = const MREValidationStrings();

  static final _holders = Expando<MRERequiredText>('MRERequiredText');

  /// Returns a validator that refuses empty text, then runs [validator].
  /// Without [required] it returns [validator] unchanged.
  static FormFieldValidator<String>? wrap({
    required bool required,
    String? message,
    FormFieldValidator<String>? validator,
  }) {
    if (!required) return validator;
    final holder = MRERequiredText._(message, validator);
    final check = holder._check;
    _holders[check] = holder;
    return check;
  }

  /// Gives the validator made by [wrap] the texts to use.
  static void bind(
    FormFieldValidator<String>? validator,
    MREValidationStrings strings,
  ) {
    if (validator != null) _holders[validator]?._strings = strings;
  }

  String? _check(String? value) {
    if ((value ?? '').trim().isEmpty) return _message ?? _strings.requiredField;
    return _user?.call(value);
  }
}
