import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('MercadoClick inicia correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const MercadoClickApp());

    expect(find.text('Mercado'), findsOneWidget);
    expect(find.text('Click'), findsOneWidget);
  });
}
