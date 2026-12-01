import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

import 'demo_frame.dart';

/// Six-digit verification cells with typing, Arabic-Indic paste and completion
/// state. Recorded for `doc/images/otp-field.gif`.
class OtpDemo extends StatefulWidget {
  /// Creates the demo page.
  const OtpDemo({super.key});

  @override
  State<OtpDemo> createState() => _OtpDemoState();
}

class _OtpDemoState extends State<OtpDemo> {
  final _controller = TextEditingController();
  String _code = '';
  bool _completed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return DemoFrame(
      title: 'Verification code',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          MREOtpFormField(
            controller: _controller,
            labelText: 'MREOtpFormField · 6 digits',
            length: 6,
            required: false,
            onChanged: (value) => setState(() {
              _code = value;
              if (value.length < 6) {
                _completed = false;
              }
            }),
            onCompleted: (_) => setState(() => _completed = true),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:
                  (_completed
                          ? scheme.primaryContainer
                          : scheme.secondaryContainer)
                      .withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Text(
                  'Normalized code: ${_code.isEmpty ? '-' : _code}',
                  style: text.bodyMedium,
                ),
                Text(
                  _completed
                      ? 'Verified (${_code.length} / 6)'
                      : 'Progress: ${_code.length} / 6 digits',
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
