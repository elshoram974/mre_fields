// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the tn locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesTn = {"ZA": "Aforika Borwa"};

/// Country-name builder for the tn locale.
String mreCountryNameTn(MRECountry country) =>
    mreCountryNamesTn[country.isoCode] ?? country.name;
