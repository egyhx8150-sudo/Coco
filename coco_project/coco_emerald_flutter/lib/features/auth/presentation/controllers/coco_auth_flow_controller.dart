import 'package:flutter/foundation.dart';

/// متحكم محلي لإدارة حالة التدفق والرسائل بين شاشات المصادقة في COCO
/// دون تنفيذ أي عمليات حقيقية على خادم خارجي.
class CocoAuthFlowController extends ChangeNotifier {
  String _pendingEmail = '';
  bool _rememberMe = false;
  String? _statusMessage;
  bool _isError = false;

  String get pendingEmail => _pendingEmail;
  bool get rememberMe => _rememberMe;
  String? get statusMessage => _statusMessage;
  bool get isError => _isError;

  void setPendingEmail(String email) {
    _pendingEmail = email.trim();
    notifyListeners();
  }

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  void setStatus({required String? message, bool isError = false}) {
    _statusMessage = message;
    _isError = isError;
    notifyListeners();
  }

  void clearStatus() {
    if (_statusMessage != null || _isError) {
      _statusMessage = null;
      _isError = false;
      notifyListeners();
    }
  }
}
