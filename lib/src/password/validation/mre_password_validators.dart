import 'package:flutter/widgets.dart';

import '../../theme/mre_fields_strings.dart';
import '../model/mre_password_rules.dart';
import 'mre_password_evaluation.dart';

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
      MREPasswordError.empty => validation.requiredField,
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

/// Validators and headless evaluators for passwords, usable inside or outside
/// form fields.
///
/// {@category Password}
abstract final class MREPasswordValidators {
  /// Evaluates [password] against [rules], [identity], and optional
  /// [confirmWith], returning structured rule statuses and strength progress
  /// without needing any widget.
  static MREPasswordEvaluation evaluate(
    String password, {
    MREPasswordRules rules = MREPasswordRules.strong,
    Iterable<String> identity = const [],
    String? confirmWith,
    MREFieldsStrings strings = const MREFieldsStrings(),
    String Function(MREPasswordError rule)? labelBuilder,
  }) {
    final errors = rules.check(password, identity: identity);
    final broken = password.isEmpty
        ? {
            ...rules.activeRules,
            if (identity.isNotEmpty) MREPasswordError.containsIdentity,
          }
        : errors.toSet();
    final checklistRules = [
      ...rules.activeRules,
      if (identity.isNotEmpty) MREPasswordError.containsIdentity,
    ];
    final items = [
      for (final rule in checklistRules)
        MREPasswordRuleStatus(
          rule: rule,
          isSatisfied: password.isNotEmpty && !broken.contains(rule),
          label:
              labelBuilder?.call(rule) ??
              (rule == MREPasswordError.tooShort
                  ? strings.validation.tooShortFor(rules.minLength)
                  : strings.passwordError(rule, rules: rules)),
        ),
    ];
    final matchesConfirm = confirmWith == null || confirmWith == password;
    final String? firstMessage;
    if (errors.isNotEmpty) {
      firstMessage = strings.passwordError(errors.first, rules: rules);
    } else if (!matchesConfirm) {
      firstMessage = strings.validation.passwordMismatch;
    } else {
      firstMessage = null;
    }
    return MREPasswordEvaluation(
      password: password,
      errors: List.unmodifiable(errors),
      items: List.unmodifiable(items),
      isConfirmationMatch: matchesConfirm,
      firstErrorMessage: firstMessage,
    );
  }

  /// Validates [password] directly and returns the localized error message, or
  /// `null` when valid — convenient in BLoCs, Cubits, or custom controllers.
  static String? check(
    String password, {
    MREPasswordRules rules = const MREPasswordRules(),
    Iterable<String> identity = const [],
    String? confirmWith,
    bool required = false,
    MREFieldsStrings strings = const MREFieldsStrings(),
    String Function(MREPasswordError error)? errorText,
  }) {
    return valid(
      rules: rules,
      identity: identity,
      confirmOf: confirmWith == null ? null : () => confirmWith,
      required: required,
      strings: strings,
      errorText: errorText,
    )(password);
  }

  /// A validator that applies [rules] and reports the first broken one.
  ///
  /// [identity] lists what the password must not contain, such as the name and
  /// email. [confirmOf] returns the password this one must equal, for a
  /// "confirm password" field. With [required] false an empty value passes.
  static FormFieldValidator<String> valid({
    MREPasswordRules rules = const MREPasswordRules(),
    Iterable<String> identity = const [],
    ValueGetter<String>? confirmOf,
    bool required = false,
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
