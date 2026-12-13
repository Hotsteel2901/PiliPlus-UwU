import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:PiliPlus/common/prism/controls.dart';
import 'package:PiliPlus/common/prism/destinations.dart';
import 'package:PiliPlus/common/prism/navigation.dart';
import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:PiliPlus/common/prism/video_motion.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_h.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_v.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/models_new/history/data.dart';
import 'package:PiliPlus/models_new/history/history.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:PiliPlus/models_new/member/season_web/archive.dart';
import 'package:PiliPlus/pages/history/controller.dart';
import 'package:PiliPlus/pages/history/view.dart';
import 'package:PiliPlus/pages/history/widgets/item.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

/// Offline fixtures, not real users, Bilibili data or playback samples.
const _titles = [
  '漫游雪山，寻找日落时分的那一抹粉色',
  '凌晨四点的城市，原来这么安静',
  '一段没有旁白的海边旅行',
  '去山里听一场夏天的雨',
  '把傍晚的霞光装进口袋',
  '纪录短片｜下一站，旷野',
];
String _url(int index) => 'https://fixture.invalid/cover$index.png';

Map<String, dynamic> _data(int index) => {
  'id': 170001,
  'aid': 170001,
  'bvid': 'BV17x411w7KC',
  'cid': 279786,
  'goto': 'av',
  'title': _titles[index],
  'pic': _url(index),
  'duration': 240 + 53 * index,
  'pubdate': 1702000000 + index * 100000,
  'owner': {'mid': 12, 'name': '沿途放映室'},
  'stat': {'view': 46730 + 11121 * index, 'danmaku': 240 + 47 * index},
};

/// Draw local covers with the same Flutter engine used for the capture. The
/// actual production cache, decoder, card layout and navigation handle them.
Future<Uint8List> _poster(int index) async {
  const palettes = [
    [0xff5f7dc6, 0xfff4af99, 0xff333962],
    [0xff15185b, 0xff6dafe3, 0xff102141],
    [0xff0c7b97, 0xffffe1b0, 0xff04495a],
    [0xff6c947a, 0xffe2d8a1, 0xff154d48],
    [0xffab5779, 0xffffce84, 0xff43285a],
    [0xff363b88, 0xfff9ad78, 0xff1e2145],
  ];
  final colors = palettes[index].map(Color.new).toList();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const size = Size(800, 500);
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(120, 400),
        colors.take(2).toList(),
      ),
  );
  final x = index.isEven ? 546.0 : 255.0;
  canvas.drawCircle(
    Offset(x, 172),
    72,
    Paint()..color = const Color(0xffffecce),
  );
  for (var i = 0; i < 4; i++) {
    final path = Path()..moveTo(0, 500);
    for (var k = 0; k <= 20; k++) {
      final dx = k * 40.0;
      final peak = math.sin((k + index + i) * .53) * 58;
      path.lineTo(dx, 230 + i * 57 + peak + math.sin(k * 2.4 + i * index) * 24);
    }
    path
      ..lineTo(800, 500)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = Color.lerp(colors[1], colors[2], .33 + .215 * i)!,
    );
  }
  if (index.isOdd) {
    for (var i = 0; i < 36; i++) {
      final y = 216 + math.sin(i * 3.92) * 86 + (i % 3) * 26;
      canvas.drawRect(
        Rect.fromLTWH(i * 24.0, y, 25, 470 - y),
        Paint()..color = colors[2],
      );
      for (var j = 0; j < 9; j++) {
        if ((j + i * 5) % 3 != 0) continue;
        canvas.drawRect(
          Rect.fromLTWH(i * 24 + 4, y + 10 + j * 14, 7, 5),
          Paint()..color = const Color(0xfffdcf86),
        );
      }
    }
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(800, 500);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

class _Feed extends StatelessWidget {
  _Feed({required this.scroll});
  final ScrollController scroll;
  final vertical = List.generate(
    4,
    (i) => RcmdVideoItemModel.fromJson(_data(i)),
  );
  final horizontal = List.generate(
    2,
    (i) => SeasonArchive.fromJson(_data(i + 4))
      ..cid = 279786
      ..owner.name = '沿途放映室',
  );

  @override
  Widget build(BuildContext context) => PiliPageSurface(
    child: Column(
      children: [
        PiliAppBar(
          title: const Text('推荐'),
          leading: const Icon(Icons.play_circle_fill_rounded),
          actions: [
            PiliIconButton(
              onPressed: () {},
              icon: const Icon(Icons.search_rounded),
              tooltip: '搜索',
            ),
            PiliIconButton(
              onPressed: () {},
              icon: const Icon(Icons.history_rounded),
              tooltip: '历史记录',
            ),
          ],
        ),
        Expanded(
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              for (var row = 0; row < 2; row++)
                SizedBox(
                  height: 224,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var column = 0; column < 2; column++)
                        Expanded(
                          child: VideoCardV(
                            key: ValueKey('v$row$column'),
                            videoItem: vertical[2 * row + column],
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              for (final (i, item) in horizontal.indexed)
                SizedBox(
                  height: 102,
                  child: VideoCardH(key: ValueKey('h$i'), videoItem: item),
                ),
              const SizedBox(height: 400),
            ],
          ),
        ),
        PiliNavigation(
          floating: true,
          compact: false,
          selectedIndex: 0,
          onSelected: (_) {},
          destinations: const [
            (label: '首页', icon: Icon(Icons.home_rounded)),
            (label: '动态', icon: Icon(Icons.bolt_rounded)),
            (label: '分区', icon: Icon(Icons.grid_view_rounded)),
            (label: '我的', icon: Icon(Icons.person_outline_rounded)),
          ],
        ),
      ],
    ),
  );
}

class _Playback extends StatelessWidget {
  const _Playback({required this.frame, required this.flight});
  final Future<void> frame;
  final VideoFlight? flight;
  @override
  Widget build(BuildContext context) {
    final source = flight;
    return PiliPageSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              key: source?.target,
              fit: StackFit.expand,
              children: [
                if (source != null)
                  RawImage(image: source.image, fit: BoxFit.cover)
                else
                  const ColoredBox(color: Color(0xff213650)),
                const Center(
                  child: Icon(
                    Icons.play_circle_filled,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                if (source != null)
                  PlayerPoster(flight: source, firstFrame: frame),
              ],
            ),
          ),
          const SizedBox(height: 10),
          PiliListTile(
            title: Text(
              Get.arguments['title'] as String,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('沿途放映室  ·  4.6 万次播放'),
          ),
          const Padding(padding: EdgeInsets.all(16), child: Text('相关推荐')),
          const PiliListTile(
            leading: Icon(Icons.play_circle_outline_rounded),
            title: Text('慢慢走过海岸线'),
          ),
        ],
      ),
    );
  }
}

Future<void> _waitForPosters(WidgetTester tester) async {
  final images = find.descendant(
    of: find.byType(VideoArtwork),
    matching: find.byType(RawImage),
  );
  for (var i = 0; i < 30; i++) {
    if (tester
            .widgetList<RawImage>(images)
            .where(
              (e) =>
                  e.image != null &&
                  (e.image!.width / e.image!.height - 1.6).abs() < .02,
            )
            .length >=
        6) {
      return;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 35));
  }
  fail('The fixture covers must be decoded before pressing a real card.');
}

/// Only the two remote requests are replaced; the actual page, state machine,
/// selection, progress conversion, card tap and route registration run as-is.
class _HistorySource extends HistoryController {
  _HistorySource() : super(null);

  @override
  Future<void> historyStatus() async {}

  @override
  Future<LoadingState<HistoryData>> customGetData() async => Success(
    HistoryData(
      list: [
        if (page == 1)
          for (var i = 0; i < _titles.length; i++)
            HistoryItemModel(
              title: _titles[i],
              authorName: '沿途放映室',
              authorMid: 12,
              viewAt: 1702000000 + i * 100000,
              duration: 240 + 53 * i,
              progress: i == 0 ? -1 : i * 27,
              videos: 1,
              cover: _url(i),
              kid: i,
              history: History(
                oid: 170001,
                bvid: 'BV17x411w7KC',
                cid: 279786,
                business: 'archive',
              ),
            ),
      ],
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late DefaultCacheManager cache;
  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('pili-prism-covers');
    Hive.init(temp.path);
    GStorage.setting = await Hive.openBox('settings');
    GStorage.localCache = await Hive.openBox('cache');
    final posters = {
      for (var i = 0; i < _titles.length; i++)
        ImageUtils.thumbnailUrl(_url(i)): await _poster(i),
    };
    cache = await DefaultCacheManager.init(
      cacheDirectoryProvider: () async => temp,
      httpClientFactory: () => MockClient((request) async {
        final bytes = posters[request.url.toString()];
        if (bytes == null) {
          throw StateError('Unexpected fixture: ${request.url}');
        }
        return http.Response.bytes(
          bytes,
          200,
          headers: {'content-type': 'image/png'},
        );
      }),
    );
    // Cache using the same request path as production. Populate it outside
    // FakeAsync: Hive must be able to finish all file metadata writes.
    for (final url in posters.keys) {
      await cache.getSingleFile(url);
      expect(await cache.getFileFromCache(url), isNotNull);
    }
  });
  tearDownAll(() async {
    await cache.dispose();
    await Hive.close();
    await temp.delete(recursive: true);
  });

  testWidgets('real history: long select, guarded back, poster and resume', (
    tester,
  ) async {
    await loadFonts(tester);
    // HistoryBaseController creates an anonymous account. Stub its device
    // cookie endpoint before creating the controller. No API call leaves here.
    Request();
    final requests = <String>[];
    final offline = dio.InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options.uri.path);
        handler.resolve(
          dio.Response<Map<String, Object>>(
            requestOptions: options,
            statusCode: 200,
            data: const {
              'code': 0,
              'data': {'b_3': 'fixture3', 'b_4': 'fixture4'},
            },
          ),
        );
      },
    );
    Request.dio.interceptors.insert(0, offline);
    addTearDown(() => Request.dio.interceptors.remove(offline));
    final source = _HistorySource();
    final frame = Completer<void>();
    VideoFlight? flight;
    int? progress;
    await mount(
      tester,
      const PiliPageSurface(child: Text('library')),
      pages: [
        GetPage(
          name: '/history',
          binding: BindingsBuilder(() {
            Get.put<HistoryController>(source, tag: 'all');
          }),
          page: () => const HistoryPage(),
        ),
        GetPage(
          name: '/videoV',
          page: () {
            progress = Get.arguments['progress'] as int?;
            flight = Get.arguments[VideoFlight.argument] as VideoFlight?;
            return _Playback(flight: flight, frame: frame.future);
          },
        ),
      ],
    );
    Get.toNamed('/history');
    await tester.pumpAndSettle();
    await _waitForPosters(tester);
    await tester.pumpAndSettle();
    expect(requests, ['/x/frontend/finger/spi']);
    expect(find.byType(HistoryItem), findsNWidgets(6));
    await capture(tester, 'history');
    final art = find.descendant(
      of: find.byType(HistoryItem).at(2),
      matching: find.byType(VideoArtwork),
    );
    final before = tester.getRect(art);
    await tester.longPress(art);
    await tester.pumpAndSettle();
    expect(source.checkedCount, 1);
    expect(source.enableMultiSelect.value, true);
    await capture(tester, 'history-select');
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'updateBackGestureProgress', progress: .66);
    await backEvent(tester, 'cancelBackGesture');
    await tester.pumpAndSettle();
    expect(source.checkedCount, 1);
    await backEvent(tester, 'startBackGesture');
    await backEvent(tester, 'commitBackGesture');
    await tester.pumpAndSettle();
    expect(source.checkedCount, 0);
    expect(source.enableMultiSelect.value, false);
    expect(Get.currentRoute, '/history');
    await tester.tap(art);
    await tester.pumpAndSettle();
    expect(flight, isNotNull);
    expect(flight!.start.center.dx, closeTo(before.center.dx, 1));
    expect(progress, 54000);
    frame.complete();
    await tester.pumpAndSettle();
    await backEvent(tester, 'startBackGesture', edge: 1);
    await backEvent(
      tester,
      'updateBackGestureProgress',
      progress: .42,
      edge: 1,
    );
    await backEvent(tester, 'commitBackGesture', edge: 1);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, '/history');
    expect(tester.getRect(art), before);
    await closeApp(tester);
  });

  for (final entry in ['v01', 'h0']) {
    testWidgets(
      'real $entry card uses exact duplicate-video source and restores scroll',
      (tester) async {
        await loadFonts(tester);
        final frame = Completer<void>();
        final scroll = ScrollController();
        VideoFlight? flight;
        String? title;
        final feed = _Feed(scroll: scroll);
        final brightness = entry == 'v01' ? Brightness.light : Brightness.dark;
        await mount(
          tester,
          feed,
          brightness: brightness,
          pages: [
            GetPage(
              name: '/videoV',
              page: () {
                flight = Get.arguments[VideoFlight.argument] as VideoFlight?;
                title = Get.arguments['title'] as String?;
                return _Playback(flight: flight, frame: frame.future);
              },
            ),
          ],
        );
        await _waitForPosters(tester);
        await tester.pumpAndSettle();
        if (entry == 'h0') {
          scroll.jumpTo(108);
          await tester.pumpAndSettle();
        }
        final position = scroll.offset;
        final card = find.byKey(ValueKey(entry));
        final art = find.descendant(
          of: card,
          matching: find.byType(VideoArtwork),
        );
        final bounds = tester.getRect(art);
        await capture(tester, '$entry-01-feed');
        final touch = await tester.startGesture(bounds.center);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 55));
        final compressed = tester.getRect(art);
        expect(compressed.width, lessThan(bounds.width));
        await capture(tester, '$entry-02-pressed');
        await touch.up();
        await tester.pump();
        expect(flight, isNotNull);
        expect(flight!.start.center.dx, closeTo(compressed.center.dx, 1.5));
        expect(title, _titles[entry == 'v01' ? 1 : 4]);
        await tester.pump(const Duration(milliseconds: 50));
        await capture(tester, '$entry-03-open');
        await tester.pumpAndSettle();
        expect(find.byType(PlayerPoster), findsOneWidget);
        expect(flight!.target.currentContext, isNotNull);
        await capture(tester, '$entry-04-poster');
        frame.complete();
        await tester.pumpAndSettle();
        await capture(tester, '$entry-05-frame');
        expect(await backEvent(tester, 'startBackGesture'), true);
        await backEvent(tester, 'updateBackGestureProgress', progress: .54);
        await capture(tester, '$entry-06-cancel-mid');
        await backEvent(tester, 'cancelBackGesture');
        await tester.pumpAndSettle();
        expect(find.byType(_Playback), findsOneWidget);
        await capture(tester, '$entry-07-cancel-end');
        expect(await backEvent(tester, 'startBackGesture', edge: 1), true);
        await backEvent(
          tester,
          'updateBackGestureProgress',
          progress: .72,
          edge: 1,
        );
        await capture(tester, '$entry-08-commit-mid');
        await backEvent(tester, 'commitBackGesture');
        await tester.pumpAndSettle();
        expect(find.byType(_Playback), findsNothing);
        expect(scroll.offset, position);
        expect(tester.getRect(art), bounds);
        await capture(tester, '$entry-09-return');
        await closeApp(tester);
        scroll.dispose();
      },
    );
  }

  testWidgets('only the innermost forwarded card moves, even on a quick back', (
    tester,
  ) async {
    var outerTaps = 0;
    late VideoFlight source;
    await mount(
      tester,
      Center(
        child: VideoPress(
          identity: 'dynamic',
          onTap: () => outerTaps++,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: VideoPress(
              identity: 'forward',
              onTap: () {
                source = VideoFlight.take()!;
                PiliRoute.open(
                  () => PiliPageSurface(
                    child: SizedBox.expand(
                      key: source.target,
                      child: const Text('forwarded playback'),
                    ),
                  ),
                  routeName: '/videoV',
                  arguments: {VideoFlight.argument: source},
                );
              },
              child: const VideoArtwork(
                identity: 'forward',
                child: SizedBox(
                  width: 200,
                  height: 125,
                  child: ColoredBox(color: Colors.blue),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final art = find.byType(VideoArtwork);
    final before = tester.getRect(art);
    final gesture = await tester.startGesture(before.center);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 55));
    final animations = tester.widgetList<ScaleTransition>(
      find.descendant(
        of: find.byType(VideoPress).first,
        matching: find.byType(ScaleTransition),
      ),
    );
    expect(animations.first.scale.value, 1);
    expect(animations.last.scale.value, lessThan(1));
    final compressed = tester.getRect(art);
    await gesture.up();
    await tester.pump();
    expect(outerTaps, 0);
    expect(source.start, compressed);
    await tester.pump(const Duration(milliseconds: 45));
    expect(find.byType(VideoPageTransition), findsOneWidget);
    // Legacy hardware back during the opening spring.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(VideoPageTransition), findsNothing);
    expect(tester.getRect(art), before);
    expect(outerTaps, 0);
    await closeApp(tester);
  });

  testWidgets(
    'release is velocity-preserving, cancelled drags never navigate',
    (tester) async {
      var count = 0;
      await mount(
        tester,
        Center(
          child: VideoPress(
            identity: 1,
            onTap: () => count++,
            child: const SizedBox(width: 200, height: 140),
          ),
        ),
      );
      final tile = find.byType(VideoPress);
      final animation =
          tester
                  .widget<ScaleTransition>(
                    find.descendant(
                      of: tile,
                      matching: find.byType(ScaleTransition),
                    ),
                  )
                  .scale
              as AnimationController;
      final down = await tester.startGesture(tester.getCenter(tile));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 36));
      final value = animation.value;
      final velocity = animation.velocity;
      expect(value, lessThan(1));
      await down.cancel();
      expect(animation.value, closeTo(value, .0001));
      await tester.pump();
      expect(animation.velocity, closeTo(velocity, .02));
      await tester.pump(const Duration(milliseconds: 30));
      final current = animation.value;
      final again = await tester.startGesture(tester.getCenter(tile));
      expect(animation.value, closeTo(current, .0001));
      await tester.pump(const Duration(milliseconds: 25));
      await again.moveBy(const Offset(130, 0));
      await again.up();
      await tester.pumpAndSettle();
      expect(count, 0);
      expect(animation.value, 1);
      await closeApp(tester);
    },
  );

  testWidgets(
    'same-card CID lookup superseded, stale artwork falls back, no duplicate push',
    (tester) async {
      final lookups = [Completer<void>(), Completer<void>()];
      final identity = ValueNotifier(0);
      var activated = 0;
      var pushes = 0;
      VideoFlight? flight;
      await mount(
        tester,
        ValueListenableBuilder(
          valueListenable: identity,
          builder: (_, value, _) => Center(
            child: VideoPress(
              identity: value,
              onTap: () async {
                final request = activated++;
                await lookups[request].future;
                if (VideoFlight.superseded) return;
                flight = VideoFlight.take();
                pushes++;
                PiliRoute.open(
                  () => _Playback(flight: flight, frame: Future.value()),
                  routeName: '/videoV',
                  arguments: {VideoFlight.argument: flight, 'title': 'test'},
                );
              },
              child: VideoArtwork(
                identity: value,
                child: const SizedBox(
                  width: 200,
                  height: 110,
                  child: ColoredBox(color: Colors.teal),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(VideoPress));
      await tester.tap(find.byType(VideoPress));
      lookups[1].complete();
      await tester.pumpAndSettle();
      lookups[0].complete();
      await tester.pump();
      expect(pushes, 1);
      expect(flight, isNotNull);
      identity.value = 7;
      await tester.pump();
      expect(
        flight!.currentSource(
          Get.key.currentState!.overlay!.context.findRenderObject(),
          const Size(412, 864),
        ),
        isNull,
      );
      Get.back();
      await tester.pumpAndSettle();
      expect(find.byType(VideoPress), findsOneWidget);
      await closeApp(tester);
      identity.dispose();
    },
  );

  testWidgets('reduced motion and non-card deep links never capture', (
    tester,
  ) async {
    VideoFlight? source;
    var count = 0;
    await mount(
      tester,
      Center(
        child: VideoPress(
          identity: 1,
          onTap: () {
            source = VideoFlight.take();
            count++;
          },
          child: const SizedBox(width: 200, height: 110),
        ),
      ),
      reduce: true,
    );
    final art = find.byType(VideoPress);
    final touch = await tester.startGesture(tester.getCenter(art));
    await tester.pump(const Duration(milliseconds: 70));
    final scale = tester
        .widget<ScaleTransition>(
          find.descendant(of: art, matching: find.byType(ScaleTransition)),
        )
        .scale;
    expect(scale.value, 1);
    await touch.up();
    expect(count, 1);
    expect(source, isNull);
    expect(VideoFlight.take(), isNull);
    await closeApp(tester);
  });
  testWidgets(
    'two independent CID requests on one route only honor the latest tap',
    (tester) async {
      final lookup = [Completer<void>(), Completer<void>()];
      final activated = <int>[];
      await mount(
        tester,
        Center(
          child: Row(
            children: [
              for (var index = 0; index < 2; index++)
                VideoPress(
                  identity: index,
                  onTap: () async {
                    await lookup[index].future;
                    if (VideoFlight.superseded) return;
                    activated.add(index);
                    expect(
                      VideoFlight.take(),
                      isNull,
                      reason: 'A label must not be stretched as artwork.',
                    );
                  },
                  child: SizedBox.square(
                    dimension: 80,
                    child: Text('item $index'),
                  ),
                ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('item 0'));
      await tester.tap(find.text('item 1'));
      lookup[1].complete();
      await tester.pump();
      lookup[0].complete();
      await tester.pump();
      expect(activated, [1]);
      await closeApp(tester);
    },
  );

  testWidgets(
    'landscape player, source removed, failure and PiP reparent do not flash the old poster',
    (tester) async {
      final present = ValueNotifier(true);
      final reparent = ValueNotifier(0);
      final frame = Completer<void>();
      VideoFlight? flight;
      await mount(
        tester,
        ValueListenableBuilder(
          valueListenable: present,
          builder: (_, exists, _) => Center(
            child: exists
                ? VideoPress(
                    identity: 1,
                    onTap: () {
                      final source = VideoFlight.take()!;
                      flight = source;
                      PiliRoute.open(
                        () => ValueListenableBuilder(
                          valueListenable: reparent,
                          builder: (_, revision, _) => PiliPageSurface(
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 480,
                                  height: 270,
                                  child: Stack(
                                    key: source.target,
                                    fit: StackFit.expand,
                                    children: [
                                      const ColoredBox(color: Colors.green),
                                      PlayerPoster(
                                        key: ValueKey(revision),
                                        flight: source,
                                        firstFrame: frame.future,
                                      ),
                                      const Center(child: Text('retry')),
                                    ],
                                  ),
                                ),
                                const Expanded(child: Text('details')),
                              ],
                            ),
                          ),
                        ),
                        routeName: '/videoV',
                        arguments: {VideoFlight.argument: source},
                      );
                    },
                    child: const VideoArtwork(
                      identity: 1,
                      child: SizedBox(
                        width: 200,
                        height: 130,
                        child: ColoredBox(color: Colors.blue),
                      ),
                    ),
                  )
                : const Text('empty'),
          ),
        ),
        size: const Size(844, 390),
      );
      await tester.tap(find.byType(VideoPress));
      await tester.pumpAndSettle();
      expect(flight!.target.currentContext, isNotNull);
      expect(find.text('retry'), findsOneWidget);
      frame.completeError(StateError('offline fixture'));
      await tester.pumpAndSettle();
      final opacity = find.descendant(
        of: find.byType(PlayerPoster),
        matching: find.byType(AnimatedOpacity),
      );
      expect(tester.widget<AnimatedOpacity>(opacity).opacity, 0);
      reparent.value++;
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedOpacity>(opacity).opacity, 0);
      present.value = false;
      await tester.pump();
      expect(await backEvent(tester, 'startBackGesture'), true);
      await backEvent(tester, 'updateBackGestureProgress', progress: .64);
      expect(find.text('empty'), findsOneWidget);
      await backEvent(tester, 'cancelBackGesture');
      await tester.pumpAndSettle();
      expect(find.text('details'), findsOneWidget);
      await backEvent(tester, 'startBackGesture', edge: 1);
      await backEvent(
        tester,
        'updateBackGestureProgress',
        progress: .78,
        edge: 1,
      );
      await backEvent(tester, 'commitBackGesture', edge: 1);
      await tester.pumpAndSettle();
      expect(find.text('empty'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await closeApp(tester);
      present.dispose();
      reparent.dispose();
    },
  );

  testWidgets(
    'a reused controller waits for the next source and tears down its listener',
    (tester) async {
      final output = StreamController<int>.broadcast();
      final first = Future<void>.value();
      var decoded = false;
      await mount(
        tester,
        Center(
          child: VideoPress(
            identity: 'second source',
            onTap: () {
              final source = VideoFlight.take()!;
              PiliRoute.open(
                () => PiliPageSurface(
                  child: Stack(
                    key: source.target,
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: Colors.green),
                      PlayerPoster(
                        flight: source,
                        firstFrame: first,
                        hasVideoOutput: () => decoded,
                        outputChanges: output.stream,
                      ),
                    ],
                  ),
                ),
                arguments: {VideoFlight.argument: source},
              );
            },
            child: const VideoArtwork(
              identity: 1,
              child: SizedBox(
                width: 200,
                height: 100,
                child: ColoredBox(color: Colors.blue),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(VideoPress));
      await tester.pumpAndSettle();
      final poster = find.descendant(
        of: find.byType(PlayerPoster),
        matching: find.byType(AnimatedOpacity),
      );
      expect(output.hasListener, true);
      output.add(0);
      await tester.pump();
      expect(tester.widget<AnimatedOpacity>(poster).opacity, 1);
      decoded = true;
      output.add(1);
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedOpacity>(poster).opacity, 0);
      expect(output.hasListener, false);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      decoded = false;
      await tester.tap(find.byType(VideoPress));
      await tester.pumpAndSettle();
      expect(output.hasListener, true);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(output.hasListener, false);
      await output.close();
      await closeApp(tester);
    },
  );

  // Optional frame-by-frame evidence. These are Flutter widget frames pumped
  // on a virtual 60 Hz clock; the video is not real-time performance evidence.
  for (final entry in ['v01', 'h0']) {
    testWidgets('sampled full motion path with interrupted return ($entry)', (
      tester,
    ) async {
      await loadFonts(tester);
      final scroll = ScrollController();
      final firstFrame = Completer<void>();
      VideoFlight? flight;
      await mount(
        tester,
        _Feed(scroll: scroll),
        brightness: entry == 'v01' ? Brightness.light : Brightness.dark,
        pages: [
          GetPage(
            name: '/videoV',
            page: () {
              flight = Get.arguments[VideoFlight.argument] as VideoFlight?;
              return _Playback(flight: flight, frame: firstFrame.future);
            },
          ),
        ],
      );
      await _waitForPosters(tester);
      await tester.pumpAndSettle();
      if (entry == 'h0') {
        scroll.jumpTo(108);
        await tester.pumpAndSettle();
      }
      final start = scroll.offset;
      final art = find.descendant(
        of: find.byKey(ValueKey(entry)),
        matching: find.byType(VideoArtwork),
      );
      final origin = tester.getRect(art);
      final sequence = Platform.environment['PILI_SEQUENCE'];
      var total = 0;
      final micros = <int>[];
      Future<void> tick([int count = 1]) async {
        for (var i = 0; i < count; i++) {
          final wall = Stopwatch()..start();
          await tester.pump(const Duration(microseconds: 16667));
          micros.add(wall.elapsedMicroseconds);
          if (sequence != null) {
            await capture(
              tester,
              'motion-$entry-${total.toString().padLeft(4, '0')}',
              directoryOverride: sequence,
              pixelRatio: 1,
            );
          }
          total++;
        }
      }

      await tick(12);
      final tap = await tester.startGesture(origin.center);
      await tick(7);
      expect(tester.getRect(art).width, lessThan(origin.width));
      await tap.up();
      await tick(32);
      expect(flight, isNotNull);
      expect(find.byType(_Playback), findsOneWidget);
      firstFrame.complete();
      await tick(19);
      final route = ModalRoute.of(tester.element(find.byType(_Playback)))!;
      expect(route.animation!.isCompleted, true);
      expect(await backEvent(tester, 'startBackGesture'), true);
      for (var i = 1; i <= 22; i++) {
        final t = .58 * Curves.easeInOut.transform(i / 22);
        await backEvent(tester, 'updateBackGestureProgress', progress: t);
        expect(route.animation!.value, closeTo(1 - t, .002));
        await tick();
      }
      await backEvent(tester, 'cancelBackGesture');
      await tick(28);
      expect(route.animation!.isCompleted, true);
      expect(await backEvent(tester, 'startBackGesture', edge: 1), true);
      for (var i = 1; i <= 23; i++) {
        await backEvent(
          tester,
          'updateBackGestureProgress',
          progress: .72 * Curves.easeInOut.transform(i / 23),
          edge: 1,
        );
        await tick();
      }
      await backEvent(tester, 'commitBackGesture', edge: 1);
      await tick(37);
      expect(total, 180);
      expect(find.byType(_Playback), findsNothing);
      expect(scroll.offset, start);
      expect(tester.getRect(art), origin);
      if (sequence != null) {
        await tester.runAsync(
          () => File('$sequence/$entry-host-pump-us.csv').writeAsString(
            [
              'frame,host_widget_pump_us',
              for (final (i, t) in micros.indexed) '$i,$t',
              '',
            ].join('\n'),
          ),
        );
      }
      await closeApp(tester);
      scroll.dispose();
    });
  }
}
