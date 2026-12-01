import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/features/matches/domain/goal_time.dart';

void main() {
  test('registra o gol pelo horario inicial mais o tempo transcorrido', () {
    final start = DateTime(2026, 11, 30, 20, 30);

    final value = calculateGoalClockValue(start, 2 * 60);

    expect(value ~/ 60, 20);
    expect(value % 60, 32);
  });

  test('faz a virada de dia sem gerar horario invalido', () {
    final start = DateTime(2026, 11, 30, 23, 59);

    final value = calculateGoalClockValue(start, 2 * 60);

    expect(value ~/ 60, 0);
    expect(value % 60, 1);
  });
}
