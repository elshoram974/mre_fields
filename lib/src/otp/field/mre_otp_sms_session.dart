import 'package:flutter/foundation.dart';

import '../model/mre_otp_digits.dart';
import '../model/mre_sms_otp_reader.dart';

/// Manages the lifecycle of an async [MRESmsOtpReader] session for `MREOtpField`,
/// guarding against stale completions after dispose, controller swaps, or locks.
@internal
final class MREOtpSmsSession {
  MRESmsOtpReader? _activeReader;
  Object? _config;
  int _generation = 0;
  bool _listening = false;
  bool _disposed = false;

  bool get isListening => _listening;

  void sync({
    required bool active,
    required MRESmsOtpReader reader,
    required int length,
    required MREOtpMode mode,
    required String? senderPhoneNumber,
    required ValueChanged<String> onCodeReceived,
  }) {
    if (_disposed || !active) {
      stop();
      return;
    }
    final config = Object.hash(length, mode, senderPhoneNumber);
    if (_listening && identical(_activeReader, reader) && _config == config) {
      return;
    }
    stop();
    final generation = ++_generation;
    _activeReader = reader;
    _config = config;
    _listening = true;

    reader
        .listenForCode(
          length: length,
          mode: mode,
          senderPhoneNumber: senderPhoneNumber,
        )
        .then((code) {
          if (_disposed || generation != _generation) {
            return;
          }
          _listening = false;
          if (code != null && code.isNotEmpty) {
            onCodeReceived(code);
          }
        });
  }

  void stop() {
    _generation++;
    _listening = false;
    _config = null;
    final reader = _activeReader;
    _activeReader = null;
    reader?.cancel();
  }

  void dispose() {
    _disposed = true;
    stop();
  }
}
