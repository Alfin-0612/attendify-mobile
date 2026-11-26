import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:attendify/views/login_page.dart';

void main() {
  testWidgets('Halaman login tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('Welcome!'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
