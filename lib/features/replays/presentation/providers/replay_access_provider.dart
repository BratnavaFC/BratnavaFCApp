import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/account_store.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../group_settings/presentation/providers/group_settings_provider.dart';

final activeReplayGroupIdProvider = Provider.autoDispose<String>((ref) {
  final activePlayer = ref.watch(activePlayerProvider);
  final account = ref.watch(accountStoreProvider).activeAccount;
  return activePlayer?.groupId ?? account?.activeGroupId ?? '';
});

/// A API decide quais patotas possuem captura; o app apenas exibe a capacidade.
final activeGroupReplayCapabilityProvider =
    Provider.autoDispose<AsyncValue<bool>>((ref) {
  final groupId = ref.watch(activeReplayGroupIdProvider);
  if (groupId.isEmpty) return const AsyncData(false);
  // A API pode habilitar ou desabilitar câmeras com o app aberto.
  final refresh = Timer(const Duration(minutes: 1),
      () => ref.invalidate(groupSettingsProvider(groupId)));
  ref.onDispose(refresh.cancel);
  return ref.watch(groupSettingsProvider(groupId)).whenData(
        (settings) => settings.replayCaptureEnabled,
      );
});

final activeGroupReplayUiProvider = Provider.autoDispose<bool>((ref) {
  return ref.watch(activeGroupReplayCapabilityProvider).valueOrNull ?? false;
});
