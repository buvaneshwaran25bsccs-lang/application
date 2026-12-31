import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dinodig/main.dart';

void main() {
  testWidgets('DinoDig full flow: Welcome -> Register -> Home -> Tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DinoDigApp());

    // 1. Welcome Screen
    expect(find.text('DinoDig'), findsWidgets);
    expect(find.text('Start Adventure!'), findsOneWidget);

    await tester.tap(find.text('Start Adventure!'));
    await tester.pumpAndSettle();

    // 2. Login Screen -> Create Account
    expect(find.text('Welcome Back!'), findsOneWidget);
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    // 3. Register Screen
    expect(find.text('Create Explorer Account'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Leo');
    await tester.enterText(fields.at(1), 'leo@dinodig.app');
    await tester.enterText(fields.at(2), 'dino123');
    await tester.enterText(fields.at(3), 'dino123');

    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
    await tester.pumpAndSettle();

    // 4. Main App Home Screen & 5-tab Navigation
    expect(find.text('Explore DinoDig'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Dig'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Collection'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // 5. Navigate to Quiz tab and answer a question
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Dino Quiz'), findsOneWidget);

    // 6. Navigate to Collection tab
    await tester.tap(find.text('Collection'));
    await tester.pumpAndSettle();
    expect(find.text('My Fossil Collection'), findsOneWidget);

    // 7. Navigate to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Leo'), findsOneWidget);
  });
}
