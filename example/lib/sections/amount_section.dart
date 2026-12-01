import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

import 'section_card.dart';

const _amountSamples = ['1250.50', '١٢٬٥٠٠٫٧٥', '999999.99', '5'];

/// Interactive demo section for `MREAmountFormField`.
class AmountSection extends StatefulWidget {
  /// Creates the section.
  const AmountSection({super.key});

  @override
  State<AmountSection> createState() => _AmountSectionState();
}

class _AmountSectionState extends State<AmountSection> {
  final _controller = MREAmountController();
  MREAmountValue? _value;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minor = _value?.minorUnits(decimalDigits: 2);
    return SectionCard(
      title: 'Amount field',
      subtitle:
          'Groups thousands as you type, converts Arabic-Indic and Persian digits, '
          'and computes exact integer minor units.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          MREAmountFormField(
            controller: _controller,
            labelText: 'Amount',
            currencySuffix: ' EGP',
            min: 10,
            max: 1000000,
            showClearButton: true,
            onChanged: (value) => setState(() => _value = value),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sample in _amountSamples)
                ActionChip(
                  label: Text(sample),
                  onPressed: () {
                    final parsed = MREAmountValue.parse(sample);
                    if (parsed.value != null) {
                      _controller.setValue(parsed.value!);
                    } else {
                      _controller.text.text = sample;
                    }
                    setState(() {
                      _value = _controller.amount(min: 10, max: 1000000);
                    });
                  },
                ),
            ],
          ),
          Text(
            'Minor units: ${minor ?? '-'} · Raw: ${_value?.rawText.isEmpty ?? true ? '-' : _value!.rawText}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
