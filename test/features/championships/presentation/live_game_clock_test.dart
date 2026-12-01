import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/features/championships/presentation/widgets/championship_live_game.dart';

void main() {
  group('ChampionshipGameClock', () {
    test('remaining never becomes negative', () {
      final now = DateTime(2026, 11, 30, 12);
      const clock = ChampionshipGameClock(
        totalSeconds: 60,
        elapsedBefore: Duration(seconds: 90),
      );

      expect(clock.remaining(now), 0);
    });

    test('manual elapsed time is limited to the match duration', () {
      final notifier = ChampionshipGameClockNotifier(60);

      notifier.setElapsedSeconds(1000);

      expect(notifier.state.elapsedBefore, const Duration(seconds: 60));
      expect(notifier.state.remaining(DateTime.now()), 0);
      expect(notifier.state.running, isFalse);
    });

    test('finished clock cannot be resumed', () {
      final notifier = ChampionshipGameClockNotifier(60)
        ..setElapsedSeconds(60)
        ..play();

      expect(notifier.state.running, isFalse);
      expect(notifier.state.remaining(DateTime.now()), 0);
    });
  });
}
