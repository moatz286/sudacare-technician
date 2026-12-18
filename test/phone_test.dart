import 'package:flutter_test/flutter_test.dart';
import 'package:sudacare_technician/core/utils/phone.dart';

void main() {
  test('Sudan formats collapse to one canonical value', () {
    for (final v in ['0912345678', '+249 91 234 5678', '00249912345678', '249912345678', '912345678', '(091) 234-5678']) {
      expect(normalizePhone(v), '249912345678', reason: v);
    }
  });

  test('other international numbers are kept', () {
    expect(normalizePhone('+971 50 123 4567'), '971501234567');
  });

  test('rejects garbage and wrong lengths', () {
    for (final v in ['', 'abc', '12345', '0912', '+249 91 234 56789', '1234567890123456']) {
      expect(normalizePhone(v), isNull, reason: v);
    }
  });
}
