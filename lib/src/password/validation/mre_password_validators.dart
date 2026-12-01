import 'package:flutter/widgets.dart';

import '../../theme/mre_fields_strings.dart';
import '../model/mre_password_rules.dart';

/// The text of a password error, taken from [MREFieldsStrings].
///
/// {@category Password}
extension MREPasswordErrorText on MREFieldsStrings {
  /// The message for [error]. [rules] supplies the limit that
  /// [MREPasswordError.tooLong] mentions.
  String passwordError(
    MREPasswordError error, {
    MREPasswordRules rules = const MREPasswordRules(),
  }) {
    return switch (error) {
      MREPasswordError.empty => passwordEmpty,
      MREPasswordError.tooShort => passwordTooShort,
      MREPasswordError.tooLong => validation.passwordTooLongFor(
        rules.maxLength ?? 0,
      ),
      MREPasswordError.missingUppercase => validation.passwordNeedsUppercase,
      MREPasswordError.missingLowercase => validation.passwordNeedsLowercase,
      MREPasswordError.missingDigit => validation.passwordNeedsDigit,
      MREPasswordError.missingSymbol => validation.passwordNeedsSymbol,
      MREPasswordError.containsSpaces => validation.passwordNoSpaces,
      MREPasswordError.tooCommon => validation.passwordTooCommon,
      MREPasswordError.containsIdentity => validation.passwordContainsIdentity,
    };
  }
}

/// Validators for passwords, for any form field.
///
/// {@category Password}
abstract final class MREPasswordValidators {
  /// A validator that applies [rules] and reports the first broken one.
  ///
  /// [identity] lists what the password must not contain, such as the name and
  /// email. [confirmOf] returns the password this one must equal, for a
  /// "confirm password" field. With [required] false an empty value passes.
  static FormFieldValidator<String> valid({
    MREPasswordRules rules = const MREPasswordRules(),
    Iterable<String> identity = const [],
    ValueGetter<String>? confirmOf,
    bool required = true,
    MREFieldsStrings strings = const MREFieldsStrings(),
    String Function(MREPasswordError error)? errorText,
  }) {
    return (value) {
      final password = value ?? '';
      if (password.isEmpty && !required) {
        return null;
      }
      final errors = rules.check(password, identity: identity);
      if (errors.isNotEmpty) {
        final error = errors.first;
        return errorText?.call(error) ??
            strings.passwordError(error, rules: rules);
      }
      if (confirmOf != null && confirmOf() != password) {
        return strings.validation.passwordMismatch;
      }
      return null;
    };
  }
}
