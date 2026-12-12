class CocoValidators {
  CocoValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String? email(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'صيغة البريد الإلكتروني غير صحيحة.';
    }
    return null;
  }

  static String? signUpPassword(String? value) {
    final String pwd = value ?? '';
    if (pwd.isEmpty) {
      return 'يرجى إدخال كلمة المرور.';
    }
    if (pwd.length < 8) {
      return 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    final String pwd = value ?? '';
    if (pwd.isEmpty) {
      return 'يرجى إدخال كلمة المرور.';
    }
    return null;
  }

  static String? verificationDigit(String? value) {
    final String digit = (value ?? '').trim();
    if (digit.isEmpty) {
      return 'مطلوب';
    }
    if (!RegExp(r'^[0-9]$').hasMatch(digit)) {
      return 'رقم';
    }
    return null;
  }
}
