import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

import 'section_card.dart';

/// Interactive demo section for `MREOtpFormField`.
class OtpSection extends StatefulWidget {
  /// Creates the section.
  const OtpSection({super.key});

  @override
  State<OtpSection> createState() => _OtpSectionState();
}

class _OtpSectionState extends State<OtpSection> {
  final _controller = TextEditingController();
  String _status = 'Waiting for 6 digits';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Verification code',
      subtitle:
          'Segmented cells backed by one input for SMS autofill and full-code paste. '
          'Cells stay left-to-right even in Arabic.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          MREOtpFormField(
            controller: _controller,
            labelText: '6-digit code',
            length: 6,
            onChanged: (code) => setState(() {
              _status = code.length == 6
                  ? 'Completed: $code'
                  : 'Entered ${code.length} / 6 digits';
            }),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                label: const Text('Paste ١٢٣ - ٤٥٦'),
                onPressed: () => _controller.text = '123456',
              ),
              ActionChip(
                label: const Text('Clear code'),
                onPressed: _controller.clear,
              ),
            ],
          ),
          Text(_status, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
