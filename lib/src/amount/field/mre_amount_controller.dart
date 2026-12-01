import 'package:flutter/widgets.dart';

import '../../text/field/mre_safe_text_editing_controller.dart';
import '../model/mre_amount_formatter.dart';
import '../model/mre_amount_value.dart';

/// Holds and parses the text of an `MREAmountField`.
///
/// Notifies listeners whenever [text] changes. Dispose a controller you create.
///
/// {@category Amount}
class MREAmountController extends ChangeNotifier {
  /// Creates an amount controller, optionally starting from [initialText].
  MREAmountController({String? initialText})
    : text = MRESafeTextEditingController(text: initialText) {
    text.addListener(notifyListeners);
  }

  /// Underlying editor controller.
  final TextEditingController text;

  /// Parses the current text with the supplied rules.
  MREAmountValue amount({
    int decimalDigits = 2,
    bool allowNegative = false,
    bool allowZero = true,
    double? min,
    double? max,
    String groupSeparator = ',',
    String decimalSeparator = '.',
  }) {
    return MREAmountValue.parse(
      text.text,
      decimalDigits: decimalDigits,
      allowNegative: allowNegative,
      allowZero: allowZero,
      min: min,
      max: max,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    );
  }

  /// Sets the field from a numeric [value], formatted with the given rules.
  void setValue(
    num value, {
    int decimalDigits = 2,
    bool groupThousands = true,
    String groupSeparator = ',',
    String decimalSeparator = '.',
    bool trimTrailingZeros = true,
  }) {
    var fixed = value.toStringAsFixed(decimalDigits);
    if (decimalDigits > 0 && trimTrailingZeros && fixed.contains('.')) {
      fixed = fixed.replaceFirst(RegExp(r'\.?0+$'), '');
    }
    if (fixed == '-0') {
      fixed = '0';
    }
    final formatted = mreFormatNormalizedAmount(
      fixed,
      groupSeparator: groupThousands ? groupSeparator : '',
      decimalSeparator: decimalSeparator,
    );
    text.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  /// Clears the field.
  void clear() => text.clear();

  /// Disposes the underlying [TextEditingController].
  @override
  void dispose() {
    text.removeListener(notifyListeners);
    text.dispose();
    super.dispose();
  }
}
