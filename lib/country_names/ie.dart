// Generated from Unicode CLDR 48.0 (ICU 78.3).
// Regenerate with tool/generate_country_names.mjs. See UNICODE-LICENSE.txt.
import '../src/phone/model/mre_country.dart';

/// Optional localized country names for the ie locale.
/// Untranslated entries use the package's English country name.
const Map<String, String> mreCountryNamesIe = {
  "AX": "Insules Åland",
  "BA": "Bosnia e Herzegovina",
  "BE": "Belgia",
  "BY": "Bielorussia",
  "CH": "Svissia",
  "CZ": "Tchekia",
  "DE": "Germania",
  "DK": "Dania",
  "ES": "Hispania",
  "ET": "Etiopia",
  "FJ": "Fidji",
  "FR": "Francia",
  "GB": "Unit Reyia",
  "GR": "Grecia",
  "HU": "Hungaria",
  "IE": "Irland",
  "IM": "Insul de Man",
  "IS": "Island",
  "IT": "Italia",
  "KH": "Cambodja",
  "LK": "Sri-Lanka",
  "LT": "Lituania",
  "LU": "Luxemburg",
  "LV": "Lettonia",
  "MC": "Mónaco",
  "MK": "Nord-Macedonia",
  "MQ": "Martinica",
  "MU": "Mauricio",
  "MV": "Maldivas",
  "NF": "Insul Norfolk",
  "NL": "Nederland",
  "NO": "Norvegia",
  "NZ": "Nov-Zeland",
  "PE": "Perú",
  "PH": "Filipines",
  "PL": "Polonia",
  "PR": "Porto-Rico",
  "RO": "Rumania",
  "SE": "Svedia",
  "SJ": "Svalbard e Jan Mayen",
  "SM": "San-Marino",
  "SX": "Sint-Maarten",
  "TC": "Turks e Caicos",
  "TD": "Tchad",
  "TL": "Ost-Timor",
  "TT": "Trinidad e Tobago",
  "UA": "Ukraina",
  "VA": "Cité de Vatican",
};

/// Country-name builder for the ie locale.
String mreCountryNameIe(MRECountry country) =>
    mreCountryNamesIe[country.isoCode] ?? country.name;
