// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the bo locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesBo = {
  "CN": "རྒྱ་ནག",
  "DE": "འཇར་མན་",
  "GB": "དབྱིན་ཇི་",
  "IN": "རྒྱ་གར་",
  "IT": "ཨི་ཀྲར་ལི་",
  "JP": "ཉི་ཧོང་",
  "KR": "ལྷོ་ཀོ་རི་ཡ།",
  "NP": "བལ་ཡུལ་",
  "RU": "ཨུ་རུ་སུ་",
  "US": "ཨ་མེ་རི་ཀ།",
};

/// Country-name builder for the bo locale.
String mreCountryNameBo(MRECountry country) =>
    mreCountryNamesBo[country.isoCode] ?? country.name;
