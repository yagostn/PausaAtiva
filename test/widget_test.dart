import 'package:flutter_test/flutter_test.dart';
import 'package:pausa_ativa/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('abertura segue para as quatro abas com Timer pronto', (
    WidgetTester tester,
  ) async {
    final semantica = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PausaAtivaRoot(prefs: prefs));

    expect(find.text('PausaAtiva'), findsOneWidget);
    expect(find.text('Pausas da sua jornada'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));

    for (final rotulo in ['Timer', 'Alongar', 'Lembretes', 'Relatório']) {
      expect(find.bySemanticsLabel(RegExp(rotulo)), findsWidgets);
    }
    expect(find.text('Pronto para iniciar'), findsOneWidget);

    await tester.tap(find.text('Alongar').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Pronto para iniciar'), findsNothing);
    semantica.dispose();
  });
}
