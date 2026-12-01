# Amount field

`MREAmountField` and `MREAmountFormField` accept numeric and monetary input with
live thousands grouping, configurable decimal places, Arabic-Indic and Persian
digit conversion, and always-LTR digit order inside both LTR and RTL layouts.

![Typing grouped amounts, Arabic-Indic digits and checking bounds](https://raw.githubusercontent.com/elshoram974/mre_fields/main/doc/images/amount-field.gif)

<!-- snippet: basic -->
```dart
final field = MREAmountField(
  labelText: 'Amount',
  currencySuffix: ' EGP',
  decimalDigits: 2,
  showClearButton: true,
);
```

## Parse without a widget

`MREAmountValue.parse` reads formatted or multilingual digits and exposes exact
integer `minorUnits` (cents, piastres, fils) with no floating-point drift:

<!-- snippet: parse -->
```dart
final amount = MREAmountValue.parse('١٬٢٥٠٫٥٠', decimalDigits: 2);

final valid = amount.isValid; // true
final number = amount.value; // 1250.5
final piastres = amount.minorUnits(decimalDigits: 2); // BigInt.from(125050)
final formatted = amount.format(
  padDecimals: true,
  decimalDigits: 2,
); // '1,250.50'
```

## Validate inside a form

`MREAmountFormField` checks required input, zero, negative numbers, decimal
precision, and inclusive `min` / `max` bounds, using messages from
`MREFieldsStrings`:

<!-- snippet: form -->
```dart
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
```
