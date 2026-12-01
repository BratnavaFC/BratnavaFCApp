import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/core/utils/date_utils.dart';

void main() {
  group('parseApiInstant', () {
    test('interpreta instante sem sufixo como UTC', () {
      final parsed = parseApiInstant('2026-11-30T18:45:12.000');

      expect(parsed.toUtc(), DateTime.utc(2026, 11, 30, 18, 45, 12));
    });

    test('respeita offset explicito', () {
      final parsed = parseApiInstant('2026-11-30T15:45:12-03:00');

      expect(parsed.toUtc(), DateTime.utc(2026, 11, 30, 18, 45, 12));
    });
  });

  test('parseApiDate continua preservando horario de partida', () {
    final parsed = parseApiDate('2026-11-30T20:30:00Z');

    expect(parsed.hour, 20);
    expect(parsed.minute, 30);
  });
}
