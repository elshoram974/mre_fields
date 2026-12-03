// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the za locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesZa = {"CN": "Cunghgoz"};

/// Country-name builder for the za locale.
String mreCountryNameZa(MRECountry country) =>
    mreCountryNamesZa[country.isoCode] ?? country.name;
