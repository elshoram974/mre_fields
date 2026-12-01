import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

import 'demo_frame.dart';

/// Live thousands grouping, Arabic-Indic digits, minor units and bounds
/// validation. Recorded for `doc/images/amount-field.gif`.
class AmountDemo extends StatefulWidget {
  /// Creates the demo page.
  const AmountDemo({super.key});

  @override
  State<AmountDemo> createState() => _AmountDemoState();
}

class _AmountDemoState extends State<AmountDemo> {
  MREAmountValue? _amount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final current = _amount;
    final valid = current != null && current.isValid;
    final minor = current?.minorUnits(decimalDigits: 2);

    return DemoFrame(
      title: 'Amount field',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          MREAmountFormField(
            labelText: 'MREAmountFormField',
            hintText: '0.00',
            currencySuffix: ' EGP',
            decimalDigits: 2,
            min: 10,
            max: 50000,
            showClearButton: true,
            required: false,
            onChanged: (value) => setState(() => _amount = value),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:
                  (valid ? scheme.primaryContainer : scheme.secondaryContainer)
                      .withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Text(
                  'Normalized: ${current == null || current.rawText.isEmpty ? '-' : current.rawText}',
                  style: text.bodyMedium,
                ),
                Text(
                  'Minor units (piastres): ${minor ?? '-'}',
                  style: text.bodyMedium,
                ),
                Text(
                  valid
                      ? 'Valid amount'
                      : 'Status: ${current?.error?.name ?? 'nothing typed yet'}',
                  style: text.labelLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
