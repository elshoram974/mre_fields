import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'mre_otp_digits.dart';
import 'sms_otp_stub.dart' if (dart.library.js_interop) 'sms_otp_web.dart';

const MethodChannel _smsConsentChannel = MethodChannel(
  'net.mrecode.mre_fields/sms_consent',
);

int? _asciiDigit(int unit) {
  if (unit >= 0x30 && unit <= 0x39) {
    return unit;
  }
  if (unit >= 0x0660 && unit <= 0x0669) {
    return 0x30 + unit - 0x0660;
  }
  if (unit >= 0x06F0 && unit <= 0x06F9) {
    return 0x30 + unit - 0x06F0;
  }
  if (unit >= 0xFF10 && unit <= 0xFF19) {
    return 0x30 + unit - 0xFF10;
  }
  return null;
}

String _normalizeDigitsInText(String message) {
  final out = StringBuffer();
  for (var i = 0; i < message.length; i++) {
    final unit = message.codeUnitAt(i);
    final digit = _asciiDigit(unit);
    out.writeCharCode(digit ?? unit);
  }
  return out.toString();
}

/// Extracts a verification code of exact [length] from a full SMS [message], or
/// returns null when none matches.
///
/// Converts Arabic-Indic (`٠-٩`), Persian (`۰-۹`) and full-width (`０-９`)
/// digits inside the SMS body first, so localized carrier/bank messages such as
/// `'كود التحقق هو ١٢٣٤٥٦'` extract `'123456'`.
///
/// {@category OTP}
String? mreExtractOtpFromSms(
  String message, {
  required int length,
  MREOtpMode mode = MREOtpMode.digitsOnly,
  bool uppercase = true,
}) {
  assert(length > 0, 'OTP length must be positive.');
  if (message.isEmpty) {
    return null;
  }
  final asciiText = _normalizeDigitsInText(message);
  final pattern = mode == MREOtpMode.digitsOnly
      ? RegExp('(?<!\\d)\\d{$length}(?!\\d)')
      : RegExp('(?<![A-Za-z0-9])[A-Za-z0-9]{$length}(?![A-Za-z0-9])');

  // When alphanumeric, prefer a token containing at least one digit so normal
  // English words of the same length (such as "code" or "from" at length 4) do
  // not win over the real verification token.
  if (mode == MREOtpMode.alphanumeric) {
    for (final match in pattern.allMatches(asciiText)) {
      final token = match.group(0)!;
      if (RegExp(r'\d').hasMatch(token)) {
        return uppercase ? token.toUpperCase() : token;
      }
    }
  }

  final match = pattern.firstMatch(asciiText);
  if (match == null) {
    return null;
  }
  final token = match.group(0)!;
  return uppercase ? token.toUpperCase() : token;
}

/// Reads a single incoming SMS verification code with explicit user consent.
///
/// On Android, [MREPlatformSmsOtpReader] invokes Google Play Services'
/// **SMS User Consent API**, which displays Android's native system bottom
/// sheet (`Allow <App> to read the message below and enter the code?`) with
/// zero `READ_SMS` permissions required. On Web, it invokes the browser
/// **WebOTP API** (`navigator.credentials.get`).
///
/// Pass a custom implementation to `MREOtpField.smsReader` in tests or when
/// integrating a custom SMS transport.
///
/// {@category OTP}
abstract interface class MRESmsOtpReader {
  /// Waits for the next incoming SMS verification code, returning the extracted
  /// code of [length] when the user approves, or null on denial/timeout/cancel.
  Future<String?> listenForCode({
    required int length,
    MREOtpMode mode = MREOtpMode.digitsOnly,
    String? senderPhoneNumber,
  });

  /// Cancels an active listener, if any.
  Future<void> cancel();
}

/// Default [MRESmsOtpReader] backed by Android SMS User Consent and WebOTP.
///
/// {@category OTP}
class MREPlatformSmsOtpReader implements MRESmsOtpReader {
  /// Creates a platform SMS OTP reader.
  const MREPlatformSmsOtpReader();

  static MREWebOtpSession? _activeWebSession;

  @override
  Future<String?> listenForCode({
    required int length,
    MREOtpMode mode = MREOtpMode.digitsOnly,
    String? senderPhoneNumber,
  }) async {
    if (kIsWeb) {
      _activeWebSession?.cancel();
      final session = MREWebOtpSession();
      _activeWebSession = session;
      final raw = await session.requestCode();
      if (raw == null || raw.isEmpty) {
        return null;
      }
      return mreExtractOtpFromSms(raw, length: length, mode: mode) ??
          mreNormalizeOtpInput(raw, length: length, mode: mode);
    }

    if (defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }

    try {
      final smsBody = await _smsConsentChannel.invokeMethod<String>(
        'startSmsUserConsent',
        <String, Object?>{'senderPhoneNumber': senderPhoneNumber},
      );
      if (smsBody == null || smsBody.isEmpty) {
        return null;
      }
      return mreExtractOtpFromSms(smsBody, length: length, mode: mode);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> cancel() async {
    if (kIsWeb) {
      _activeWebSession?.cancel();
      _activeWebSession = null;
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    try {
      await _smsConsentChannel.invokeMethod<void>('stopSmsUserConsent');
    } on MissingPluginException {
      // Safe in widget tests or non-plugin hosts.
    } on PlatformException {
      // Ignore cancellation errors on teardown.
    }
  }
}

/// No-op Dart plugin registration entrypoint for iOS, macOS, Windows and Linux,
/// where SMS autofill uses `AutofillHints.oneTimeCode` without native channels.
///
/// {@category OTP}
abstract final class MREFieldsDartPlugin {
  /// Called by Flutter's generated plugin registrant on non-Android platforms.
  static void registerWith() {}
}
