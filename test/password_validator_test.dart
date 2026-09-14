import 'package:flutter_test/flutter_test.dart';
import 'package:mcqanalysis/core/utils/password_generator.dart';
import 'package:mcqanalysis/core/utils/password_validator.dart';

void main() {
  group('PasswordValidator', () {
    test('accepts valid password', () {
      final result = PasswordValidator.validateNewPassword('Secure@1Pass');
      expect(result.isValid, isTrue);
    });

    test('rejects password shorter than 8 characters', () {
      final result = PasswordValidator.validateNewPassword('Ab1@xy');
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains('8'));
    });

    test('rejects password longer than 15 characters', () {
      final result =
          PasswordValidator.validateNewPassword('VeryLongPass@1Extra');
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains('15'));
    });

    test('rejects password without uppercase', () {
      final result = PasswordValidator.validateNewPassword('secure@1pass');
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains('uppercase'));
    });

    test('rejects password without number', () {
      final result = PasswordValidator.validateNewPassword('Secure@Pass');
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains('number'));
    });

    test('rejects password without special character', () {
      final result = PasswordValidator.validateNewPassword('Secure1Pass');
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains('special'));
    });

    test('validateChangePasswordForm requires matching confirm password', () {
      final result = PasswordValidator.validateChangePasswordForm(
        oldPassword: 'OldPass@1',
        newPassword: 'NewPass@1',
        confirmPassword: 'Different@1',
      );
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains('match'));
    });

    test('validateChangePasswordForm rejects same old and new password', () {
      final result = PasswordValidator.validateChangePasswordForm(
        oldPassword: 'SamePass@1',
        newPassword: 'SamePass@1',
        confirmPassword: 'SamePass@1',
      );
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains('different'));
    });

    test('validateChangePasswordForm accepts valid form', () {
      final result = PasswordValidator.validateChangePasswordForm(
        oldPassword: 'OldPass@1',
        newPassword: 'NewPass@1',
        confirmPassword: 'NewPass@1',
      );
      expect(result.isValid, isTrue);
    });
  });

  group('PasswordGenerator', () {
    test('generates password within length bounds', () {
      final password = PasswordGenerator.generateStrongPassword(length: 12);
      expect(password.length, 12);
      expect(PasswordValidator.validateNewPassword(password).isValid, isTrue);
    });

    test('clamps length to max 15', () {
      final password = PasswordGenerator.generateStrongPassword(length: 20);
      expect(password.length, lessThanOrEqualTo(15));
    });
  });
}
