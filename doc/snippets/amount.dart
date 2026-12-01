// Compiled snippets embedded in the Amount API docs and guide.
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

/// Basic currency input with live thousands grouping.
Widget basicAmount() {
  // #region basic
  final field = MREAmountField(
    labelText: 'Amount',
    currencySuffix: ' EGP',
    decimalDigits: 2,
    showClearButton: true,
  );
  // #endregion basic

  return field;
}

/// Parses an amount without any widget.
List<Object?> parseAmount() {
  // #region parse
  final amount = MREAmountValue.parse('١٬٢٥٠٫٥٠', decimalDigits: 2);

  final valid = amount.isValid; // true
  final number = amount.value; // 1250.5
  final piastres = amount.minorUnits(decimalDigits: 2); // BigInt.from(125050)
  final formatted = amount.format(
    padDecimals: true,
    decimalDigits: 2,
  ); // '1,250.50'
  // #endregion parse

  return [valid, number, piastres, formatted];
}

/// Validated amount inside a form.
Widget amountForm(GlobalKey<FormState> formKey) {
  // #region form
  final form = Form(
    key: formKey,
    child: MREAmountFormField(
      labelText: 'Transfer amount',
      currencyPrefix: r'$',
      allowZero: false,
      min: 10,
      max: 50000,
    ),
  );
  // #endregion form

  return form;
}
