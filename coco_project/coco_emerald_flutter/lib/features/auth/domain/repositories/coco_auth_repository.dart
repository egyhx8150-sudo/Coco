/// واجهة تجريدية (Contract) لعمليات المصادقة في تطبيق COCO.
/// لا تحتوي هذه المرحلة على أي ربط بقاعدة بيانات أو خادم أو واجهة خارجية.
abstract class CocoAuthRepository {
  Future<void> prepareEmailVerification({
    required String email,
    required String password,
  });

  Future<void> verifyEmailCode({
    required String email,
    required String code,
  });

  Future<void> resendVerificationCode({
    required String email,
  });

  Future<void> validateLoginCredentials({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<void> preparePasswordRecovery({
    required String email,
  });
}
