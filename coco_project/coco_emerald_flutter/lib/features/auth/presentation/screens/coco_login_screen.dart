import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/router/coco_routes.dart';
import '../../../../core/theme/coco_theme.dart';
import '../../../../core/utils/coco_validators.dart';
import '../controllers/coco_auth_flow_controller.dart';
import '../widgets/coco_auth_widgets.dart';

class CocoLoginScreen extends StatefulWidget {
  const CocoLoginScreen({
    super.key,
    required this.controller,
  });

  final CocoAuthFlowController controller;

  @override
  State<CocoLoginScreen> createState() => _CocoLoginScreenState();
}

class _CocoLoginScreenState extends State<CocoLoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  late bool _rememberMe;
  bool _isSubmitting = false;
  String? _feedbackMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _rememberMe = widget.controller.rememberMe;
    if (widget.controller.pendingEmail.isNotEmpty) {
      _emailController.text = widget.controller.pendingEmail;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    if (_isSubmitting) return;

    setState(() {
      _feedbackMessage = null;
      _isError = false;
    });

    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() {
        _feedbackMessage = 'يرجى إدخال بريد إلكتروني وكلمة مرور صحيحين.';
        _isError = true;
      });
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      widget.controller.setPendingEmail(_emailController.text.trim());
      widget.controller.setRememberMe(_rememberMe);

      setState(() {
        _isSubmitting = false;
        _feedbackMessage = 'تم تسجيل الدخول بنجاح.';
        _isError = false;
      });
    } on AuthException catch (error) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
        _feedbackMessage = error.message;
        _isError = true;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
        _feedbackMessage = 'حدث خطأ أثناء تسجيل الدخول. حاول مجدداً.';
        _isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CocoScreenFrame(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const CocoBrandHeader(title: 'تسجيل الدخول'),
            const SizedBox(height: 24),
            if (_feedbackMessage != null) ...<Widget>[
              CocoFeedbackBanner(
                message: _feedbackMessage!,
                isError: _isError,
              ),
              const SizedBox(height: 18),
            ],
            CocoTextField(
              controller: _emailController,
              label: 'البريد الإلكتروني',
              hintText: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              textDirection: TextDirection.ltr,
              validator: CocoValidators.email,
              onChanged: (_) {
                if (_feedbackMessage != null) {
                  setState(() => _feedbackMessage = null);
                }
              },
            ),
            const SizedBox(height: 16),
            CocoTextField(
              controller: _passwordController,
              label: 'كلمة المرور',
              hintText: 'أدخل كلمة المرور',
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              obscureText: _obscurePassword,
              validator: CocoValidators.loginPassword,
              onToggleObscure: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              onFieldSubmitted: (_) => _onLoginPressed(),
              onChanged: (_) {
                if (_feedbackMessage != null) {
                  setState(() => _feedbackMessage = null);
                }
              },
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _isSubmitting
                      ? null
                      : () {
                          final bool nextVal = !_rememberMe;
                          setState(() => _rememberMe = nextVal);
                          widget.controller.setRememberMe(nextVal);
                        },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: _isSubmitting
                                ? null
                                : (bool? value) {
                                    final bool nextVal = value ?? false;
                                    setState(() => _rememberMe = nextVal);
                                    widget.controller.setRememberMe(nextVal);
                                  },
                            activeColor: CocoPalette.emeraldPrimary,
                            checkColor: const Color(0xFF032218),
                            side: const BorderSide(
                              color: CocoPalette.border,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'تذكرني',
                          style: TextStyle(
                            color: CocoPalette.textSecondary,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          Navigator.of(context)
                              .pushNamed(CocoRoutes.forgotPassword);
                        },
                  child: const Text(
                    'نسيت كلمة المرور؟',
                    style: TextStyle(
                      color: CocoPalette.emeraldLight,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            CocoPrimaryButton(
              label: 'تسجيل الدخول',
              isBusy: _isSubmitting,
              onPressed: _onLoginPressed,
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(
                  'ليس لديك حساب؟',
                  style: TextStyle(
                    color: CocoPalette.textSecondary,
                    fontSize: 14,
                  ),
                ),
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          Navigator.of(context)
                              .pushReplacementNamed(CocoRoutes.register);
                        },
                  child: const Text(
                    'إنشاء حساب',
                    style: TextStyle(
                      color: CocoPalette.emeraldLight,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
