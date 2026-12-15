import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Directionality(
          textDirection: TextDirection.ltr,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
}

TextField _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

void main() {
  testWidgets('Arabic hint keeps its own direction in a fixed LTR field', (
    tester,
  ) async {
    await _pump(
      tester,
      const MRETextField(
        hintText: 'البريد الإلكتروني',
        autofillKind: MREAutofillKind.email,
      ),
    );
    final field = _field(tester);
    expect(field.decoration!.hintTextDirection, TextDirection.rtl);
    expect(field.textDirection, TextDirection.ltr);
  });

  testWidgets('fixed left alignment is released while only a hint shows', (
    tester,
  ) async {
    await _pump(
      tester,
      const MRETextField(
        hintText: 'كلمة المرور',
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.left,
      ),
    );
    expect(_field(tester).textAlign, TextAlign.start);
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(_field(tester).textAlign, TextAlign.left);
  });

  testWidgets('empty field with only a hint takes the hint direction', (
    tester,
  ) async {
    await _pump(tester, const MRETextField(hintText: 'اكتب هنا'));
    expect(_field(tester).textDirection, TextDirection.rtl);
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    expect(_field(tester).textDirection, TextDirection.ltr);
  });

  testWidgets('phone hint follows its language', (tester) async {
    await _pump(tester, const MREPhoneField(hintText: 'رقم الهاتف'));
    expect(_field(tester).decoration!.hintTextDirection, TextDirection.rtl);
  });
}
