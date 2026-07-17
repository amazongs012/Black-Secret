import 'package:black_secret/core/crypto/password_generator.dart';
import 'package:flutter_test/flutter_test.dart';

/// 密码生成器单元测试：长度与字符集约束。
void main() {
  test('generates password with requested length', () {
    final pwd = PasswordGenerator.generate(
      const PasswordGeneratorOptions(length: 20),
    );
    expect(pwd.length, 20);
  });

  test('requires at least one character set', () {
    expect(
      () => PasswordGenerator.generate(
        const PasswordGeneratorOptions(
          uppercase: false,
          lowercase: false,
          digits: false,
          symbols: false,
        ),
      ),
      throwsArgumentError,
    );
  });
}
