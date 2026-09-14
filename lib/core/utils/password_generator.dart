import 'dart:math';

import 'password_validator.dart';

class PasswordGenerator {
  PasswordGenerator._();

  static const _uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _lowercase = 'abcdefghijklmnopqrstuvwxyz';
  static const _digits = '0123456789';
  static const _special = r'@$!%*?&';
  static const _all = '$_uppercase$_lowercase$_digits$_special';

  static String generateStrongPassword({int length = 12}) {
    final clampedLength =
        length.clamp(PasswordValidator.minLength, PasswordValidator.maxLength);
    final random = Random.secure();

    final chars = <String>[
      _uppercase[random.nextInt(_uppercase.length)],
      _lowercase[random.nextInt(_lowercase.length)],
      _digits[random.nextInt(_digits.length)],
      _special[random.nextInt(_special.length)],
    ];

    while (chars.length < clampedLength) {
      chars.add(_all[random.nextInt(_all.length)]);
    }

    chars.shuffle(random);
    return chars.join();
  }
}
