import 'package:flutter_test/flutter_test.dart';
import 'package:mre_fields/amount.dart' as amount;
import 'package:mre_fields/direction.dart' as direction;
import 'package:mre_fields/otp.dart' as otp;
import 'package:mre_fields/password.dart' as password;
import 'package:mre_fields/phone.dart' as phone;
import 'package:mre_fields/text.dart' as text;

void main() {
  test('every slim sub-export compiles and exposes its domain API', () {
    expect(direction.detectTextDirection('مرحبا').name, 'rtl');
    expect(text.mreFilterSuggestions(const ['Cairo'], ''), ['Cairo']);
    expect(phone.MREPhoneNumber.parse('+201012345678').isValid, isTrue);
    expect(amount.MREAmountValue.parse('1,250.50').value, 1250.5);
    expect(otp.mreNormalizeOtpInput('١٢٣٤', length: 4), '1234');
    expect(
      const password.MREPasswordVisibilityButton(
        obscured: true,
        onPressed: null,
      ).obscured,
      isTrue,
    );
  });
}
