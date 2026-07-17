import 'dart:math';

/// 密码生成选项：长度与字符集开关。
class PasswordGeneratorOptions {
  const PasswordGeneratorOptions({
    this.length = 16,
    this.uppercase = true,
    this.lowercase = true,
    this.digits = true,
    this.symbols = true,
  });

  final int length;
  final bool uppercase;
  final bool lowercase;
  final bool digits;
  final bool symbols;

  PasswordGeneratorOptions copyWith({
    int? length,
    bool? uppercase,
    bool? lowercase,
    bool? digits,
    bool? symbols,
  }) {
    return PasswordGeneratorOptions(
      length: length ?? this.length,
      uppercase: uppercase ?? this.uppercase,
      lowercase: lowercase ?? this.lowercase,
      digits: digits ?? this.digits,
      symbols: symbols ?? this.symbols,
    );
  }
}

/// 安全随机密码生成器（易混淆字符已从字符池剔除）。
class PasswordGenerator {
  static const String _upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  static const String _lower = 'abcdefghijkmnopqrstuvwxyz';
  static const String _digits = '23456789';
  static const String _symbols = '!@#\$%^&*()-_=+[]{};:,.?';

  /// 按 [options] 生成密码；须至少启用一种字符集，长度限制在 4–128。
  static String generate([PasswordGeneratorOptions options =
      const PasswordGeneratorOptions()]) {
    final pools = <String>[];
    if (options.uppercase) pools.add(_upper);
    if (options.lowercase) pools.add(_lower);
    if (options.digits) pools.add(_digits);
    if (options.symbols) pools.add(_symbols);
    if (pools.isEmpty) {
      throw ArgumentError('Select at least one character set');
    }

    final length = options.length.clamp(4, 128);
    final rnd = Random.secure();
    final chars = <String>[];

    // Guarantee one from each selected pool.
    for (final pool in pools) {
      chars.add(pool[rnd.nextInt(pool.length)]);
    }
    final all = pools.join();
    while (chars.length < length) {
      chars.add(all[rnd.nextInt(all.length)]);
    }
    chars.shuffle(rnd);
    return chars.join();
  }
}
