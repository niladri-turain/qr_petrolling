import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_petrolling/core/utils/validators.dart';
import 'package:qr_petrolling/l10n/app_localizations.dart';

void main() {
  test('Indian mobile validation', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(Validators.isValidMobile('9876543210'), isTrue);
    expect(Validators.isValidMobile('6000000000'), isTrue);
    expect(Validators.isValidMobile('5876543210'), isFalse); // must start 6-9
    expect(Validators.isValidMobile('987654321'), isFalse); // 9 digits
    expect(Validators.isValidMobile(''), isFalse);
    expect(Validators.mobile('', en), 'Please enter your mobile number');
    expect(Validators.mobile('12345', en), 'Enter a valid 10-digit mobile number');
    expect(Validators.mobile('9876543210', en), isNull);
  });
}
