// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the oc locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesOc = {
  "ES": "Espanha",
  "FR": "França",
  "HK": "Hong Kong",
};

/// Country-name builder for the oc locale.
String mreCountryNameOc(MRECountry country) =>
    mreCountryNamesOc[country.isoCode] ?? country.name;
