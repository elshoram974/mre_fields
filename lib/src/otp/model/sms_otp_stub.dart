import 'package:meta/meta.dart';

/// Stub WebOTP reader on non-web platforms.
@internal
final class MREWebOtpSession {
  Future<String?> requestCode() async => null;

  void cancel() {}
}
