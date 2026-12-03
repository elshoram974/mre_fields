// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the su locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesSu = {
  "BR": "Brasil",
  "CN": "Tiongkok",
  "DE": "Jérman",
  "FR": "Prancis",
  "GB": "Britania Raya",
  "IT": "Italia",
  "JP": "Jepang",
  "RU": "Rusia",
  "US": "Amérika Sarikat",
};

/// Country-name builder for the su locale.
String mreCountryNameSu(MRECountry country) =>
    mreCountryNamesSu[country.isoCode] ?? country.name;
