import 'package:flutter_test/flutter_test.dart';

import 'package:black_secret/core/crypto/password_generator.dart';

void main() {
  test('password generator smoke', () {
    final pwd = PasswordGenerator.generate(
      const PasswordGeneratorOptions(length: 16),
    );
    expect(pwd.length, 16);
  });
}
