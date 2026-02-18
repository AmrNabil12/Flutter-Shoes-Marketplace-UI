import 'package:flutter_test/flutter_test.dart';

import 'package:shoes_marketplace/main.dart';

void main() {
  testWidgets('app boots successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const ShoesMarketplaceApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(ShoesMarketplaceApp), findsOneWidget);
  });
}
