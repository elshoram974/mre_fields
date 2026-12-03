// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the rw locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesRw = {
  "MK": "Masedoniya y’Amajyaruguru",
  "RW": "U Rwanda",
};

/// Country-name builder for the rw locale.
String mreCountryNameRw(MRECountry country) =>
    mreCountryNamesRw[country.isoCode] ?? country.name;
