import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

final _egypt = MRECountries.byIsoCode('EG')!;
final _saudi = MRECountries.byIsoCode('SA')!;
final _taiwan = MRECountries.byIsoCode('TW')!;

Widget _host({
  required MREPhoneController controller,
  required MRECountry country,
  bool follow = true,
  ValueChanged<MRECountry>? onChanged,
  GlobalKey<FormState>? formKey,
  MRECountrySelection selection = const MRECountrySelection(),
}) => MaterialApp(
  home: Scaffold(
    body: Form(
      key: formKey,
      child: MREPhoneFormField(
        controller: controller,
        initialCountry: country,
        followInitialCountry: follow,
        onInitialCountryChanged: onChanged,
        selection: selection,
      ),
    ),
  ),
);

void main() {
  testWidgets('an untouched field follows an updated initial country', (
    tester,
  ) async {
    final phone = MREPhoneController();
    final changes = <MRECountry>[];
    final formKey = GlobalKey<FormState>();
    addTearDown(phone.dispose);
    await tester.pumpWidget(
      _host(
        controller: phone,
        country: _egypt,
        onChanged: changes.add,
        formKey: formKey,
      ),
    );
    await tester.pumpWidget(
      _host(
        controller: phone,
        country: _saudi,
        onChanged: changes.add,
        formKey: formKey,
      ),
    );
    await tester.pump();
    expect(phone.country, _saudi);
    expect(changes, [_saudi]);
    formKey.currentState!.reset();
    await tester.pump();
    expect(phone.country, _saudi);
  });

  testWidgets(
    'a focused field keeps its country when the initial one changes',
    (tester) async {
      final phone = MREPhoneController();
      addTearDown(phone.dispose);
      await tester.pumpWidget(_host(controller: phone, country: _egypt));
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.pumpWidget(_host(controller: phone, country: _saudi));
      await tester.pump();
      expect(phone.country, _egypt);
    },
  );

  testWidgets('an entered number survives an updated initial country', (
    tester,
  ) async {
    final phone = MREPhoneController();
    addTearDown(phone.dispose);
    await tester.pumpWidget(_host(controller: phone, country: _egypt));
    await tester.enterText(find.byType(EditableText), '1012345678');
    await tester.pump();
    await tester.pumpWidget(_host(controller: phone, country: _saudi));
    await tester.pump();
    expect(phone.country, _egypt);
    expect(phone.number().e164, '+201012345678');
  });

  testWidgets('a queued user edit wins over a late default in the same frame', (
    tester,
  ) async {
    final phone = MREPhoneController();
    addTearDown(phone.dispose);
    var country = _egypt;
    late StateSetter changeCountry;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          changeCountry = setState;
          return _host(controller: phone, country: country);
        },
      ),
    );
    changeCountry(() => country = _saudi);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      phone.text.text = '1012345678';
    });
    await tester.pump();
    await tester.pump();
    expect(phone.country, _egypt);
    expect(phone.number().e164, '+201012345678');
  });

  testWidgets(
    'a programmatically chosen country is not replaced by a late default',
    (tester) async {
      final phone = MREPhoneController();
      addTearDown(phone.dispose);
      await tester.pumpWidget(_host(controller: phone, country: _egypt));
      phone.country = _taiwan;
      await tester.pump();
      await tester.pumpWidget(_host(controller: phone, country: _saudi));
      await tester.pump();
      expect(phone.country, _taiwan);
    },
  );

  testWidgets('initial-country updates remain opt-in', (tester) async {
    final phone = MREPhoneController();
    addTearDown(phone.dispose);
    await tester.pumpWidget(
      _host(controller: phone, country: _egypt, follow: false),
    );
    await tester.pumpWidget(
      _host(controller: phone, country: _saudi, follow: false),
    );
    await tester.pump();
    expect(phone.country, _egypt);
  });

  testWidgets('an external controller restores a saved international number', (
    tester,
  ) async {
    final phone = MREPhoneController(nationalNumber: '+886912345678');
    final formKey = GlobalKey<FormState>();
    addTearDown(phone.dispose);
    await tester.pumpWidget(
      _host(controller: phone, country: _egypt, formKey: formKey),
    );
    expect(phone.country, _taiwan);
    expect(phone.number().e164, '+886912345678');
    expect(phone.text.text, '912345678');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets(
    'replacing a controller restores its saved international number',
    (tester) async {
      final first = MREPhoneController();
      final second = MREPhoneController(nationalNumber: '+886912345678');
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await tester.pumpWidget(_host(controller: first, country: _egypt));
      await tester.pumpWidget(_host(controller: second, country: _egypt));
      await tester.pump();
      expect(second.country, _taiwan);
      expect(second.number().e164, '+886912345678');
    },
  );

  testWidgets('a saved excluded number stays visible and cannot be validated', (
    tester,
  ) async {
    final phone = MREPhoneController(nationalNumber: '+886912345678');
    final formKey = GlobalKey<FormState>();
    addTearDown(phone.dispose);
    await tester.pumpWidget(
      _host(
        controller: phone,
        country: _egypt,
        formKey: formKey,
        selection: const MRECountrySelection(exclude: {'TW'}),
      ),
    );
    expect(phone.country, _egypt);
    expect(phone.text.text, '+886912345678');
    expect(formKey.currentState!.validate(), isFalse);
  });
}
