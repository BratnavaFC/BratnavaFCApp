import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/core/theme/app_theme.dart';
import 'package:patotas_app/features/auth/domain/entities/account.dart';
import 'package:patotas_app/features/auth/presentation/providers/account_store.dart';
import 'package:patotas_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:patotas_app/features/group_settings/domain/entities/group_settings.dart';
import 'package:patotas_app/features/group_settings/presentation/providers/group_settings_provider.dart';
import 'package:patotas_app/features/groups/presentation/pages/groups_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AccountStore extends AccountStore {
  _AccountStore(super.prefs) {
    state = const AccountState(
        account: Account(
      userId: 'admin',
      name: 'Admin',
      email: 'admin@example.com',
      roles: ['Admin'],
      activeGroupId: 'group',
      groupAdminIds: ['group'],
    ));
  }
}

void main() {
  testWidgets('avaliações mostram os ícones configurados de cada função',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      Object data = [];
      if (request.path == '/api/Players/mine') {
        data = [
          {'playerId': 'me', 'groupId': 'group', 'groupName': 'Patota'}
        ];
      } else if (request.path == '/api/Groups/group') {
        data = {
          'id': 'group',
          'name': 'Patota',
          'adminIds': ['admin'],
          'players': [
            {'id': 'keeper', 'name': 'Goleiro', 'isGoalkeeper': true},
            {'id': 'field', 'name': 'Linha', 'isGoalkeeper': false},
          ],
        };
      }
      handler.resolve(
          Response(requestOptions: request, data: data, statusCode: 200));
    }));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        dioProvider.overrideWithValue(dio),
        accountStoreProvider.overrideWith((ref) => _AccountStore(prefs)),
        groupSettingsProvider.overrideWith((ref, id) => Future.value(
              const GroupSettings(
                  goalkeeperIcon: 'letter:GL', playerIcon: 'letter:LN'),
            )),
      ],
      child: MaterialApp(
          theme: AppTheme.light, home: const Scaffold(body: GroupsPage())),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Avaliações'));
    await tester.pumpAndSettle();

    expect(find.text('GL'), findsOneWidget);
    expect(find.text('LN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
