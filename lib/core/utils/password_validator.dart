class PasswordValidationResult {
  final bool isValid;
  final String? errorMessage;

  const PasswordValidationResult({
    required this.isValid,
    this.errorMessage,
  });

  static const valid = PasswordValidationResult(isValid: true);
}

class PasswordValidator {
  PasswordValidator._();

  static const int minLength = 8;
  static const int maxLength = 15;
  static final RegExp _uppercase = RegExp(r'[A-Z]');
  static final RegExp _digit = RegExp(r'[0-9]');
  static final RegExp _special = RegExp(r'[@$!%*?&]');

  static PasswordValidationResult validateNewPassword(String password) {
    if (password.length < minLength) {
      return PasswordValidationResult(
        isValid: false,
        errorMessage: 'Password must be at least $minLength characters',
      );
    }
    if (password.length > maxLength) {
      return PasswordValidationResult(
        isValid: false,
        errorMessage: 'Password must be at most $maxLength characters',
      );
    }
    if (!_uppercase.hasMatch(password)) {
      return PasswordValidationResult(
        isValid: false,
        errorMessage: 'Password must contain at least one uppercase letter',
      );
    }
    if (!_digit.hasMatch(password)) {
      return PasswordValidationResult(
        isValid: false,
        errorMessage: 'Password must contain at least one number',
      );
    }
    if (!_special.hasMatch(password)) {
      return PasswordValidationResult(
        isValid: false,
        errorMessage:
            'Password must contain at least one special character (@\$!%*?&)',
      );
    }
    return PasswordValidationResult.valid;
  }

  static bool passwordsMatch(String a, String b) => a == b;

  static PasswordValidationResult validateChangePasswordForm({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    if (oldPassword.trim().isEmpty) {
      return const PasswordValidationResult(
        isValid: false,
        errorMessage: 'Current password is required',
      );
    }

    final newResult = validateNewPassword(newPassword);
    if (!newResult.isValid) {
      return newResult;
    }

    if (!passwordsMatch(newPassword, confirmPassword)) {
      return const PasswordValidationResult(
        isValid: false,
        errorMessage: 'New password and confirm password do not match',
      );
    }

    if (oldPassword == newPassword) {
      return const PasswordValidationResult(
        isValid: false,
        errorMessage: 'New password must be different from current password',
      );
    }

    return PasswordValidationResult.valid;
  }
}
