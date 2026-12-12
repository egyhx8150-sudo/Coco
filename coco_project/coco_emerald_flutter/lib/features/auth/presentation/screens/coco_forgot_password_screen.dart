import 'package:flutter/material.dart';

import '../../../../core/router/coco_routes.dart';
import '../../../../core/theme/coco_theme.dart';
import '../../../../core/utils/coco_validators.dart';
import '../controllers/coco_auth_flow_controller.dart';
import '../widgets/coco_auth_widgets.dart';

class CocoForgotPasswordScreen extends StatefulWidget {
  const CocoForgotPasswordScreen({
    super.key,
    required this.controller,
  });

  final CocoAuthFlowController controller;

  @override
  State<CocoForgotPasswordScreen> createState() =>
      _CocoForgotPasswordScreenState();
}

class _CocoForgotPasswordScreenState extends State<CocoForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  bool _isSubmitting = false;
  String? _feedbackMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller.pendingEmail.isNotEmpty) {
      _emailController.text = widget.controller.pendingEmail;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onContinuePressed() async {
    if (_isSubmitting) return;

    setState(() {
      _feedbackMessage = null;
      _isError = false;
    });

    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() {
        _feedbackMessage = 'يرجى إدخال بريد إلكتروني صحيح للمتابعة.';
        _isError = true;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 180));

    if (!mounted) return;

    widget.controller.setPendingEmail(_emailController.text.trim());

    setState(() {
      _isSubmitting = false;
      _feedbackMessage =
          'تم التحقق من البريد الإلكتروني محلياً. لم يتم إرسال رسالة استعادة في هذه المرحلة.';
      _isError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CocoScreenFrame(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const CocoBrandHeader(
              title: 'استعادة كلمة المرور',
              subtitle:
                  'أدخل بريدك الإلكتروني المسجّل لمتابعة خطوات استعادة كلمة المرور.',
            ),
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
              textInputAction: TextInputAction.done,
              textDirection: TextDirection.ltr,
              validator: CocoValidators.email,
              onFieldSubmitted: (_) => _onContinuePressed(),
              onChanged: (_) {
                if (_feedbackMessage != null) {
                  setState(() => _feedbackMessage = null);
                }
              },
            ),
            const SizedBox(height: 24),
            CocoPrimaryButton(
              label: 'متابعة',
              isBusy: _isSubmitting,
              onPressed: _onContinuePressed,
            ),
            const SizedBox(height: 18),
            TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () {
                      Navigator.of(context)
                          .pushReplacementNamed(CocoRoutes.login);
                    },
              child: const Text(
                'العودة إلى تسجيل الدخول',
                style: TextStyle(
                  color: CocoPalette.emeraldLight,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
