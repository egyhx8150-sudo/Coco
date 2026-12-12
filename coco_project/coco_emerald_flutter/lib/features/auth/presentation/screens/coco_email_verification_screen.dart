import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/router/coco_routes.dart';
import '../../../../core/theme/coco_theme.dart';
import '../controllers/coco_auth_flow_controller.dart';
import '../widgets/coco_auth_widgets.dart';

class CocoEmailVerificationScreen extends StatefulWidget {
  const CocoEmailVerificationScreen({
    super.key,
    required this.controller,
    required this.email,
  });

  final CocoAuthFlowController controller;
  final String email;

  @override
  State<CocoEmailVerificationScreen> createState() =>
      _CocoEmailVerificationScreenState();
}

class _CocoEmailVerificationScreenState
    extends State<CocoEmailVerificationScreen> {
  static const int _codeLength = 6;

  final List<TextEditingController> _digitControllers =
      List<TextEditingController>.generate(
    _codeLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List<FocusNode>.generate(
    _codeLength,
    (_) => FocusNode(),
  );

  bool _isConfirming = false;
  bool _isResending = false;
  String? _feedbackMessage;
  bool _isError = false;

  @override
  void dispose() {
    for (final TextEditingController ctrl in _digitControllers) {
      ctrl.dispose();
    }
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _enteredCode =>
      _digitControllers.map((TextEditingController c) => c.text.trim()).join();

  Future<void> _onConfirmCode() async {
    if (_isConfirming || _isResending) return;

    final String code = _enteredCode;

    if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      setState(() {
        _feedbackMessage = 'أدخل رمز التحقق المكوّن من 6 أرقام.';
        _isError = true;
      });
      return;
    }

    setState(() {
      _isConfirming = true;
      _feedbackMessage = null;
      _isError = false;
    });

    try {
      await Supabase.instance.client.auth.verifyOTP(
        type: OtpType.email,
        email: widget.email,
        token: code,
      );

      if (!mounted) return;

      setState(() {
        _isConfirming = false;
        _feedbackMessage = 'تم تأكيد البريد الإلكتروني بنجاح.';
        _isError = false;
      });
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _isConfirming = false;
        _feedbackMessage = error.message;
        _isError = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isConfirming = false;
        _feedbackMessage = 'تعذر التحقق من الرمز. حاول مجدداً.';
        _isError = true;
      });
    }
  }

  Future<void> _onResendCode() async {
  if (_isConfirming || _isResending) return;

  setState(() {
    _isResending = true;
    _feedbackMessage = null;
    _isError = false;
  });

  try {
    await Supabase.instance.client.auth.resend(
      type: OtpType.signup,
      email: widget.email,
    );

    if (!mounted) return;

    setState(() {
      _isResending = false;
      _feedbackMessage = 'تم إرسال رمز تحقق جديد إلى بريدك الإلكتروني.';
      _isError = false;
    });
  } on AuthException catch (error) {
    if (!mounted) return;
    setState(() {
      _isResending = false;
      _feedbackMessage = error.message;
      _isError = true;
    });
  } catch (_) {
    if (!mounted) return;
    setState(() {
      _isResending = false;
      _feedbackMessage = 'تعذرت إعادة إرسال الرمز. حاول مجدداً.';
      _isError = true;
    });
  }
}

  void _onDigitChanged(int index, String value) {
    if (_feedbackMessage != null) {
      setState(() {
        _feedbackMessage = null;
        _isError = false;
      });
    }

    if (value.length > 1) {
      final String lastChar = value.substring(value.length - 1);
      _digitControllers[index].text = lastChar;
      _digitControllers[index].selection = TextSelection.fromPosition(
        TextPosition(offset: _digitControllers[index].text.length),
      );
      if (RegExp(r'^[0-9]$').hasMatch(lastChar) && index < _codeLength - 1) {
        _focusNodes[index + 1].requestFocus();
      }
      return;
    }

    if (value.isNotEmpty &&
        RegExp(r'^[0-9]$').hasMatch(value) &&
        index < _codeLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String targetEmail = widget.email.isNotEmpty
        ? widget.email
        : 'بريدك الإلكتروني';

    return CocoScreenFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CocoBrandHeader(
            title: 'تأكيد رمز التحقق',
            subtitle:
                'أدخل رمز التحقق المكوّن من 6 أرقام المرسل إلى $targetEmail.',
          ),
          const SizedBox(height: 24),
          if (_feedbackMessage != null) ...<Widget>[
            CocoFeedbackBanner(
              message: _feedbackMessage!,
              isError: _isError,
            ),
            const SizedBox(height: 18),
          ],
          const CocoFieldLabel(text: 'رمز التحقق'),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List<Widget>.generate(_codeLength, (int index) {
                return SizedBox(
                  width: 48,
                  height: 54,
                  child: TextField(
                    controller: _digitControllers[index],
                    focusNode: _focusNodes[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    textInputAction: index == _codeLength - 1
                        ? TextInputAction.done
                        : TextInputAction.next,
                    style: const TextStyle(
                      color: CocoPalette.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    onChanged: (String val) => _onDigitChanged(index, val),
                    onSubmitted: index == _codeLength - 1
                        ? (_) => _onConfirmCode()
                        : null,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: CocoPalette.surface,
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: CocoPalette.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: CocoPalette.emeraldPrimary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 24),
          CocoPrimaryButton(
            label: 'تأكيد الرمز',
            isBusy: _isConfirming,
            onPressed: _onConfirmCode,
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: (_isConfirming || _isResending) ? null : _onResendCode,
            child: _isResending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        CocoPalette.emeraldLight,
                      ),
                    ),
                  )
                : const Text(
                    'إعادة إرسال الرمز',
                    style: TextStyle(
                      color: CocoPalette.emeraldLight,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: (_isConfirming || _isResending)
                ? null
                : () {
                    Navigator.of(context)
                        .pushReplacementNamed(CocoRoutes.register);
                  },
            child: const Text(
              'العودة إلى إنشاء حساب جديد',
              style: TextStyle(
                color: CocoPalette.textSecondary,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
