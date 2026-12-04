import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/features/payments/presentation/widgets/create_event_charge_sheet.dart';
import 'package:patotas_app/features/polls/domain/entities/poll_detail.dart';

void main() {
  testWidgets('confirma presença, acompanhantes e opção de não cobrar crianças',
      (tester) async {
    Map<String, dynamic>? sent;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: CreateEventChargeSheet(
      title: 'Janta',
      initialAmount: 20,
      players: const [
        EventChargePlayer(id: 'p1', name: 'Fulano', confirmed: true, guests: [
          PollGuest(id: 'g1', name: 'Adulto', isAdult: true),
          PollGuest(id: 'g2', name: 'Criança', isAdult: false),
        ]),
        EventChargePlayer(id: 'p2', name: 'Outro', confirmed: false, guests: [])
      ],
      onSubmit: (dto) async {
        sent = dto;
      },
    ))));
    expect(find.textContaining('1 pessoa + 2 acompanhante'), findsOneWidget);
    await tester.tap(find.text('Não cobrar crianças'));
    await tester.pump();
    expect(find.textContaining('1 pessoa + 1 acompanhante'), findsOneWidget);
    await tester.ensureVisible(find.text('Criar cobrança'));
    await tester.tap(find.text('Criar cobrança'));
    await tester.pump();
    expect(sent!['excludeChildren'], isTrue);
    final attendees = sent!['attendees'] as List;
    expect(attendees.length, 1);
    expect(attendees.first['includePlayer'], isTrue);
    expect(attendees.first['guestIds'], ['g1', 'g2']);
  });
}
