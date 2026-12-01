import 'package:flutter/foundation.dart';

import 'mre_common_passwords.dart';

/// Why a password breaks a rule of `MREPasswordRules`.
///
/// {@category Password}
enum MREPasswordError {
  /// Nothing was entered.
  empty,

  /// Fewer characters than `MREPasswordRules.minLength`.
  tooShort,

  /// More characters than `MREPasswordRules.maxLength`.
  tooLong,

  /// No uppercase letter.
  missingUppercase,

  /// No lowercase letter.
  missingLowercase,

  /// No digit.
  missingDigit,

  /// No symbol (a character that is not a letter, digit or whitespace).
  missingSymbol,

  /// Contains whitespace while `MREPasswordRules.allowSpaces` is false.
  containsSpaces,

  /// On the list of common passwords.
  tooCommon,

  /// Contains the user's name or email.
  containsIdentity,
}

final _uppercase = RegExp(r'\p{Lu}', unicode: true);
final _lowercase = RegExp(r'\p{Ll}', unicode: true);
final _digit = RegExp(r'\p{Nd}', unicode: true);
final _symbol = RegExp(r'[^\p{L}\p{N}\p{M}\s]', unicode: true);
final _space = RegExp(r'\s');
final _wordSplit = RegExp(r'[\s.\-_+]+');

/// The rules a new password must follow.
///
/// Pass it to `MREPasswordFormField.rules` or `MREPasswordValidators.valid`:
///
/// {@example /doc/snippets/password.dart#rules}
///
/// [check] returns every broken rule, so a screen can list what is still
/// missing; `MREPasswordChecklist` does that. A script without letter case
/// (Arabic, Hebrew, Chinese) cannot satisfy [requireUppercase] or
/// [requireLowercase] with its own letters: leave them off for such
/// passwords, or require a [requireSymbol] and a [requireDigit] instead.
///
/// {@category Password}
@immutable
class MREPasswordRules {
  /// Creates a set of rules. The default only asks for 8 characters.
  const MREPasswordRules({
    this.minLength = 8,
    this.maxLength,
    this.requireUppercase = false,
    this.requireLowercase = false,
    this.requireDigit = false,
    this.requireSymbol = false,
    this.allowSpaces = true,
    this.rejectCommon = false,
  }) : assert(minLength >= 0, 'minLength cannot be negative.'),
       assert(
         maxLength == null || maxLength >= minLength,
         'maxLength cannot be smaller than minLength.',
       );

  /// Letters, digits and a symbol, 8 to 64 characters, no spaces, not common.
  static const MREPasswordRules strong = MREPasswordRules(
    maxLength: 64,
    requireUppercase: true,
    requireLowercase: true,
    requireDigit: true,
    requireSymbol: true,
    allowSpaces: false,
    rejectCommon: true,
  );

  /// Fewest characters. `0` accepts any non-empty password.
  final int minLength;

  /// Most characters, or null for no limit.
  final int? maxLength;

  /// Whether at least one uppercase letter is needed.
  final bool requireUppercase;

  /// Whether at least one lowercase letter is needed.
  final bool requireLowercase;

  /// Whether at least one digit is needed. Any script's digits count.
  final bool requireDigit;

  /// Whether at least one symbol is needed.
  final bool requireSymbol;

  /// Whether whitespace is accepted.
  final bool allowSpaces;

  /// Whether passwords from `mreCommonPasswords` are rejected.
  final bool rejectCommon;

  /// The rules this set enforces, in the order a checklist shows them.
  List<MREPasswordError> get activeRules => [
    if (minLength > 0) MREPasswordError.tooShort,
    if (requireUppercase) MREPasswordError.missingUppercase,
    if (requireLowercase) MREPasswordError.missingLowercase,
    if (requireDigit) MREPasswordError.missingDigit,
    if (requireSymbol) MREPasswordError.missingSymbol,
    if (!allowSpaces) MREPasswordError.containsSpaces,
    if (rejectCommon) MREPasswordError.tooCommon,
    if (maxLength != null) MREPasswordError.tooLong,
  ];

  /// Every rule [password] breaks, empty when it is acceptable.
  ///
  /// [identity] lists what the password must not contain, such as the user's
  /// name and email. An email contributes its part before the `@`; a name
  /// contributes each word of three or more letters.
  List<MREPasswordError> check(
    String password, {
    Iterable<String> identity = const [],
  }) {
    if (password.isEmpty) {
      return const [MREPasswordError.empty];
    }
    final length = password.runes.length;
    final max = maxLength;
    return [
      if (length < minLength) MREPasswordError.tooShort,
      if (max != null && length > max) MREPasswordError.tooLong,
      if (requireUppercase && !_uppercase.hasMatch(password))
        MREPasswordError.missingUppercase,
      if (requireLowercase && !_lowercase.hasMatch(password))
        MREPasswordError.missingLowercase,
      if (requireDigit && !_digit.hasMatch(password))
        MREPasswordError.missingDigit,
      if (requireSymbol && !_symbol.hasMatch(password))
        MREPasswordError.missingSymbol,
      if (!allowSpaces && _space.hasMatch(password))
        MREPasswordError.containsSpaces,
      if (rejectCommon && mreCommonPasswords.contains(password.toLowerCase()))
        MREPasswordError.tooCommon,
      if (_containsIdentity(password, identity))
        MREPasswordError.containsIdentity,
    ];
  }

  static bool _containsIdentity(String password, Iterable<String> identity) {
    final lower = password.toLowerCase();
    for (final value in identity) {
      final text = value.trim().toLowerCase();
      if (text.isEmpty) {
        continue;
      }
      final at = text.indexOf('@');
      final tokens = at > 0 ? [text.substring(0, at)] : text.split(_wordSplit);
      for (final token in tokens) {
        if (token.runes.length >= 3 && lower.contains(token)) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  bool operator ==(Object other) {
    return other is MREPasswordRules &&
        other.minLength == minLength &&
        other.maxLength == maxLength &&
        other.requireUppercase == requireUppercase &&
        other.requireLowercase == requireLowercase &&
        other.requireDigit == requireDigit &&
        other.requireSymbol == requireSymbol &&
        other.allowSpaces == allowSpaces &&
        other.rejectCommon == rejectCommon;
  }

  @override
  int get hashCode => Object.hash(
    minLength,
    maxLength,
    requireUppercase,
    requireLowercase,
    requireDigit,
    requireSymbol,
    allowSpaces,
    rejectCommon,
  );
}
