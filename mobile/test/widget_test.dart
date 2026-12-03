import 'package:flutter_test/flutter_test.dart';
import 'package:gorivoba/main.dart';

void main() {
  testWidgets('app skeleton starts', (tester) async {
    await tester.pumpWidget(const GorivoBAApp());
    expect(find.text('GorivoBA'), findsOneWidget);
  });
}
