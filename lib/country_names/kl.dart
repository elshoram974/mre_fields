// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the kl locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesKl = {"GL": "Kalaallit Nunaat"};

/// Country-name builder for the kl locale.
String mreCountryNameKl(MRECountry country) =>
    mreCountryNamesKl[country.isoCode] ?? country.name;
