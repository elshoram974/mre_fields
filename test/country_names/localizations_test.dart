import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/country_names/ar.dart';
import 'package:mre_fields/country_names/fr.dart';
import 'package:mre_fields/country_names/ja.dart';
import 'package:mre_fields/country_names/zh_hant.dart';
import 'package:mre_fields/mre_fields.dart';
import 'package:mre_fields/phone_localizations/ar.dart';
import 'package:mre_fields/phone_localizations/fr.dart';

void main() {
  test('optional locales do not import or export one another', () {
    final locales = Directory('lib/country_names')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    expect(locales.length, 144);
    for (final file in locales) {
      final source = file.readAsStringSync();
      expect(
        source,
        isNot(contains("import 'package:mre_fields/country_names/")),
      );
      expect(source, isNot(contains("export '")));
    }
    expect(
      File('lib/mre_fields.dart').readAsStringSync(),
      isNot(contains("export 'country_names/")),
    );
  });

  test('optional country builders localize and fall back to English', () {
    final egypt = MRECountries.byIsoCode('EG')!;
    final taiwan = MRECountries.byIsoCode('TW')!;
    expect(mreCountryNameAr(egypt), 'مصر');
    expect(mreCountryNameFr(egypt), 'Égypte');
    expect(mreCountryNameJa(egypt), 'エジプト');
    expect(mreCountryNameZhHant(taiwan), '台灣');
    expect(mreCountryNameFr(MRECountries.byIsoCode('US')!), isNotEmpty);
  });

  test('phone strings are optional and can be customized', () {
    expect(mrePhoneStringsAr.countryPickerTitle, 'اختر الدولة');
    expect(mrePhoneStringsFr.countryPickerTitle, 'Choisir un pays');
    expect(
      mrePhoneStringsAr.copyWith(phoneInvalid: 'رسالة خاصة').phoneInvalid,
      'رسالة خاصة',
    );
    expect(
      mrePhoneStringsAr.validation.requiredField,
      const MREFieldsStrings().validation.requiredField,
    );
  });

  testWidgets('localized country names are displayed and searchable', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MREPhoneField(
            initialCountry: MRECountries.byIsoCode('SA'),
            countryNameBuilder: mreCountryNameAr,
            pickerTitle: mrePhoneStringsAr.countryPickerTitle,
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.arrow_drop_down));
    await tester.pumpAndSettle();
    expect(find.text('اختر الدولة'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'مصر');
    await tester.pump();
    expect(find.widgetWithText(ListTile, 'مصر'), findsOneWidget);
  });
}
