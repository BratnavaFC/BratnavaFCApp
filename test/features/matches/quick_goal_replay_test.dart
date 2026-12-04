import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/core/theme/app_theme.dart';
import 'package:patotas_app/features/auth/domain/entities/account.dart';
import 'package:patotas_app/features/auth/presentation/providers/account_store.dart';
import 'package:patotas_app/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:patotas_app/features/group_settings/domain/entities/group_settings.dart';
import 'package:patotas_app/features/group_settings/presentation/providers/group_settings_provider.dart';
import 'package:patotas_app/features/matches/data/datasources/match_remote_datasource.dart';
import 'package:patotas_app/features/matches/domain/entities/match_models.dart';
import 'package:patotas_app/features/matches/presentation/pages/step4_jogo_page.dart';
import 'package:patotas_app/features/matches/presentation/providers/match_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AccountStore extends AccountStore {
  _AccountStore(super.prefs, String groupId) {
    state = AccountState(
        account: Account(
      userId: 'user',
      name: 'Admin',
      email: 'admin@example.com',
      roles: const ['Admin'],
      activeGroupId: groupId,
      groupAdminIds: [groupId],
    ));
  }
}

class _MatchNotifier extends MatchNotifier {
  _MatchNotifier(String groupId)
      : super(MatchRemoteDataSource(Dio()), groupId, true) {
    state =
        MatchState(matchId: 'match', groupId: groupId, step: MatchStep.playing);
  }

  final events = <(String, DateTime?, bool)>[];

  @override
  Future<bool> publishEvent(String eventType,
      {DateTime? eventTime, bool replayOnly = false}) async {
    events.add((eventType, eventTime, replayOnly));
    return true;
  }
}

void main() {
  Future<_MatchNotifier> openMatch(WidgetTester tester, String groupId,
      {bool replayCaptureEnabled = false,
      Future<GroupSettings>? pendingSettings}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final notifier = _MatchNotifier(groupId);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        accountStoreProvider
            .overrideWith((ref) => _AccountStore(prefs, groupId)),
        activePlayerProvider.overrideWith((ref) => null),
        matchNotifierProvider.overrideWith((ref) => notifier),
        groupSettingsProvider.overrideWith(
          (ref, id) =>
              pendingSettings ??
              Future.value(
                  GroupSettings(replayCaptureEnabled: replayCaptureEnabled)),
        ),
      ],
      child: MaterialApp(
          theme: AppTheme.light, home: const Scaffold(body: Step4JogoPage())),
    ));
    await tester.pump();
    return notifier;
  }

  testWidgets('aguarda a API antes de decidir como registrar o gol',
      (tester) async {
    final settings = Completer<GroupSettings>();
    final notifier =
        await openMatch(tester, 'patota', pendingSettings: settings.future);
    final goal = find.text('Gol Time A');
    await tester.ensureVisible(goal);
    await tester.tap(goal, warnIfMissed: false);
    await tester.pump();
    expect(notifier.events, isEmpty);
    expect(find.text('Verificando os recursos da patota...'), findsOneWidget);
    settings.complete(const GroupSettings(replayCaptureEnabled: true));
    await tester.pump();
    await tester.pump();
    await tester.tap(goal);
    await tester.pump();
    expect(notifier.events.single.$1, 'GolTimeA');
    await tester.pump(const Duration(milliseconds: 600));
  });

  test('interpreta a capacidade retornada pela API', () {
    expect(
        GroupSettings.fromJson({'replayCaptureEnabled': true})
            .replayCaptureEnabled,
        isTrue);
    expect(
        GroupSettings.fromJson({'replayCaptureEnabled': false})
            .replayCaptureEnabled,
        isFalse);
    expect(GroupSettings.fromJson({}).replayCaptureEnabled, isFalse);
  });

  for (final groupId in [
    'patota-com-cameras-1',
    'patota-com-cameras-2',
  ]) {
    testWidgets('gol rápido envia replay imediatamente para $groupId',
        (tester) async {
      final notifier =
          await openMatch(tester, groupId, replayCaptureEnabled: true);
      final goal = find.text('Gol Time A');
      await tester.ensureVisible(goal);
      await tester.tap(goal);
      await tester.pump();
      expect(notifier.events, hasLength(1));
      expect(notifier.events.single.$1, 'GolTimeA');
      expect(notifier.events.single.$2?.isUtc, isTrue);
      expect(notifier.events.single.$3, isFalse);
      expect(find.text('Autor do gol'), findsNothing);
      await tester.pump(const Duration(milliseconds: 600));
      final goalB = find.text('Gol Time B');
      await tester.ensureVisible(goalB);
      await tester.tap(goalB);
      await tester.pump();
      expect(notifier.events, hasLength(2));
      expect(notifier.events.last.$1, 'GolTimeB');
      expect(notifier.events.last.$2?.isUtc, isTrue);
      expect(notifier.events.last.$3, isFalse);
      await tester.pump(const Duration(milliseconds: 600));
    });
  }

  testWidgets('outras patotas continuam identificando o gol', (tester) async {
    final notifier = await openMatch(tester, 'outra-patota');
    final goal = find.text('Gol Time B');
    await tester.ensureVisible(goal);
    await tester.tap(goal);
    await tester.pumpAndSettle();
    expect(find.text('Gol do Time B'), findsOneWidget);
    expect(notifier.events, isEmpty);
  });
}
