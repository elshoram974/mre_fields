import 'package:meta/meta.dart';
import 'package:phone_numbers_parser/metadata.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import 'mre_country.dart';
import 'mre_country_parser_code.dart';
import 'mre_phone_digits.dart';
import 'mre_phone_type.dart';

/// Maps a public [MREPhoneType] to the parser's [PhoneNumberType].
@internal
PhoneNumberType mreParserPhoneType(MREPhoneType type) {
  return switch (type) {
    MREPhoneType.mobile => PhoneNumberType.mobile,
    MREPhoneType.fixedLine => PhoneNumberType.fixedLine,
    MREPhoneType.voip => PhoneNumberType.voip,
    MREPhoneType.tollFree => PhoneNumberType.tollFree,
    MREPhoneType.premiumRate => PhoneNumberType.premiumRate,
    MREPhoneType.sharedCost => PhoneNumberType.sharedCost,
    MREPhoneType.personalNumber => PhoneNumberType.personalNumber,
    MREPhoneType.uan => PhoneNumberType.uan,
    MREPhoneType.pager => PhoneNumberType.pager,
    MREPhoneType.voiceMail => PhoneNumberType.voiceMail,
  };
}

/// Returns all [MREPhoneType]s matched by [parsed].
@internal
Set<MREPhoneType> mreMatchedPhoneTypes(PhoneNumber parsed) {
  return {
    for (final type in MREPhoneType.values)
      if (parsed.isValid(type: mreParserPhoneType(type))) type,
  };
}

/// Returns an example number for [country] and [type], or null when the
/// region's metadata carries none for that type.
@internal
String? mreCountryExampleForType(
  MRECountry country, {
  MREPhoneType type = MREPhoneType.mobile,
  bool formatted = true,
}) {
  final iso = mreParserIsoCode(country);
  final examples = metadataExamplesByIsoCode[iso];
  if (examples == null) {
    return null;
  }
  final raw = switch (type) {
    MREPhoneType.mobile => examples.mobile,
    MREPhoneType.fixedLine => examples.fixedLine,
    MREPhoneType.voip => examples.voip,
    MREPhoneType.tollFree => examples.tollFree,
    MREPhoneType.premiumRate => examples.premiumRate,
    MREPhoneType.sharedCost => examples.sharedCost,
    MREPhoneType.personalNumber => examples.personalNumber,
    MREPhoneType.uan => examples.uan,
    MREPhoneType.pager => examples.pager,
    MREPhoneType.voiceMail => examples.voiceMail,
  };
  if (raw.isEmpty) {
    return null;
  }
  if (!formatted) {
    return raw;
  }
  return PhoneNumber(
    isoCode: iso,
    nsn: raw,
  ).format(format: PhoneNumberFormat.nsn);
}

/// Picks the best example hint for [country] given optional [allowedTypes].
@internal
String? mreCountryHintExample(
  MRECountry? country, {
  Set<MREPhoneType>? allowedTypes,
  bool formatted = true,
}) {
  if (country == null) {
    return null;
  }
  final candidates = allowedTypes != null && allowedTypes.isNotEmpty
      ? allowedTypes
      : const [MREPhoneType.mobile, MREPhoneType.fixedLine];
  for (final type in candidates) {
    final example = mreCountryExampleForType(
      country,
      type: type,
      formatted: formatted,
    );
    if (example != null && example.isNotEmpty) {
      return example;
    }
  }
  for (final type in MREPhoneType.values) {
    final example = mreCountryExampleForType(
      country,
      type: type,
      formatted: formatted,
    );
    if (example != null && example.isNotEmpty) {
      return example;
    }
  }
  return null;
}

/// Formats national [digits] for [country] while preserving every typed digit.
@internal
String mreFormatNationalDigits(MRECountry? country, String digits) {
  final raw = mreNormalizePhoneInput(digits);
  if (raw.isEmpty ||
      country == null ||
      raw.startsWith('+') ||
      raw.startsWith('00')) {
    return raw;
  }
  final iso = mreParserIsoCode(country);
  try {
    final parsed = PhoneNumber.parse(
      raw,
      callerCountry: iso,
      destinationCountry: iso,
    );
    final format = parsed.nsn == raw
        ? PhoneNumberFormat.nsn
        : PhoneNumberFormat.national;
    final candidate = parsed.format(format: format);
    if (mreNormalizePhoneInput(candidate) == raw) {
      return candidate;
    }
  } on PhoneNumberException {
    // Fall back to direct NSN grouping below.
  }
  final direct = PhoneNumber(
    isoCode: iso,
    nsn: raw,
  ).format(format: PhoneNumberFormat.nsn);
  return mreNormalizePhoneInput(direct) == raw ? direct : raw;
}
