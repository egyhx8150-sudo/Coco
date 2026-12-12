import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coco_app/main.dart';

void main() {
  testWidgets('register screen shows required elements and excludes login-only items',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CocoAuthApp());

    expect(find.text('COCO'), findsOneWidget);
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    expect(find.text('إرسال رمز التحقق'), findsOneWidget);
    expect(find.text('تذكرني'), findsNothing);
    expect(find.text('نسيت كلمة المرور؟'), findsNothing);
  });

  testWidgets('validates empty fields and navigates to verification and login screens',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CocoAuthApp());

    await tester.tap(find.text('إرسال رمز التحقق'));
    await tester.pumpAndSettle();
  final emailState = tester.state<FormFieldState<String>>(find.byType(TextFormField).first);
  expect(emailState.errorText, isNotNull);

    await tester.enterText(find.byType(TextFormField).first, 'user@coco.app');
    await tester.enterText(find.byType(TextFormField).last, 'secret123');
    await tester.tap(find.text('إرسال رمز التحقق'));
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pumpAndSettle();

    expect(find.text('تأكيد رمز التحقق'), findsOneWidget);
    expect(find.text('تأكيد الرمز'), findsOneWidget);
    expect(find.text('إعادة إرسال الرمز'), findsOneWidget);

    await tester.tap(find.text('العودة إلى إنشاء حساب جديد'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('تذكرني'), findsOneWidget);
    expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);

    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();

    expect(find.text('استعادة كلمة المرور'), findsOneWidget);
    expect(find.text('متابعة'), findsOneWidget);
  });
}
