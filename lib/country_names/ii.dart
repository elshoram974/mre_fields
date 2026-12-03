// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the ii locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesIi = {
  "BE": "ꀘꆹꏃ",
  "BR": "ꀠꑭ",
  "CN": "ꍏꇩ",
  "DE": "ꄓꇩ",
  "FR": "ꃔꇩ",
  "GB": "ꑱꇩ",
  "IN": "ꑴꄗ",
  "IT": "ꑴꄊꆺ",
  "JP": "ꏝꀪ",
  "MX": "ꃀꑭꇬ",
  "RU": "ꊉꇆꌦ",
  "US": "ꂰꇩ",
};

/// Country-name builder for the ii locale.
String mreCountryNameIi(MRECountry country) =>
    mreCountryNamesIi[country.isoCode] ?? country.name;
