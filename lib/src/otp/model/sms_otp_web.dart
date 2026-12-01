import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:meta/meta.dart';
import 'package:web/web.dart' as web;

/// Requests a one-time code through the browser WebOTP API
/// (`navigator.credentials.get({ otp: { transport: ['sms'] } })`).
@internal
final class MREWebOtpSession {
  web.AbortController? _abort;

  Future<String?> requestCode() async {
    if (!globalContext.has('OTPCredential')) {
      return null;
    }
    final credentials = web.window.navigator.credentials;
    final abort = web.AbortController();
    _abort = abort;

    final options = JSObject();
    final otp = JSObject();
    otp['transport'] = <JSString>['sms'.toJS].toJS;
    options['otp'] = otp;
    options['signal'] = abort.signal;

    try {
      final promise = credentials.callMethod<JSPromise<JSObject?>>(
        'get'.toJS,
        options,
      );
      final credential = await promise.toDart;
      if (credential == null) {
        return null;
      }
      final code = credential['code'];
      return code.isA<JSString>() ? (code as JSString).toDart : null;
    } on Object {
      // Aborted, unsupported, or dismissed by the user.
      return null;
    } finally {
      if (identical(_abort, abort)) {
        _abort = null;
      }
    }
  }

  void cancel() {
    _abort?.abort();
    _abort = null;
  }
}
