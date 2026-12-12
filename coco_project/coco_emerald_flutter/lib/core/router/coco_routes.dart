import 'package:flutter/material.dart';

import '../../features/auth/presentation/controllers/coco_auth_flow_controller.dart';
import '../../features/auth/presentation/screens/coco_email_verification_screen.dart';
import '../../features/auth/presentation/screens/coco_forgot_password_screen.dart';
import '../../features/auth/presentation/screens/coco_login_screen.dart';
import '../../features/auth/presentation/screens/coco_register_screen.dart';

class CocoRoutes {
  CocoRoutes._();

  static const String register = '/register';
  static const String login = '/login';
  static const String verifyCode = '/verify-code';
  static const String forgotPassword = '/forgot-password';

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
    CocoAuthFlowController controller,
  ) {
    Widget page;
    switch (settings.name) {
      case login:
        page = CocoLoginScreen(controller: controller);
      case verifyCode:
        final String emailArg =
            (settings.arguments as String?) ?? controller.pendingEmail;
        page = CocoEmailVerificationScreen(
          controller: controller,
          email: emailArg,
        );
      case forgotPassword:
        page = CocoForgotPasswordScreen(controller: controller);
      case register:
      default:
        page = CocoRegisterScreen(controller: controller);
    }

    return PageRouteBuilder<void>(
      settings: settings,
      pageBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) =>
          page,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      transitionsBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        final CurvedAnimation curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
