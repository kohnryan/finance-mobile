import 'package:flutter_test/flutter_test.dart';
import 'package:finance_mobile/main.dart';

void main() {
  testWidgets('Aplicativo FINANCE inicia corretamente',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FinanceApp());

    expect(find.text('FINANCE'), findsOneWidget);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
  });
}