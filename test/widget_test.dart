import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/main.dart';
import 'package:firebase_core/firebase_core.dart';

void main() {
  // Setup mock Firebase before tests run.

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  testWidgets('Renders InventoryHomePage and finds title and FAB',
      (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const InventoryApp());

    // Let the stream builder receive data
    await tester.pump();

    // Verify that our app bar title is correct.
    expect(find.text('Inventory Home'), findsOneWidget);

    // Verify that the search field is present.
    expect(find.byType(TextField), findsOneWidget);

    // Verify that the FloatingActionButton with the add icon is present.
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
