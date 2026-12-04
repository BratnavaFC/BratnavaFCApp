import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:patotas_app/core/theme/app_theme.dart';
import 'package:patotas_app/features/replays/data/datasources/replays_remote_datasource.dart';
import 'package:patotas_app/features/replays/domain/entities/replay_clip.dart';
import 'package:patotas_app/features/replays/presentation/pages/replay_video_player_page.dart';
import 'package:patotas_app/features/replays/presentation/providers/replays_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class _FakeVideoPlatform extends VideoPlayerPlatform {
  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async => 1;
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(VideoEvent(
        eventType: VideoEventType.initialized,
        duration: const Duration(seconds: 19),
        size: const Size(1920, 1080),
      ));
  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox();
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Future<void> play(int playerId) async {}
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
}

class _FakeReplays extends ReplaysRemoteDataSource {
  _FakeReplays() : super(Dio());

  final calls = <String>[];

  @override
  Future<({bool isLiked, int likeCount})> toggleLike(
      String groupId, String clipId) async {
    calls.add('like:$groupId:$clipId');
    return (isLiked: true, likeCount: 1);
  }

  @override
  Future<bool> toggleFavorite(String groupId, String clipId) async {
    calls.add('favorite:$groupId:$clipId');
    return true;
  }
}

void main() {
  testWidgets('player fits a narrow screen and shows a visible back button',
      (tester) async {
    final oldPlatform = VideoPlayerPlatform.instance;
    VideoPlayerPlatform.instance = _FakeVideoPlatform();
    addTearDown(() => VideoPlayerPlatform.instance = oldPlatform);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const clip = ReplayClip(
      clipId: 'clip',
      matchId: 'match',
      matchDate: '',
      matchPlace: '',
      videoUrl: 'https://example.com/video.mp4',
      eventType: 'GolTimeA',
      isLiked: false,
      isFavorited: false,
      likeCount: 12345,
      createdAt: '',
    );
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        home: const ReplayVideoPlayerPage(
            clips: [clip], initialIndex: 0, groupId: 'group'),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    expect(find.text('Denunciar'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final back = tester.widget<IconButton>(find.descendant(
        of: find.byType(CircleIconButton), matching: find.byType(IconButton)));
    expect(back.style!.backgroundColor!.resolve({}), Colors.transparent);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('fullscreen social actions work and hide with the controls',
      (tester) async {
    final oldPlatform = VideoPlayerPlatform.instance;
    VideoPlayerPlatform.instance = _FakeVideoPlatform();
    addTearDown(() => VideoPlayerPlatform.instance = oldPlatform);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(640, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    MethodCall? shareCall;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      shareCall = call;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    final datasource = _FakeReplays();
    const clip = ReplayClip(
      clipId: 'clip',
      matchId: 'match',
      matchDate: '',
      matchPlace: '',
      videoUrl: 'https://example.com/video.mp4',
      eventType: 'GolTimeA',
      isLiked: false,
      isFavorited: false,
      likeCount: 0,
      createdAt: '',
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [replaysDsProvider.overrideWithValue(datasource)],
      child: const MaterialApp(
          home: ReplayVideoPlayerPage(
              clips: [clip], initialIndex: 0, groupId: 'group')),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byTooltip('Curtir'));
    await tester.pump();
    expect(datasource.calls, contains('like:group:clip'));
    expect(find.byTooltip('Descurtir'), findsOneWidget);
    await tester.tap(find.byTooltip('Favoritar'));
    await tester.pump();
    expect(datasource.calls, contains('favorite:group:clip'));
    expect(find.byTooltip('Remover dos favoritos'), findsOneWidget);
    await tester.tap(find.byTooltip('Compartilhar'));
    await tester.pump();
    expect(shareCall?.method, 'share');
    expect(
        (shareCall?.arguments as Map)['text'], contains('/public/clip/clip'));
    await tester.tapAt(const Offset(300, 50));
    await tester.pump();
    expect(find.byTooltip('Compartilhar'), findsNothing);
    await tester.tapAt(const Offset(300, 50));
    await tester.pump();
    expect(find.byTooltip('Compartilhar'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
