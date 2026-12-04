import 'package:flutter_test/flutter_test.dart';
import 'package:patotas_app/core/constants/replay_access.dart';
import 'package:patotas_app/features/shell/domain/shell_navigation_policy.dart';

void main() {
  test('identifica as duas patotas com câmeras pelo ID estável', () {
    const bratnava = '3f401edf-d309-4bae-97d8-28eae0da7a8a';
    expect(groupHasReplays(bratnava), isTrue);
    expect(groupHasReplays(bratnava.toUpperCase()), isTrue);
    expect(groupHasReplays('395f78ee-20ed-4e5d-a7a7-81ab76684946'), isTrue);
    expect(groupHasReplays('395F78EE-20ED-4E5D-A7A7-81AB76684946'), isTrue);
    expect(groupHasReplays('00000000-0000-0000-0000-000000000001'), isFalse);
    expect(groupHasReplays(null), isFalse);
  });

  test('menu Replays some fora da patota com câmeras', () {
    bool visible(bool canSeeReplays) => isShellMenuItemVisible(
        path: '/app/replays',
        isAdmin: true,
        canSeeStats: true,
        canSeeReplays: canSeeReplays);

    expect(visible(true), isTrue);
    expect(visible(false), isFalse);
  });
}
