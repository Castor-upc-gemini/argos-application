import 'package:argos_application/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ArgosApp renders Home screen with safety disclaimer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ArgosApp());
    await tester.pumpAndSettle();

    expect(find.text('ARGOS'), findsOneWidget);
    expect(find.text('Iniciar Modo en Vivo'), findsOneWidget);
    expect(
      find.text(
        'Herramienta de apoyo. No reemplaza a un profesional certificado.',
      ),
      findsOneWidget,
    );
  });
}
