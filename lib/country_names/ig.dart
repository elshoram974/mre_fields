// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the ig locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesIg = {
  "AG": "Antigua na Barbuda",
  "BM": "Bemuda",
  "CC": "Agwaetiti Cocos (Keeling)",
  "CF": "Central African Republik",
  "CG": "Congo",
  "CK": "Agwaetiti Cook",
  "CR": "Kosta Rika",
  "CW": "Kurakao",
  "CX": "Agwaetiti Christmas",
  "DO": "Dominican Republik",
  "EH": "Ọdịda Anyanwụ Sahara",
  "JM": "Jamaika",
  "LY": "Libia",
  "MH": "Agwaetiti Marshall",
  "MP": "Agwaetiti Northern Mariana",
  "MV": "Maldivesa",
  "NF": "Agwaetiti Norfolk",
  "NG": "Naịjịrịa",
  "PS": "Mpaghara ndị Palestine",
  "SB": "Agwaetiti Solomon",
  "TT": "Trinidad na Tobago",
};

/// Country-name builder for the ig locale.
String mreCountryNameIg(MRECountry country) =>
    mreCountryNamesIg[country.isoCode] ?? country.name;
