// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:laporpadang1/main.dart';

void main() {
  testWidgets('LaporPadang app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LaporPadangApp());

    // Wait for splash screen animation
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // Verify that we're on the login screen
    expect(find.text('LaporPadang'), findsWidgets);
    expect(find.text('Masuk ke akun Anda'), findsOneWidget);
    
    // Verify login form elements exist
    expect(find.byType(TextFormField), findsWidgets);
    expect(find.text('Masuk'), findsWidgets);
  });

  testWidgets('Login screen has required elements', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LaporPadangApp());

    // Wait for splash screen
    await tester.pumpAndSettle(const Duration(seconds: 4));

    // Verify email and password fields exist
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    
    // Verify "Ingat Saya" checkbox exists
    expect(find.text('Ingat Saya'), findsOneWidget);
    
    // Verify "Lupa Password?" link exists
    expect(find.text('Lupa Password?'), findsOneWidget);
    
    // Verify "Daftar" link exists
    expect(find.text('Daftar'), findsOneWidget);
  });
}
