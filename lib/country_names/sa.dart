// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the sa locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesSa = {
  "BR": "ब्राजील",
  "CN": "चीन:",
  "DE": "जर्मनीदेश:",
  "FR": "फ़्रांस:",
  "GB": "संयुक्त राष्ट्र:",
  "IN": "भारतः",
  "IT": "इटली:",
  "JP": "जापन:",
  "RU": "रष्यदेश:",
  "US": "संयुक्त राज्य:",
};

/// Country-name builder for the sa locale.
String mreCountryNameSa(MRECountry country) =>
    mreCountryNamesSa[country.isoCode] ?? country.name;
