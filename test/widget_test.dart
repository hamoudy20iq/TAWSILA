import 'package:flutter_test/flutter_test.dart';
import 'package:tawsila/main.dart';

void main() {
  testWidgets('TAWSILA app starts and shows the home screen', (tester) async {
    await tester.pumpWidget(const TawsilaApp());

    expect(find.text('توصيلة'), findsWidgets);
    expect(find.text('وين تريد تروح؟'), findsOneWidget);
  });
}
