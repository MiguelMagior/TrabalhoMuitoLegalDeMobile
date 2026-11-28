import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:si700a/main.dart';

void main() {
  testWidgets('passes a saved plan through execution, history and profile', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('LOGIN'), findsOneWidget);
    await tester.tap(find.text('ENTRAR'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inserir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Meu treino');
    await tester.enterText(find.byType(TextField).at(1), 'Corrida leve');
    await tester.enterText(find.byType(TextField).at(2), '10 min');
    await tester.ensureVisible(find.text('Salvar Treino'));
    await tester.tap(find.text('Salvar Treino'));
    await tester.pumpAndSettle();

    ScaffoldMessenger.of(tester.element(find.text('Salvar Treino')))
        .clearSnackBars();
    await tester.pumpAndSettle();
    final planSelector = find.byType(DropdownButton<String>);
    await tester.ensureVisible(planSelector);
    await tester.tap(planSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novo treino').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );

    await tester.tap(planSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meu treino').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
      'Corrida leve',
    );
    await tester.enterText(find.byType(TextField).at(2), '12 min');
    await tester.ensureVisible(find.text('Salvar Treino'));
    await tester.tap(find.text('Salvar Treino'));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.text('Salvar Treino')))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    expect(find.text('Meu treino'), findsOneWidget);
    await tester.tap(find.text('INICIAR'));
    await tester.pumpAndSettle();
    expect(find.text('Corrida leve'), findsOneWidget);
    expect(find.text('12 min'), findsOneWidget);
    await tester.tap(find.text('Pausar'));
    await tester.pumpAndSettle();
    expect(find.text('Retomar'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.ensureVisible(find.text('CONCLUIR'));
    await tester.tap(find.text('CONCLUIR'));
    await tester.pumpAndSettle();
    expect(find.text('TREINO REGISTRADO!'), findsOneWidget);

    await tester.tap(find.text('Registros'));
    await tester.pumpAndSettle();
    final history = find.byType(ListView);
    await tester.scrollUntilVisible(
      find.text('Meu treino'),
      180,
      scrollable: find.descendant(
        of: history,
        matching: find.byType(Scrollable),
      ),
    );
    final row = find
        .ancestor(
          of: find.text('Meu treino'),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Row &&
                widget.children.any((child) => child is Transform),
          ),
        )
        .first;
    final checkbox = find.descendant(of: row, matching: find.byType(Checkbox));
    expect(tester.widget<Checkbox>(checkbox).value, isTrue);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    await tester.tap(find.text('Registros'));
    await tester.pumpAndSettle();
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(checkbox).value, isFalse);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('4'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sair da Conta'));
    await tester.tap(find.text('Sair da Conta'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
  });
}
