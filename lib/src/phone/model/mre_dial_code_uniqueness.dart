import 'package:meta/meta.dart';

import 'mre_country.dart';

/// Whether no other country has this dial code or a longer code with this prefix.
///
/// Shared codes remain in the editor until enough digits identify a country.
@internal
bool mreHasUnambiguousDialCode(MRECountry country) =>
    _prefixCounts[country.dialCode] == 1;

final Map<String, int> _prefixCounts = () {
  final counts = <String, int>{};
  for (final country in MRECountries.all) {
    final code = country.dialCode;
    for (var length = 1; length <= code.length; length++) {
      counts.update(
        code.substring(0, length),
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
  }
  return counts;
}();
