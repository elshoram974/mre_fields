import 'package:flutter/widgets.dart';

import '../theme/mre_validation_strings.dart';

final RegExp _emailPattern = RegExp(
  r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$",
);

/// General-purpose, localizable form validators for text inputs.
///
/// Combine several checks in order with [MREValidators.all]:
///
/// {@example /doc/snippets/validation.dart#compose}
///
/// Messages default to [MREValidationStrings] and can be overridden per call or
/// globally through `MREFieldsStrings.validation`.
///
/// {@category Validation}
abstract final class MREValidators {
  /// Rejects empty or whitespace-only text.
  static FormFieldValidator<String> required({
    MREValidationStrings strings = const MREValidationStrings(),
    String? message,
    bool trim = true,
  }) {
    return (value) {
      final current = trim ? (value ?? '').trim() : (value ?? '');
      if (current.isEmpty) {
        return message ?? strings.requiredField;
      }
      return null;
    };
  }

  /// Validates an email address (`user@domain.tld`).
  ///
  /// With [required] false an empty string passes.
  static FormFieldValidator<String> email({
    bool required = false,
    MREValidationStrings strings = const MREValidationStrings(),
    String? requiredMessage,
    String? invalidMessage,
  }) {
    return (value) {
      final trimmed = (value ?? '').trim();
      if (trimmed.isEmpty) {
        return required ? (requiredMessage ?? strings.requiredField) : null;
      }
      if (!_emailPattern.hasMatch(trimmed)) {
        return invalidMessage ?? strings.emailInvalid;
      }
      return null;
    };
  }

  /// Validates an `http` or `https` URL with a non-empty host.
  ///
  /// Set [requireHttps] true to reject plain `http://` links.
  static FormFieldValidator<String> url({
    bool required = false,
    bool requireHttps = false,
    MREValidationStrings strings = const MREValidationStrings(),
    String? requiredMessage,
    String? invalidMessage,
  }) {
    return (value) {
      final trimmed = (value ?? '').trim();
      if (trimmed.isEmpty) {
        return required ? (requiredMessage ?? strings.requiredField) : null;
      }
      final uri = Uri.tryParse(trimmed);
      final validScheme =
          uri != null &&
          (uri.scheme == 'https' || (!requireHttps && uri.scheme == 'http'));
      final validHost =
          uri != null && uri.host.isNotEmpty && uri.host.contains('.');
      if (!validScheme || !validHost) {
        return invalidMessage ?? strings.urlInvalid;
      }
      return null;
    };
  }

  /// Requires at least [min] Unicode scalar values (runes).
  static FormFieldValidator<String> minLength(
    int min, {
    bool required = false,
    MREValidationStrings strings = const MREValidationStrings(),
    String? requiredMessage,
    String? tooShortMessage,
  }) {
    return length(
      min: min,
      required: required,
      strings: strings,
      requiredMessage: requiredMessage,
      tooShortMessage: tooShortMessage,
    );
  }

  /// Allows at most [max] Unicode scalar values (runes).
  static FormFieldValidator<String> maxLength(
    int max, {
    bool required = false,
    MREValidationStrings strings = const MREValidationStrings(),
    String? requiredMessage,
    String? tooLongMessage,
  }) {
    return length(
      max: max,
      required: required,
      strings: strings,
      requiredMessage: requiredMessage,
      tooLongMessage: tooLongMessage,
    );
  }

  /// Enforces optional [min] and [max] character bounds.
  static FormFieldValidator<String> length({
    int? min,
    int? max,
    bool required = false,
    MREValidationStrings strings = const MREValidationStrings(),
    String? requiredMessage,
    String? tooShortMessage,
    String? tooLongMessage,
  }) {
    assert(min == null || min >= 0, 'min cannot be negative.');
    assert(
      min == null || max == null || max >= min,
      'max cannot be smaller than min.',
    );
    return (value) {
      final current = value ?? '';
      if (current.isEmpty) {
        return required ? (requiredMessage ?? strings.requiredField) : null;
      }
      final count = current.runes.length;
      if (min != null && count < min) {
        return tooShortMessage ?? strings.tooShortFor(min);
      }
      if (max != null && count > max) {
        return tooLongMessage ?? strings.tooLongFor(max);
      }
      return null;
    };
  }

  /// Requires the value to match [pattern].
  static FormFieldValidator<String> pattern(
    Pattern pattern, {
    required String message,
    bool required = false,
    MREValidationStrings strings = const MREValidationStrings(),
    String? requiredMessage,
  }) {
    final regex = pattern is RegExp ? pattern : RegExp('$pattern');
    return (value) {
      final current = value ?? '';
      if (current.isEmpty) {
        return required ? (requiredMessage ?? strings.requiredField) : null;
      }
      if (!regex.hasMatch(current)) {
        return message;
      }
      return null;
    };
  }

  /// Requires the value to equal the string returned by [other] (for example,
  /// confirming an email or password).
  static FormFieldValidator<String> match(
    ValueGetter<String> other, {
    bool required = false,
    MREValidationStrings strings = const MREValidationStrings(),
    String? requiredMessage,
    String? mismatchMessage,
  }) {
    return (value) {
      final current = value ?? '';
      if (current.isEmpty) {
        return required ? (requiredMessage ?? strings.requiredField) : null;
      }
      if (current != other()) {
        return mismatchMessage ?? strings.mismatch;
      }
      return null;
    };
  }

  /// Runs [validators] in order and returns the first non-null error message.
  static FormFieldValidator<T> all<T>(List<FormFieldValidator<T>> validators) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) {
          return error;
        }
      }
      return null;
    };
  }

  /// Whether [value] is a syntactically valid email address, with no widget.
  static bool isEmail(String value) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty && _emailPattern.hasMatch(trimmed);
  }

  /// Whether [value] is a valid `http`/`https` URL with a domain host.
  static bool isUrl(String value, {bool requireHttps = false}) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    final validScheme =
        uri != null &&
        (uri.scheme == 'https' || (!requireHttps && uri.scheme == 'http'));
    return validScheme && uri.host.isNotEmpty && uri.host.contains('.');
  }

  /// Evaluates [validators] directly on [value] (for example inside a BLoC,
  /// Cubit, or controller) and returns the first error message, or `null`.
  static String? check<T>(T? value, List<FormFieldValidator<T>> validators) {
    return all<T>(validators)(value);
  }

  /// Evaluates every rule in [validators] on [value] and returns all failing
  /// error messages in order (empty when [value] passes every rule).
  static List<String> checkAll<T>(
    T? value,
    List<FormFieldValidator<T>> validators,
  ) {
    return [
      for (final validator in validators)
        if (validator(value) case final String error) error,
    ];
  }
}
