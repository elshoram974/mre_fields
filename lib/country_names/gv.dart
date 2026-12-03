// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the gv locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesGv = {
  "GB": "Rywvaneth Unys",
  "IM": "Ellan Vannin",
};

/// Country-name builder for the gv locale.
String mreCountryNameGv(MRECountry country) =>
    mreCountryNamesGv[country.isoCode] ?? country.name;
