import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/router/coco_routes.dart';
import '../../../../core/theme/coco_theme.dart';
import '../../../../core/utils/coco_validators.dart';
import '../controllers/coco_auth_flow_controller.dart';
import '../widgets/coco_auth_widgets.dart';

class CocoRegisterScreen extends StatefulWidget {
  const CocoRegisterScreen({
    super.key,
    required this.controller,
  });

  final CocoAuthFlowController controller;

  @override
  State<CocoRegisterScreen> createState() => _CocoRegisterScreenState();
}

class _CocoRegisterScreenState extends State<CocoRegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _feedbackMessage;
  bool _isError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSendVerificationCode() async {
    if (_isSubmitting) return;

    setState(() {
      _feedbackMessage = null;
      _isError = false;
    });

    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() {
        _feedbackMessage = 'يرجى التحقق من صحة البيانات المدخلة.';
        _isError = true;
      });
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );

      if (!mounted) return;

      widget.controller.setPendingEmail(email);
      setState(() => _isSubmitting = false);

      await Navigator.of(context).pushNamed(
        CocoRoutes.verifyCode,
        arguments: email,
      );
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
        _feedbackMessage = 'حدث خطأ أثناء إنشاء الحساب. حاول مجدداً.';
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
            const CocoBrandHeader(title: 'إنشاء حساب جديد'),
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
              hintText: '8 أحرف على الأقل',
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              obscureText: _obscurePassword,
              validator: CocoValidators.signUpPassword,
              onToggleObscure: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              onFieldSubmitted: (_) => _onSendVerificationCode(),
              onChanged: (_) {
                if (_feedbackMessage != null) {
                  setState(() => _feedbackMessage = null);
                }
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'سيتم إرسال رمز التحقق إلى بريدك الإلكتروني لتأكيد الحساب.',
              style: TextStyle(
                color: CocoPalette.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            CocoPrimaryButton(
              label: 'إرسال رمز التحقق',
              isBusy: _isSubmitting,
              onPressed: _onSendVerificationCode,
            ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              children: <Widget>[
                const Text(
                  'لديك حساب بالفعل؟',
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
                              .pushReplacementNamed(CocoRoutes.login);
                        },
                  child: const Text(
                    'تسجيل الدخول',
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
