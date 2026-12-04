import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/core/theme/app_theme.dart';
import 'package:patotas_app/features/dashboard/presentation/widgets/presence_response_buttons.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final dark in [false, true]) {
    testWidgets(
        'resposta selecionada fica evidente e pode ser alterada (dark: $dark)',
        (tester) async {
      var state = PresenceResponseState.pending;
      await tester.pumpWidget(MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
        home: Scaffold(
          body: StatefulBuilder(builder: (context, setState) {
            return PresenceResponseButtons(
              state: state,
              responding: false,
              onAccept: () =>
                  setState(() => state = PresenceResponseState.accepted),
              onDecline: () =>
                  setState(() => state = PresenceResponseState.declined),
            );
          }),
        ),
      ));

      expect(find.text('Confirme sua presença'), findsNothing);
      await tester.tap(find.text('Não vou'));
      await tester.pumpAndSettle();
      expect(find.text('Você informou que não vai'), findsNothing);
      expect(find.text('✓ Não vou'), findsOneWidget);
      expect(find.text('Vou'), findsOneWidget);

      await tester.tap(find.text('Vou'));
      await tester.pumpAndSettle();
      expect(find.text('Você confirmou presença'), findsNothing);
      expect(find.text('✓ Vou'), findsOneWidget);
      expect(find.text('Não vou'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('lista de espera permite sair sem confirmar novamente',
      (tester) async {
    var declined = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PresenceResponseButtons(
          state: PresenceResponseState.waiting,
          responding: false,
          onAccept: () => fail('Não deve confirmar enquanto está na fila'),
          onDecline: () => declined = true,
        ),
      ),
    ));
    expect(find.text('Na fila'), findsOneWidget);
    expect(
        tester
            .widget<OutlinedButton>(
                find.widgetWithText(OutlinedButton, 'Na fila'))
            .onPressed,
        isNull);
    await tester.tap(find.text('Sair da fila'));
    expect(declined, isTrue);
  });
}
