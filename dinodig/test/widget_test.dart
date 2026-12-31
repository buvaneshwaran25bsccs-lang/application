import 'package:flutter_test/flutter_test.dart';
import 'package:dinodig/main.dart';

void main() {
  testWidgets('DinoDig app shows welcome screen and enters home',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DinoDigApp());

    expect(find.text('DinoDig'), findsWidgets);
    expect(find.text('Start Adventure!'), findsOneWidget);

    await tester.tap(find.text('Start Adventure!'));
    await tester.pumpAndSettle();

    expect(find.text('Dig Sites'), findsOneWidget);
    expect(find.text('Start Digging!'), findsOneWidget);
  });
}
