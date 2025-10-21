// This is a basic Flutter widget test for Campus Helper app.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_helper/main.dart';

void main() {
  testWidgets('Campus Helper app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CampusHelperApp());

    // Wait for the splash screen to render
    await tester.pump();

    // Verify that the Campus Helper app loads with splash screen
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
