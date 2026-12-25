import 'package:flutter_test/flutter_test.dart';
import 'package:shoplite/core/validators.dart';

void main() {
  test('validateEmail: зөв и-мэйлд алдаа буцаахгүй', () {
    expect(validateEmail('bat@num.mn'), isNull);
    expect(validateEmail('  bat@num.mn  '), isNull);
  });

  test('validateEmail: хоосон ба буруу хэлбэрт тохирох мессеж буцаана', () {
    expect(validateEmail(''), 'И-мэйлээ оруулна уу');
    expect(validateEmail('bat@num'), 'И-мэйл буруу байна');
    expect(validateEmail('bat num@a.mn'), 'И-мэйл буруу байна');
  });

  test('validatePhone: 6–9-өөр эхэлсэн 8 оронтой дугаарыг л зөвшөөрнө', () {
    expect(validatePhone('9911 2233'), isNull);
    expect(validatePhone('9911223'), isNotNull);
    expect(validatePhone('19112233'), isNotNull);
  });
}
