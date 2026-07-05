// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:budgettracker/main.dart';

void main() {
  testWidgets('app shows login screen', (WidgetTester tester) async {
    initializeDatabaseFactory();
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('BudgetTracker'), findsOneWidget);
    expect(find.text('Gérez vos dépenses facilement'), findsOneWidget);
  });

  testWidgets('default credentials log in successfully', (WidgetTester tester) async {
    initializeDatabaseFactory();
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextField).at(0), 'admin');
    await tester.enterText(find.byType(TextField).at(1), 'admin123');
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));

    expect(find.text('Solde disponible'), findsOneWidget);
  });
}
