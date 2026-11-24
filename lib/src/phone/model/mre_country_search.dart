/// Matches each character that folds to another text. An empty text deletes the
/// character.
final Map<int, String> _folds = _buildFolds();

/// Apostrophes and quotes inside a name: `Côte d’Ivoire` is typed `cote divoire`.
final RegExp _apostrophes = RegExp("['’‘ʼ`´]");

/// Anything that is not a letter, a digit or a mark of a writing system.
final RegExp _separators = RegExp(r'[^\p{L}\p{N}\p{M}]+', unicode: true);

Map<int, String> _buildFolds() {
  final folds = <int, String>{};

  void accents(String base, String variants) {
    for (final rune in variants.runes) {
      folds[rune] = base;
    }
  }

  // Latin letters with accents, already lowercase.
  accents('a', 'àáâãäåāăąǎ');
  accents('c', 'çćĉċč');
  accents('d', 'ďđð');
  accents('e', 'èéêëēĕėęě');
  accents('g', 'ĝğġģ');
  accents('h', 'ĥħ');
  accents('i', 'ìíîïĩīĭįı');
  accents('j', 'ĵ');
  accents('k', 'ķ');
  accents('l', 'ĺļľŀł');
  accents('n', 'ñńņňŉ');
  accents('o', 'òóôõöøōŏő');
  accents('r', 'ŕŗř');
  accents('s', 'śŝşš');
  accents('t', 'ţťŧ');
  accents('u', 'ùúûüũūŭůűų');
  accents('w', 'ŵ');
  accents('y', 'ýÿŷ');
  accents('z', 'źżž');
  folds[0xDF] = 'ss';
  folds[0xE6] = 'ae';
  folds[0x153] = 'oe';
  folds[0xFE] = 'th';

  // Combining accents typed after a letter.
  for (var unit = 0x300; unit <= 0x36F; unit++) {
    folds[unit] = '';
  }

  // Arabic: tatweel, vowel marks and the superscript alef do not change the
  // word. The alef forms, the two yeh forms, teh marbuta and the two kaf forms
  // are typed interchangeably.
  folds[0x640] = '';
  for (var unit = 0x64B; unit <= 0x65F; unit++) {
    folds[unit] = '';
  }
  folds[0x670] = '';
  accents('ا', 'آأإٱ');
  accents('ي', 'ىی');
  accents('ه', 'ة');
  accents('ك', 'ک');

  // Arabic-Indic and Persian digits.
  for (var digit = 0; digit < 10; digit++) {
    folds[0x660 + digit] = '$digit';
    folds[0x6F0 + digit] = '$digit';
  }
  return folds;
}

/// Returns [text] folded for a forgiving search.
///
/// Two texts that people consider the same word fold to the same result:
///
///  * Case is ignored.
///  * Accents are dropped: `Åland` and `aland`, `Curaçao` and `curacao`.
///  * Apostrophes vanish and other punctuation becomes one space:
///    `Côte d’Ivoire` becomes `cote divoire`, `St. Barthélemy` becomes
///    `st barthelemy`.
///  * Arabic vowel marks and tatweel are dropped, and the interchangeable
///    letters are unified: `أفغانستان` and `افغانستان`, `الإمارات` and
///    `الامارات`, `مَصْر` and `مصر`.
///  * Arabic-Indic and Persian digits become ASCII digits: `+٩٧١` finds `971`.
///
/// Letters of other writing systems stay as they are, apart from case.
///
/// {@category Phone}
String mreFoldSearchText(String text) {
  final folded = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    folded.write(_folds[rune] ?? String.fromCharCode(rune));
  }
  return folded
      .toString()
      .replaceAll(_apostrophes, '')
      .replaceAll(_separators, ' ')
      .trim();
}
