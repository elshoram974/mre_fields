import 'package:flutter/services.dart';

import 'mre_country.dart';
import 'mre_phone_digits.dart';
import 'mre_phone_type_bridge.dart';

/// Formats national phone digits with the country's spacing and punctuation as
/// the user types, while keeping the cursor anchored to the same digit.
///
/// Pass either a fixed [country] or a [countryResolver] when the user can
/// switch countries:
///
/// {@example /doc/snippets/phone.dart#as_you_type}
///
/// International prefixes (`+` or `00`) stay ungrouped while typed so dial-code
/// detection can read them cleanly. Deleting a separator removes the digit
/// immediately before it so Backspace never gets stuck.
///
/// See also:
///
///  * [MREPhoneInputFormatter], the plain digit-only formatter.
///  * `MREPhoneField.formatAsYouType`, which wires this formatter automatically.
///
/// {@category Phone}
class MREPhoneAsYouTypeFormatter extends TextInputFormatter {
  /// Creates an as-you-type phone formatter for [country] or [countryResolver].
  const MREPhoneAsYouTypeFormatter({this.country, this.countryResolver});

  /// Fixed country used when [countryResolver] is null.
  final MRECountry? country;

  /// Returns the currently selected country at format time.
  final MRECountry? Function()? countryResolver;

  MRECountry? get _activeCountry =>
      countryResolver != null ? countryResolver!() : country;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final chosen = _activeCountry;
    var raw = mreNormalizePhoneInput(newValue.text);
    final oldRaw = mreNormalizePhoneInput(oldValue.text);

    final clampedCursor = newValue.selection.extentOffset.clamp(
      0,
      newValue.text.length,
    );
    var digitsBeforeCursor = mreNormalizePhoneInput(
      newValue.text.substring(0, clampedCursor),
    ).length;

    // If the user backspaced over a formatting separator, remove the preceding
    // digit so the cursor never gets trapped behind a re-inserted space/dash.
    final deletedSeparator =
        raw == oldRaw &&
        raw.isNotEmpty &&
        !raw.startsWith('+') &&
        newValue.text.length == oldValue.text.length - 1 &&
        oldValue.selection.isCollapsed &&
        newValue.selection.isCollapsed &&
        newValue.selection.extentOffset < oldValue.selection.extentOffset &&
        digitsBeforeCursor > 0;

    if (deletedSeparator) {
      raw =
          raw.substring(0, digitsBeforeCursor - 1) +
          raw.substring(digitsBeforeCursor);
      digitsBeforeCursor--;
    }

    final formatted = mreFormatNationalDigits(chosen, raw);
    final offset = _offsetAfterNormalizedChars(formatted, digitsBeforeCursor);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  static int _offsetAfterNormalizedChars(String formatted, int targetCount) {
    if (targetCount <= 0 || formatted.isEmpty) {
      return 0;
    }
    var seen = 0;
    for (var i = 0; i < formatted.length; i++) {
      final ch = formatted[i];
      if (mreNormalizePhoneInput(ch).isNotEmpty) {
        seen++;
        if (seen == targetCount) {
          return i + 1;
        }
      }
    }
    return formatted.length;
  }
}
