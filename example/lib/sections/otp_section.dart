import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

import 'section_card.dart';

class _DemoSmsReader implements MRESmsOtpReader {
  Completer<String?>? _pending;

  void deliverSms(String body) {
    final pending = _pending;
    if (pending != null && !pending.isCompleted) {
      pending.complete(body);
    }
  }

  @override
  Future<String?> listenForCode({
    required int length,
    MREOtpMode mode = MREOtpMode.digitsOnly,
    String? senderPhoneNumber,
  }) async {
    _pending = Completer<String?>();
    final sms = await _pending!.future;
    if (sms == null) return null;
    return mreExtractOtpFromSms(sms, length: length, mode: mode);
  }

  @override
  Future<void> cancel() async {
    final pending = _pending;
    if (pending != null && !pending.isCompleted) {
      pending.complete(null);
    }
    _pending = null;
  }
}

/// Interactive demo section for `MREOtpFormField`.
class OtpSection extends StatefulWidget {
  /// Creates the section.
  const OtpSection({super.key});

  @override
  State<OtpSection> createState() => _OtpSectionState();
}

class _OtpSectionState extends State<OtpSection> {
  final _controller = TextEditingController();
  final _smsReader = _DemoSmsReader();
  String _status = 'Waiting for 6 digits (or incoming SMS)';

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
          'Android SMS User Consent ("Allow" sheet, zero READ_SMS permission), '
          'WebOTP, and keyboard oneTimeCode autofill. Always left-to-right.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          MREOtpFormField(
            controller: _controller,
            smsReader: _smsReader,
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
                label: const Text('Simulate SMS Allow (849201)'),
                onPressed: () {
                  _controller.clear();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _smsReader.deliverSms(
                      'Your verification code is 849201. Do not share it.',
                    );
                  });
                },
              ),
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
