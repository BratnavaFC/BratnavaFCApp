import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/features/matches/data/datasources/match_remote_datasource.dart';
import 'package:patotas_app/features/matches/domain/entities/match_models.dart';
import 'package:patotas_app/features/matches/presentation/providers/match_provider.dart';

class _ReplayDataSource extends MatchRemoteDataSource {
  _ReplayDataSource() : super(Dio());
  Map<String, dynamic>? sent;
  bool oldServer = false;
  bool sentReplayOnly = false;

  @override
  Future<void> publishMatchEvent(
      String groupId, String matchId, Map<String, dynamic> eventData) async {
    sent = eventData;
  }

  @override
  Future<void> publishReplayOnly(
      String groupId, String matchId, Map<String, dynamic> eventData) async {
    if (oldServer) {
      final request = RequestOptions(path: '/events/replay-only');
      throw DioException(
          requestOptions: request,
          response: Response(requestOptions: request, statusCode: 404));
    }
    sentReplayOnly = true;
    sent = eventData;
  }

  @override
  Future<Map<String, dynamic>?> fetchHeader(
          String groupId, String matchId) async =>
      null;
}

class _TestNotifier extends MatchNotifier {
  _TestNotifier(MatchRemoteDataSource ds) : super(ds, 'group', true) {
    state = const MatchState(matchId: 'match');
  }
}

void main() {
  test(
      'publica o instante do clique, mesmo depois do tempo de seleção do autor',
      () async {
    final ds = _ReplayDataSource();
    final notifier = _TestNotifier(ds);
    addTearDown(notifier.dispose);
    final clicked = DateTime.utc(2026, 12, 4, 22, 10, 5);
    expect(await notifier.publishEvent('Gol', eventTime: clicked), isTrue);
    expect(ds.sent, {'type': 'Gol', 'eventTime': '2026-12-04T22:10:05.000Z'});
  });

  test('gol detalhado envia time e instante sem incrementar placar novamente',
      () async {
    final ds = _ReplayDataSource();
    final notifier = _TestNotifier(ds);
    addTearDown(notifier.dispose);
    expect(
        await notifier.publishEvent('GolTimeA',
            eventTime: DateTime.utc(2026, 12, 4, 22, 10, 5), replayOnly: true),
        isTrue);
    expect(ds.sentReplayOnly, isTrue);
    expect(ds.sent!['type'], 'GolTimeA');
  });

  test('servidor antigo recebe gol genérico sem duplicar o placar', () async {
    final ds = _ReplayDataSource()..oldServer = true;
    final notifier = _TestNotifier(ds);
    addTearDown(notifier.dispose);
    expect(
        await notifier.publishEvent('GolTimeB',
            eventTime: DateTime.utc(2026, 12, 4, 22, 10, 5), replayOnly: true),
        isTrue);
    expect(ds.sentReplayOnly, isFalse);
    expect(ds.sent!['type'], 'Gol');
    expect(ds.sent!['eventTime'], '2026-12-04T22:10:05.000Z');
  });
}
