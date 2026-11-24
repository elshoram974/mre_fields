import 'package:flutter_test/flutter_test.dart';
import 'package:mre_fields/mre_fields.dart';

void main() {
  group('mreFoldSearchText', () {
    test('ignores case and trims', () {
      expect(mreFoldSearchText('  Egypt  '), 'egypt');
      expect(mreFoldSearchText('EGY'), 'egy');
    });

    test('drops Latin accents', () {
      expect(mreFoldSearchText('Åland Islands'), 'aland islands');
      expect(mreFoldSearchText('Curaçao'), 'curacao');
      expect(mreFoldSearchText('São Tomé & Príncipe'), 'sao tome principe');
      expect(mreFoldSearchText('Łódź Ørsted Straße'), 'lodz orsted strasse');
      // An accent typed as a separate combining mark folds the same way.
      expect(mreFoldSearchText('Café'), 'cafe');
    });

    test('removes apostrophes and turns other punctuation into one space', () {
      expect(mreFoldSearchText('Côte d’Ivoire'), 'cote divoire');
      expect(mreFoldSearchText("cote d'ivoire"), 'cote divoire');
      expect(mreFoldSearchText('St. Barthélemy'), 'st barthelemy');
      expect(mreFoldSearchText('Congo - Kinshasa'), 'congo kinshasa');
      expect(mreFoldSearchText('Antigua & Barbuda'), 'antigua barbuda');
    });

    test('unifies the Arabic letters people type interchangeably', () {
      // Alef with hamza or madda, and alef wasla, against a plain alef.
      expect(mreFoldSearchText('أفغانستان'), mreFoldSearchText('افغانستان'));
      expect(mreFoldSearchText('الإمارات'), mreFoldSearchText('الامارات'));
      expect(mreFoldSearchText('آسيا'), mreFoldSearchText('اسيا'));
      // Alef maqsura against yeh.
      expect(mreFoldSearchText('على'), mreFoldSearchText('علي'));
      // Teh marbuta against heh.
      expect(mreFoldSearchText('مكة'), mreFoldSearchText('مكه'));
      // Persian yeh and kaf against the Arabic ones.
      expect(mreFoldSearchText('ایران'), mreFoldSearchText('ايران'));
      expect(mreFoldSearchText('کویت'), mreFoldSearchText('كويت'));
    });

    test('does not merge Arabic letters that are different words', () {
      expect(mreFoldSearchText('سوريا'), isNot(mreFoldSearchText('سوريه')));
    });

    test('drops Arabic vowel marks and tatweel', () {
      expect(mreFoldSearchText('مَصْر'), 'مصر');
      expect(mreFoldSearchText('مـــصر'), 'مصر');
    });

    test('turns Arabic-Indic and Persian digits into ASCII digits', () {
      expect(mreFoldSearchText('+٩٧١'), '971');
      expect(mreFoldSearchText('۹۶۶'), '966');
    });

    test('keeps letters of other writing systems', () {
      expect(mreFoldSearchText('中国'), '中国');
      expect(mreFoldSearchText('Россия'), 'россия');
      expect(mreFoldSearchText('भारत'), 'भारत');
    });

    test('is empty for text without letters or digits', () {
      expect(mreFoldSearchText(''), '');
      expect(mreFoldSearchText(' + - () '), '');
    });
  });
}
