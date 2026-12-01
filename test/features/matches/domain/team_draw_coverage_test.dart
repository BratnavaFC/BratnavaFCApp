import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/features/matches/domain/entities/match_models.dart';
import 'package:patotas_app/features/championships/domain/entities/championship_models.dart';

void main() {
  test('cobertura da opção de partida é preservada após edição local', () {
    final option = TeamGenOption.fromJson({
      'participantsEvaluated': 12,
      'participantsWithRoleRatings': 9,
      'participantsWithRoleHistory': 7,
    }).copyWith();
    expect(option.participantsEvaluated, 12);
    expect(option.participantsWithRoleRatings, 9);
    expect(option.participantsWithRoleHistory, 7);
  });

  test('cobertura do campeonato e resposta legada são interpretadas', () {
    final option = ChampionshipDrawOption.fromJson({
      'teams': <dynamic>[],
      'participantsEvaluated': 12,
      'participantsWithRoleRatings': 10,
      'participantsWithRoleHistory': 8,
    });
    expect(option.participantsEvaluated, 12);
    expect(option.participantsWithRoleRatings, 10);
    expect(option.participantsWithRoleHistory, 8);
    final legacy = ChampionshipDrawOption.fromJson({'teams': <dynamic>[]});
    expect(legacy.participantsEvaluated, isNull);
    final zero = ChampionshipDrawOption.fromJson({
      'teams': <dynamic>[],
      'participantsEvaluated': 0,
      'participantsWithRoleRatings': 0,
      'participantsWithRoleHistory': 0
    });
    expect(zero.participantsEvaluated, 0);
    expect(zero.participantsWithRoleRatings, 0);
  });
}
