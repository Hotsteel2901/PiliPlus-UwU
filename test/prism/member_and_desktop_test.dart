import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'harness.dart';

import 'package:PiliPlus/common/prism/controls.dart';
import 'package:PiliPlus/common/prism/destinations.dart';
import 'package:PiliPlus/common/prism/panels.dart';
import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:PiliPlus/common/widgets/dynamic_sliver_app_bar/dynamic_sliver_app_bar.dart';
import 'package:PiliPlus/common/widgets/modal_bottom_sheet_layout.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/models/model_owner.dart';
import 'package:PiliPlus/models/user/info.dart' hide LevelInfo;
import 'package:PiliPlus/models_new/member_card_info/card.dart' as member_card;
import 'package:PiliPlus/models_new/member_card_info/data.dart';
import 'package:PiliPlus/models_new/video/video_detail/data.dart';
import 'package:PiliPlus/pages/member/view.dart';
import 'package:PiliPlus/pages/setting/view.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:dio/dio.dart';
import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

const _desktopPlatforms = [
  TargetPlatform.linux,
  TargetPlatform.windows,
  TargetPlatform.macOS,
];

const _destinations = [
  (label: '首页', icon: Icon(Icons.home_rounded)),
  (label: '动态', icon: Icon(Icons.bolt_rounded)),
  (label: '我的', icon: Icon(Icons.person_outline_rounded)),
];

class _StubHttpAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final vmid = options.queryParameters['vmid']?.toString();
    final Map<String, dynamic> body;
    if (options.path.contains('/x/v2/space') && vmid == '424242') {
      body = {
        'code': 0,
        'message': '0',
        'data': {
          'relation': 0,
          'default_tab': 'unknown_tab_for_test',
          'card': {
            'mid': '424242',
            'name': '视频UP主',
            'face': '',
            'sign': '测试简介',
            'fans': 1234,
            'attention': 56,
            'likes': {'like_num': 789},
            'level_info': {'current_level': 6},
          },
          'images': {'imgUrl': '', 'night_imgurl': ''},
          'tab2': [
            {'title': '主页', 'param': 'unknown_tab_for_test'},
            {'title': '动态', 'param': 'unknown_tab_2'},
          ],
        },
      };
    } else {
      body = {'code': -404, 'message': 'stubbed offline'};
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;

  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('pili-member-desktop');
    Hive.init(temp.path);
    GStorage.regAdapter();
    GStorage.setting = await Hive.openBox('settings', bytes: Uint8List(0));
    GStorage.localCache = await Hive.openBox('cache', bytes: Uint8List(0));
    GStorage.video = await Hive.openBox('video', bytes: Uint8List(0));
    GStorage.historyWord = await Hive.openBox(
      'historyWord',
      bytes: Uint8List(0),
    );
    GStorage.userInfo = await Hive.openBox<UserInfoData>(
      'userInfo',
      bytes: Uint8List(0),
    );
    Accounts.account = await Hive.openBox<LoginAccount>(
      'account',
      bytes: Uint8List(0),
    );
    await GStorage.setting.putAll({
      SettingBoxKey.enableHotKey: false,
      SettingBoxKey.enableSearchRcmd: false,
      SettingBoxKey.searchSuggestion: false,
      SettingBoxKey.enableHttp2: false,
    });
    Request();
    Request.dio.httpClientAdapter = _StubHttpAdapter();
  });

  tearDownAll(() async {
    Request.dio.close(force: true);
    await Hive.close();
    await temp.delete(recursive: true);
  });

  testWidgets(
    'DynamicSliverAppBar.medium with PiliAppBar lays out and collapses without unbounded height crash',
    (tester) async {
      await mount(
        tester,
        Scaffold(
          body: ExtendedNestedScrollView(
            onlyOneScrollInBody: true,
            pinnedHeaderSliverHeightBuilder: (_) => kToolbarHeight,
            headerSliverBuilder: (_, _) => const [
              DynamicSliverAppBar.medium(
                title: Text('测试UP主'),
                flexibleSpace: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 180, child: Center(child: Text('UP主卡片'))),
                  ],
                ),
              ),
            ],
            body: ListView.builder(
              itemCount: 30,
              itemBuilder: (_, i) => ListTile(title: Text('视频 $i')),
            ),
          ),
        ),
      );

      expect(find.text('UP主卡片'), findsOneWidget);
      await tester.drag(find.text('视频 0'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('测试UP主'), findsOneWidget);
      await closeApp(tester);
    },
  );

  testWidgets(
    'PiliAppBar handles flexibleSpace with bottom under unbounded height constraints',
    (tester) async {
      await mount(
        tester,
        const Scaffold(
          body: SingleChildScrollView(
            child: PiliAppBar(
              title: Text('带底栏标题'),
              flexibleSpace: SizedBox(height: 160),
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(36),
                child: SizedBox(height: 36, child: Center(child: Text('底栏标签'))),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('带底栏标题'), findsOneWidget);
      expect(find.text('底栏标签'), findsOneWidget);
      await closeApp(tester);
    },
  );

  testWidgets(
    'navigating from video page to /member opens real MemberPage and UserInfoCard cleanly',
    (tester) async {
      await mount(
        tester,
        Scaffold(
          body: Center(
            child: PiliButton.filled(
              onPressed: () =>
                  Get.toNamed('/member?mid=424242&from_view_aid=10086'),
              child: const Text('点击UP主头像'),
            ),
          ),
        ),
        pages: [
          GetPage(name: '/member', page: () => const MemberPage()),
        ],
        platform: TargetPlatform.linux,
        size: const Size(1280, 800),
      );

      await tester.tap(find.text('点击UP主头像'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(Get.parameters['mid'], '424242');
      expect(Get.parameters['from_view_aid'], '10086');
      expect(find.byType(MemberPage), findsOneWidget);
      expect(find.text('视频UP主'), findsWidgets);
      expect(find.text('测试简介'), findsOneWidget);

      await tester.tap(
        find.byTooltip(
          MaterialLocalizations.of(
            tester.element(find.byType(MemberPage)),
          ).backButtonTooltip,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('点击UP主头像'), findsOneWidget);
      await closeApp(tester);
    },
  );

  testWidgets(
    'MemberPage parses missing mid parameter safely without null check crash',
    (tester) async {
      await mount(
        tester,
        Scaffold(
          body: Center(
            child: PiliButton.filled(
              onPressed: () => Get.toNamed('/member'),
              child: const Text('打开空mid主页'),
            ),
          ),
        ),
        pages: [
          GetPage(name: '/member', page: () => const MemberPage()),
        ],
      );

      await tester.tap(find.text('打开空mid主页'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      await closeApp(tester);
      await tester.pump(const Duration(seconds: 1));
    },
  );

  for (final platform in _desktopPlatforms) {
    testWidgets(
      'showPiliSheet supports ModalBottomSheetLayout.all and .width on ${platform.name}',
      (tester) async {
        await mount(
          tester,
          Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  PiliButton.filled(
                    onPressed: () => showPiliSheet<String>(
                      context: context,
                      useSafeArea: true,
                      isScrollControlled: true,
                      constraints: const BoxConstraints(),
                      builder: (_) => ModalBottomSheetLayout.all(
                        child: Column(
                          children: [
                            const Text('全高面板'),
                            PiliButton.text(
                              onPressed: () => Navigator.of(context).pop('all'),
                              child: const Text('关闭全高'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    child: const Text('打开all'),
                  ),
                  PiliButton.filled(
                    onPressed: () => showPiliSheet<String>(
                      context: context,
                      useSafeArea: true,
                      isScrollControlled: true,
                      constraints: const BoxConstraints(),
                      builder: (_) => ModalBottomSheetLayout.width(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('自适应面板'),
                            PiliButton.text(
                              onPressed: () =>
                                  Navigator.of(context).pop('width'),
                              child: const Text('关闭自适应'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    child: const Text('打开width'),
                  ),
                ],
              ),
            ),
          ),
          platform: platform,
          size: const Size(1280, 800),
        );

        await tester.tap(find.text('打开all'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('全高面板'), findsOneWidget);
        await tester.tap(find.text('关闭全高'));
        await tester.pumpAndSettle();
        expect(find.text('全高面板'), findsNothing);

        await tester.tap(find.text('打开width'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('自适应面板'), findsOneWidget);
        await tester.tap(find.text('关闭自适应'));
        await tester.pumpAndSettle();
        expect(find.text('自适应面板'), findsNothing);
        await closeApp(tester);
      },
    );
  }

  testWidgets(
    'PiliSidebar animates width cleanly on desktop collapse/expand, honors macOS top inset, and opens narrow overlay',
    (tester) async {
      await mount(
        tester,
        Scaffold(
          body: Row(
            children: [
              PiliSidebar(
                destinations: _destinations,
                selectedIndex: 0,
                onSelected: (_) {},
                expanded: true,
                topInset: 28,
                header: const SizedBox(height: 40, child: Text('头像')),
              ),
              const Expanded(child: Center(child: Text('主内容'))),
            ],
          ),
        ),
        platform: TargetPlatform.macOS,
        size: const Size(1280, 800),
      );

      expect(tester.getTopLeft(find.text('头像')).dy, greaterThanOrEqualTo(28));
      expect(tester.getSize(find.byType(PiliSidebar)).width, closeTo(220, 1));

      final toggle = find.byTooltip('收起');
      expect(toggle, findsOneWidget);
      await tester.tap(toggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final midCollapseWidth = tester.getSize(find.byType(PiliSidebar)).width;
      expect(midCollapseWidth, greaterThan(72));
      expect(midCollapseWidth, lessThan(220));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(PiliSidebar)).width, closeTo(72, 1));
      expect(tester.takeException(), isNull);

      final expandBtn = find.byTooltip('展开');
      expect(expandBtn, findsOneWidget);
      await tester.tap(expandBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final midExpandWidth = tester.getSize(find.byType(PiliSidebar)).width;
      expect(midExpandWidth, greaterThan(72));
      expect(midExpandWidth, lessThan(220));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(PiliSidebar)).width, closeTo(220, 1));
      expect(tester.takeException(), isNull);
      await closeApp(tester);

      await mount(
        tester,
        Scaffold(
          body: Row(
            children: [
              PiliSidebar(
                destinations: _destinations,
                selectedIndex: 0,
                onSelected: (_) {},
                expanded: true,
                header: const SizedBox(height: 40, child: Text('头像')),
              ),
              const Expanded(child: Center(child: Text('主内容'))),
            ],
          ),
        ),
        platform: TargetPlatform.linux,
        size: const Size(560, 720),
      );
      expect(tester.getSize(find.byType(PiliSidebar)).width, closeTo(72, 1));
      await tester.tap(find.byTooltip('展开'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await closeApp(tester);
    },
  );

  testWidgets(
    'desktop hover works on PiliMenuItem and PiliPress with onTapUp only',
    (tester) async {
      Offset? tappedAt;
      String? picked;
      await mount(
        tester,
        Scaffold(
          body: Column(
            children: [
              PiliPress(
                onTapUp: (details) => tappedAt = details.globalPosition,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('仅onTapUp项'),
                ),
              ),
              PiliMenuButton<String>(
                onSelected: (v) => picked = v,
                itemBuilder: (_) => const [
                  PiliMenuItem(value: 'a', child: Text('菜单项A')),
                ],
                child: const Text('打开菜单'),
              ),
            ],
          ),
        ),
        platform: TargetPlatform.linux,
        size: const Size(1280, 800),
      );

      final pressRegion = tester.widget<prism.PressRegion>(
        find.ancestor(
          of: find.text('仅onTapUp项'),
          matching: find.byType(prism.PressRegion),
        ),
      );
      expect(pressRegion.onTap, isNotNull);

      await tester.tap(find.text('仅onTapUp项'));
      await tester.pumpAndSettle();
      expect(tappedAt, isNotNull);

      await tester.tap(find.text('打开菜单'));
      await tester.pumpAndSettle();
      final menuPress = tester.widget<prism.PressRegion>(
        find.ancestor(
          of: find.text('菜单项A'),
          matching: find.byType(prism.PressRegion),
        ),
      );
      expect(menuPress.overlay, isNotNull);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('菜单项A')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('菜单项A'));
      await tester.pumpAndSettle();
      expect(picked, 'a');
      await closeApp(tester);
    },
  );

  testWidgets(
    'SettingPage desktop split view renders PrismPreview and sections cleanly',
    (tester) async {
      await mount(
        tester,
        const SettingPage(),
        platform: TargetPlatform.linux,
        size: const Size(1280, 800),
      );
      await tester.tap(find.text('Prism UI'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('底栏预览'), findsOneWidget);
      expect(find.text('底栏与玻璃'), findsOneWidget);
      expect(find.text('卡片与页面'), findsOneWidget);
      await closeApp(tester);
    },
  );

  test('VideoDetailData and MemberCardInfoData fallback mid resolution', () {
    final detail = VideoDetailData(owner: Owner(mid: 777));
    final emptyStat = MemberCardInfoData();
    final resolved = emptyStat.card?.mid ?? detail.owner?.mid;
    expect(resolved, 777);
    final loadedStat = MemberCardInfoData(card: member_card.Card(mid: '888'));
    expect(loadedStat.card?.mid ?? detail.owner?.mid, '888');
  });
}
