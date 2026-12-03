import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

final _egypt = MRECountries.byIsoCode('EG')!;
final _taiwan = MRECountries.byIsoCode('TW')!;
const _selection = MRECountrySelection(
  include: {'EG', 'TW'},
  favorites: ['TW'],
);
bool _hideTaiwan(MRECountry country) => country.isoCode != 'TW';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
}

Future<void> _openPicker(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.arrow_drop_down));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('picker filter hides a country and its favorite', (tester) async {
    await _pump(
      tester,
      MREPhoneFormField(
        initialCountry: _egypt,
        selection: _selection,
        countryPickerFilter: _hideTaiwan,
      ),
    );
    await _openPicker(tester);
    expect(find.widgetWithText(ListTile, _egypt.name), findsOneWidget);
    expect(find.widgetWithText(ListTile, _taiwan.name), findsNothing);
  });

  testWidgets(
    'hidden ISO codes hide only picker entries, not the saved value',
    (tester) async {
      final controller = MREPhoneController(
        country: _taiwan,
        nationalNumber: '912345678',
      );
      final formKey = GlobalKey<FormState>();
      addTearDown(controller.dispose);
      await _pump(
        tester,
        Form(
          key: formKey,
          child: MREPhoneFormField(
            controller: controller,
            selection: const MRECountrySelection(
              include: {'EG', 'TW'},
              favorites: ['TW'],
              hidden: {'TW'},
            ),
          ),
        ),
      );
      expect(controller.number().e164, '+886912345678');
      expect(formKey.currentState!.validate(), isTrue);
      await _openPicker(tester);
      expect(find.widgetWithText(ListTile, _taiwan.name), findsNothing);
    },
  );

  testWidgets('the default picker still includes every selected country', (
    tester,
  ) async {
    await _pump(
      tester,
      MREPhoneFormField(initialCountry: _egypt, selection: _selection),
    );
    await _openPicker(tester);
    expect(find.widgetWithText(ListTile, _taiwan.name), findsWidgets);
  });

  testWidgets('hidden country accepts an international number', (tester) async {
    final controller = MREPhoneController(country: _egypt);
    final formKey = GlobalKey<FormState>();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      Form(
        key: formKey,
        child: MREPhoneFormField(
          controller: controller,
          selection: _selection,
          countryPickerFilter: _hideTaiwan,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '+886912345678');
    await tester.pump();
    expect(controller.country, _taiwan);
    expect(controller.number().e164, '+886912345678');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('autofill accepts a number from a hidden country', (
    tester,
  ) async {
    final controller = MREPhoneController(country: _egypt);
    final formKey = GlobalKey<FormState>();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      Form(
        key: formKey,
        child: MREPhoneFormField(
          controller: controller,
          selection: _selection,
          countryPickerFilter: _hideTaiwan,
        ),
      ),
    );
    final editable = tester.state<EditableTextState>(find.byType(EditableText));
    editable.autofill(const TextEditingValue(text: '+886912345678'));
    await tester.pump();
    expect(controller.country, _taiwan);
    expect(controller.number().e164, '+886912345678');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('saved hidden country remains selected and valid', (
    tester,
  ) async {
    final controller = MREPhoneController(
      country: _taiwan,
      nationalNumber: '912345678',
    );
    final formKey = GlobalKey<FormState>();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      Form(
        key: formKey,
        child: MREPhoneFormField(
          controller: controller,
          selection: _selection,
          countryPickerFilter: _hideTaiwan,
        ),
      ),
    );
    expect(controller.country, _taiwan);
    expect(controller.number().e164, '+886912345678');
    expect(formKey.currentState!.validate(), isTrue);
    await _openPicker(tester);
    expect(find.widgetWithText(ListTile, _taiwan.name), findsNothing);
  });

  testWidgets('changing the picker filter does not reset the number', (
    tester,
  ) async {
    final controller = MREPhoneController(
      country: _taiwan,
      nationalNumber: '912345678',
    );
    addTearDown(controller.dispose);
    Widget field(bool hide) => MREPhoneFormField(
      controller: controller,
      selection: _selection,
      countryPickerFilter: hide ? _hideTaiwan : null,
    );
    await _pump(tester, field(false));
    await _pump(tester, field(true));
    expect(controller.country, _taiwan);
    expect(controller.number().e164, '+886912345678');
    await _openPicker(tester);
    expect(find.widgetWithText(ListTile, _taiwan.name), findsNothing);
  });
}
