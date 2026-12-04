import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/features/polls/domain/entities/poll_detail.dart';
import 'package:patotas_app/features/polls/presentation/widgets/admin_multi_vote_picker.dart';

void main() {
  testWidgets('preserva e altera várias opções com confirmação',
      (tester) async {
    List<String>? saved;
    const options = [
      PollOption(id: 'a', text: 'Que', sortOrder: 0, voteCount: 1),
      PollOption(id: 'b', text: 'Bebê', sortOrder: 1, voteCount: 1),
      PollOption(id: 'c', text: 'Outra', sortOrder: 2, voteCount: 0),
    ];
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: AdminMultiVotePicker(
      options: options,
      selectedIds: const ['a', 'b'],
      enabled: true,
      onSave: (value) => saved = value,
    ))));
    expect(find.text('Que, Bebê'), findsOneWidget);
    await tester.tap(find.text('Que, Bebê'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<CheckboxListTile>(
                find.widgetWithText(CheckboxListTile, 'Que'))
            .value,
        isTrue);
    expect(
        tester
            .widget<CheckboxListTile>(
                find.widgetWithText(CheckboxListTile, 'Bebê'))
            .value,
        isTrue);
    await tester.tap(find.text('Outra'));
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(saved, ['a', 'b', 'c']);
  });
}
