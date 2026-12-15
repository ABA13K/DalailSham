import 'package:dali_alsham/features/auth/presentation/utils/syrian_phone.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isValidSyrianPhone', () {
    test('accepts local, plus-country and country formats', () {
      expect(isValidSyrianPhone('0944444444'), isTrue);
      expect(isValidSyrianPhone('+963944444444'), isTrue);
      expect(isValidSyrianPhone('963944444444'), isTrue);
      expect(isValidSyrianPhone('+963 944 444 444'), isTrue);
    });

    test('rejects a wrong number of digits', () {
      expect(isValidSyrianPhone('094444444'), isFalse);
      expect(isValidSyrianPhone('09444444445'), isFalse);
      expect(isValidSyrianPhone(''), isFalse);
    });
  });

  group('normalizeSyrianPhone', () {
    test('normalizes every accepted format to 963...', () {
      expect(normalizeSyrianPhone('0944444444'), '963944444444');
      expect(normalizeSyrianPhone('+963944444444'), '963944444444');
      expect(normalizeSyrianPhone('963944444444'), '963944444444');
    });
  });
}
