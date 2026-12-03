// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the fil locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesFil = {
  "AC": "Acsencion island",
  "BA": "Bosnia and Herzegovina",
  "EH": "Kanlurang Sahara",
  "KP": "Hilagang Korea",
  "KR": "Timog Korea",
  "LC": "Saint Lucia",
  "MF": "Saint Martin",
  "MO": "Macau SAR China",
  "PH": "Pilipinas",
  "SS": "Timog Sudan",
  "SZ": "Swaziland",
  "TA": "Tristan de Cunha",
  "US": "Estados Unidos",
};

/// Country-name builder for the fil locale.
String mreCountryNameFil(MRECountry country) =>
    mreCountryNamesFil[country.isoCode] ?? country.name;
