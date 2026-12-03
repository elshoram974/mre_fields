// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the os locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesOs = {
  "BR": "Бразили",
  "CN": "Китай",
  "DE": "Герман",
  "FR": "Франц",
  "GB": "Стыр Британи",
  "GE": "Гуырдзыстон",
  "IN": "Инди",
  "IT": "Итали",
  "JP": "Япон",
  "RU": "Уӕрӕсе",
  "US": "АИШ",
};

/// Country-name builder for the os locale.
String mreCountryNameOs(MRECountry country) =>
    mreCountryNamesOs[country.isoCode] ?? country.name;
