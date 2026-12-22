import 'dart:io';
import 'dart:typed_data';

import 'harness.dart';

import 'package:PiliPlus/common/prism/accessories.dart';
import 'package:PiliPlus/common/prism/controls.dart';
import 'package:PiliPlus/common/prism/destinations.dart';
import 'package:PiliPlus/common/prism/fields.dart';
import 'package:PiliPlus/common/prism/host.dart';
import 'package:PiliPlus/common/prism/navigation.dart';
import 'package:PiliPlus/common/prism/notices.dart';
import 'package:PiliPlus/common/prism/panels.dart';
import 'package:PiliPlus/common/prism/preferences.dart';
import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:PiliPlus/common/prism/video_motion.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/models/user/info.dart';
import 'package:PiliPlus/pages/login/view.dart';
import 'package:PiliPlus/pages/search/view.dart';
import 'package:PiliPlus/pages/setting/common_setting.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/models/prism_settings.dart';
import 'package:PiliPlus/pages/setting/view.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

const _destinations = [
  (label: '首页', icon: Icon(Icons.home_rounded)),
  (label: '动态', icon: Icon(Icons.bolt_rounded)),
  (label: '我的', icon: Icon(Icons.person_outline_rounded)),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('pili-prism-ui');
    Hive.init(temp.path);
    GStorage.regAdapter();
    GStorage.setting = await Hive.openBox('settings', bytes: Uint8List(0));
    GStorage.localCache = await Hive.openBox('cache');
    GStorage.video = await Hive.openBox('video');
    GStorage.historyWord = await Hive.openBox('historyWord');
    await GStorage.setting.putAll({
      SettingBoxKey.enableHotKey: false,
      SettingBoxKey.enableSearchRcmd: false,
      SettingBoxKey.searchSuggestion: false,
    });
    await GStorage.historyWord.put('cacheList', ['海边旅行', '日落时分', '城市夜景']);
    GStorage.userInfo = await Hive.openBox<UserInfoData>('userInfo');
    Accounts.account = await Hive.openBox<LoginAccount>('account');
  });
  tearDownAll(() async {
    await Hive.close();
    await temp.delete(recursive: true);
  });

  test('Prism preferences preserve legacy values and toggle independently', () {
    const options = PrismOption.values;
    final stored = <String, Object>{SettingBoxKey.floatingNavBar: true};
    PrismOption.load((key) => stored[key]);
    expect(PrismOption.enabled.value, {
      PrismOption.floating,
      PrismOption.glass,
    });
    expect(options.map((o) => o.key).toSet(), hasLength(options.length));
    for (final item in prismSettings.cast<SwitchModel>()) {
      final option = options.singleWhere((o) => o.key == item.setKey);
      final before = PrismOption.enabled.value;
      final next = !before.contains(option);
      item.onChanged!(next);
      expect(
        PrismOption.enabled.value
            .difference(before)
            .union(before.difference(PrismOption.enabled.value)),
        {option},
      );
      stored[item.setKey] = next;
      final updated = PrismOption.enabled.value;
      PrismOption.load((key) => stored[key]);
      expect(PrismOption.enabled.value, updated);
    }
    PrismOption.load((_) => null);
  });

  testWidgets('Prism switches update the real dock and save to Hive', (
    tester,
  ) async {
    await loadFonts(tester);
    addTearDown(() => PrismOption.load((_) => null));
    await mount(
      tester,
      const CommonSetting(settingType: SettingType.prismSetting),
    );
    Future<void> toggle(String title) async {
      final before = PrismOption.enabled.value;
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(PrismOption.enabled.value, isNot(before));
    }

    expect(find.byType(prism.NavigationDock), findsNothing);
    await toggle('悬浮底栏');
    expect(find.byType(prism.NavigationDock), findsOneWidget);
    await toggle('超清折射');
    await toggle('底栏快捷搜索');
    final dock = tester.element(find.byType(prism.NavigationDock));
    expect(
      prism.LiquidGlassScope.qualityOf(dock),
      prism.LiquidGlassQuality.ultra,
    );
    expect(prism.LiquidGlassScope.of(dock), isTrue);
    await tester.tap(find.byIcon(Icons.explore_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('底栏预览 · 动态'), findsOneWidget);
    await capture(tester, 'prism-settings');
    await tester.tap(find.byIcon(Icons.search_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('底栏预览 · 搜索'), findsOneWidget);
    expect(
      tester.widget<PiliNavigation>(find.byType(PiliNavigation)).selectedIndex,
      1,
    );
    await toggle('液态玻璃');
    expect(prism.LiquidGlassScope.of(dock), isFalse);
    expect(GStorage.setting.get(SettingBoxKey.floatingNavBar), true);
    expect(GStorage.setting.get(PrismOption.glass.key), false);
    await closeApp(tester);
  });

  testWidgets(
    'dock keeps reselect and actions separate, including animated icons',
    (tester) async {
      addTearDown(() => PrismOption.load((_) => null));
      PrismOption.load((_) => true);
      final taps = <int>[];
      await mount(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: PiliNavigation(
            destinations: _destinations,
            selectedIndex: 1,
            onSelected: taps.add,
            onSearch: () => taps.add(-1),
            floating: true,
            compact: false,
          ),
        ),
      );
      for (final icon in [
        Icons.bolt_rounded,
        Icons.search_rounded,
        Icons.home_rounded,
      ]) {
        await tester.tap(find.byIcon(icon).first);
        await tester.pumpAndSettle();
      }
      expect(taps, [1, -1, 0]);
      await closeApp(tester);
    },
  );

  testWidgets('Prism effects fall back on narrow high-contrast screens', (
    tester,
  ) async {
    addTearDown(() => PrismOption.load((_) => null));
    PrismOption.load((_) => true);
    await mount(
      tester,
      const CommonSetting(settingType: SettingType.prismSetting),
      reduce: true,
      contrast: true,
      scale: 1.5,
      size: const Size(320, 720),
    );
    expect(find.byType(prism.NavigationDock), findsNothing);
    expect(
      prism.LiquidGlassScope.of(tester.element(find.byType(PiliNavigation))),
      isFalse,
    );
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -530),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await closeApp(tester);
  });

  testWidgets(
    'card effects follow contact and reset on release without losing taps',
    (tester) async {
      addTearDown(() => PrismOption.load((_) => null));
      PrismOption.halo.update(true);
      PrismOption.tilt.update(true);
      PrismOption.aurora.update(true);
      PrismOption.tactile.update(true);
      final feedback = enableFeedback;
      enableFeedback = true;
      final impacts = <Object?>[];
      final messenger = tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            impacts.add(call.arguments);
          }
          return null;
        });
      addTearDown(() {
        enableFeedback = feedback;
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });
      var taps = 0;
      await mount(
        tester,
        PiliPageSurface(
          child: Center(
            child: VideoPress(
              identity: 'sample',
              onTap: () => taps++,
              child: const SizedBox(width: 240, height: 120),
            ),
          ),
        ),
      );
      final card = find.byType(VideoPress);
      Finder gradient(Type type) => find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).gradient?.runtimeType == type,
      );
      expect(gradient(LinearGradient), findsWidgets);
      final press = await tester.startGesture(
        tester.getCenter(card) + const Offset(80, 10),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(gradient(RadialGradient), findsOneWidget);
      final rotation = find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (w) => w is Transform && w.transform.entry(0, 2).abs() > .001,
        ),
      );
      expect(rotation, findsOneWidget);
      await press.up();
      await tester.pumpAndSettle();
      expect(gradient(RadialGradient), findsNothing);
      expect(rotation, findsNothing);
      expect(taps, 1);
      expect(impacts, ['HapticFeedbackType.lightImpact']);
      await closeApp(tester);
    },
  );

  for (final landscape in [false, true]) {
    testWidgets(
      'production settings > privacy > dialog, landscape=$landscape',
      (tester) async {
        await loadFonts(tester);
        await mount(
          tester,
          const SettingPage(),
          size: landscape ? const Size(932, 430) : const Size(390, 844),
          brightness: landscape ? Brightness.dark : Brightness.light,
        );
        expect(find.byType(prism.ListRow), findsWidgets);
        await capture(tester, landscape ? 'settings-wide' : 'settings');
        if (!landscape) {
          await tester.tap(find.text('隐私设置'));
          await tester.pumpAndSettle();
          expect(Get.key.currentState!.canPop(), true);
          await capture(tester, 'settings-privacy');
        }
        await tester.tap(find.text('了解账号模式'));
        await tester.pumpAndSettle();
        expect(find.text('账号模式详情'), findsOneWidget);
        await capture(
          tester,
          landscape ? 'settings-dialog-wide' : 'settings-dialog',
        );
        expect(await backEvent(tester, 'startBackGesture'), true);
        await backEvent(tester, 'updateBackGestureProgress', progress: .63);
        await backEvent(tester, 'cancelBackGesture');
        await tester.pumpAndSettle();
        expect(find.text('账号模式详情'), findsOneWidget);
        await backEvent(tester, 'startBackGesture');
        await backEvent(tester, 'commitBackGesture');
        await tester.pumpAndSettle();
        expect(find.text('账号模式详情'), findsNothing);
        expect(find.text('了解账号模式'), findsOneWidget);
        expect(Accounts.account.isEmpty, true);
        await closeApp(tester);
      },
    );
  }

  testWidgets('real search: history, UID action, clear and result return', (
    tester,
  ) async {
    await loadFonts(tester);
    await mount(
      tester,
      const PiliPageSurface(child: Text('home')),
      pages: [
        GetPage(name: '/search', page: () => const SearchPage()),
        GetPage(
          name: '/searchResult',
          page: () =>
              PiliPageSurface(child: Text('结果：${Get.parameters['keyword']}')),
        ),
      ],
    );
    Get.toNamed('/search');
    await tester.pumpAndSettle();
    expect(find.text('搜索历史'), findsOneWidget);
    expect(find.text('海边旅行'), findsOneWidget);
    await capture(tester, 'search-history');
    final field = find.byType(EditableText);
    await tester.enterText(field, '123456');
    await tester.pumpAndSettle();
    Finder action(String name) => find.byWidgetPredicate(
      (w) => w is PiliIconButton && w.tooltip == name,
    );
    expect(action('UID搜索用户'), findsOneWidget);
    await tester.tap(action('清空'));
    await tester.pumpAndSettle();
    expect(action('UID搜索用户'), findsNothing);
    await tester.enterText(field, '海边旅行');
    await tester.tap(action('搜索'));
    await tester.pumpAndSettle();
    expect(find.text('结果：海边旅行'), findsOneWidget);
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'updateBackGestureProgress', progress: .58);
    await backEvent(tester, 'cancelBackGesture');
    await tester.pumpAndSettle();
    expect(find.text('结果：海边旅行'), findsOneWidget);
    await backEvent(tester, 'startBackGesture', edge: 1);
    await backEvent(tester, 'commitBackGesture', edge: 1);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(field).controller.text, '海边旅行');
    expect(Accounts.account.isEmpty, true);
    await closeApp(tester);
  });

  testWidgets('real login: secure input, SMS tab and back, no authentication', (
    tester,
  ) async {
    await loadFonts(tester);
    await mount(tester, const LoginPage());
    expect(find.text('使用账号密码登录'), findsOneWidget);
    final editors = find.byType(EditableText);
    expect(
      tester.widgetList<EditableText>(editors).any((e) => e.obscureText),
      true,
    );
    await capture(tester, 'login-password');
    await tester.tap(find.text('短信'));
    await tester.pumpAndSettle();
    expect(find.text('使用手机短信验证码登录'), findsOneWidget);
    await capture(tester, 'login-sms');
    await tester.tap(find.text('密码').first);
    await tester.pumpAndSettle();
    expect(find.text('使用账号密码登录'), findsOneWidget);
    expect(Accounts.account.isEmpty, true);
    await closeApp(tester);
  });

  testWidgets('small screen, text scaling, high contrast, offline licenses', (
    tester,
  ) async {
    await loadFonts(tester);
    await mount(
      tester,
      const SettingPage(),
      size: const Size(320, 640),
      scale: 1.45,
      reduce: true,
      contrast: true,
    );
    expect(find.text('设置'), findsOneWidget);
    await capture(tester, 'settings-accessibility');
    PiliRoute.open(() => const PrismNoticesPage(), routeName: '/prismLicenses');
    for (
      var i = 0;
      i < 20 && find.textContaining('Prism UI 0.2.0').evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Prism UI 0.2.0'), findsOneWidget);
    expect(find.text('读取许可文件失败'), findsNothing);
    await closeApp(tester);
  });

  testWidgets(
    'form key survives caption layout, validation, and editable changes',
    (tester) async {
      final field = GlobalKey<FormFieldState<String>>();
      var value = '';
      await mount(
        tester,
        PiliPageSurface(
          child: Center(
            child: piliTextFormField(
              key: field,
              decoration: const InputDecoration(
                labelText: '昵称',
                hintText: '输入昵称',
              ),
              validator: (v) => v == null || v.isEmpty ? '必填' : null,
              onChanged: (v) => value = v,
            ),
          ),
        ),
      );
      expect(field.currentState!.validate(), false);
      await tester.pumpAndSettle();
      expect(find.text('必填'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Pili');
      expect(field.currentState!.validate(), true);
      await tester.pumpAndSettle();
      expect(value, 'Pili');
      expect(find.text('昵称'), findsOneWidget);
      expect(find.text('必填'), findsNothing);
      await closeApp(tester);
    },
  );

  testWidgets(
    'typed anchored menu: cancelling does not select and choosing fires once',
    (tester) async {
      final values = <int>[];
      await loadFonts(tester);
      await mount(
        tester,
        SimpleScaffold(
          appBar: PiliAppBar(
            title: const Text('收藏夹'),
            actions: [
              PiliMenuButton<int>(
                icon: const Icon(Icons.more_vert),
                itemBuilder: (_) => const [
                  PiliMenuItem(value: 11, child: Text('移动到')),
                  PiliMenuItem(value: 22, child: Text('调整排序')),
                ],
                onSelected: values.add,
              ),
            ],
          ),
          body: const SizedBox.expand(),
        ),
      );
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text('移动到'), findsOneWidget);
      await capture(tester, 'menu');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(values, isEmpty);
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('调整排序'));
      await tester.pumpAndSettle();
      expect(values, [22]);
      await closeApp(tester);
    },
  );

  for (final ownsDrag in [false, true]) {
    testWidgets(
      'sheet with ownsDrag=$ownsDrag: predict, restore, return value',
      (tester) async {
        await mount(tester, const PiliPageSurface(child: Text('feed')));
        final result = showPiliSheet<String>(
          context: tester.element(find.text('feed')),
          isScrollControlled: true,
          useSafeArea: true,
          ownsDrag: ownsDrag,
          builder: (context) => SizedBox(
            height: 240,
            child: Center(
              child: PiliButton.filled(
                onPressed: () => Navigator.of(context).pop('ok'),
                child: const Text('选择'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('选择'), findsOneWidget);
        expect(await backEvent(tester, 'startBackGesture'), true);
        await backEvent(tester, 'updateBackGestureProgress', progress: .5);
        await backEvent(tester, 'cancelBackGesture');
        await tester.pumpAndSettle();
        await tester.tap(find.text('选择'));
        await tester.pumpAndSettle();
        expect(await result, 'ok');
        await closeApp(tester);
      },
    );
  }

  testWidgets(
    'local dark overlay and segmented tabs stay synchronized with controller',
    (tester) async {
      late Brightness outer, inner;
      await mount(
        tester,
        Builder(
          builder: (context) {
            outer = prism.Theme.of(context).colorScheme.brightness;
            return PiliLocalTheme(
              data: ThemeData.dark(),
              child: Builder(
                builder: (context) {
                  inner = prism.Theme.of(context).colorScheme.brightness;
                  return const DefaultTabController(
                    length: 2,
                    child: SimpleScaffold(
                      appBar: PiliAppBar(
                        title: Text('播放页'),
                        bottom: PiliTabs(
                          tabs: [
                            Tab(text: '简介'),
                            Tab(text: '评论'),
                          ],
                        ),
                      ),
                      body: TabBarView(children: [Text('视频信息'), Text('精选评论')]),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
      expect(outer, Brightness.light);
      expect(inner, Brightness.dark);
      expect(find.byType(prism.SegmentedControl<int>), findsOneWidget);
      await tester.tap(find.text('评论'));
      await tester.pumpAndSettle();
      expect(find.text('精选评论'), findsOneWidget);
      await closeApp(tester);
    },
  );

  testWidgets('dock, compact fallback and sidebar keep custom icon actions', (
    tester,
  ) async {
    final tapped = <int>[];
    for (final (compact, wide) in [
      (false, false),
      (true, false),
      (false, true),
    ]) {
      await mount(
        tester,
        PiliPageSurface(
          child: wide
              ? Row(
                  children: [
                    PiliSidebar(
                      header: const SizedBox.shrink(),
                      destinations: _destinations,
                      selectedIndex: 0,
                      expanded: true,
                      onSelected: tapped.add,
                    ),
                  ],
                )
              : Align(
                  alignment: Alignment.bottomCenter,
                  child: PiliNavigation(
                    destinations: _destinations,
                    selectedIndex: 0,
                    onSelected: tapped.add,
                    compact: compact,
                    floating: !compact,
                  ),
                ),
        ),
        size: wide ? const Size(900, 430) : const Size(360, 700),
        reduce: compact,
      );
      expect(find.byIcon(Icons.bolt_rounded), findsWidgets);
      await tester.tap(find.byIcon(Icons.bolt_rounded).first);
      await tester.pumpAndSettle();
      expect(tapped.last, 1);
      await closeApp(tester);
    }
    expect(tapped, [1, 1, 1]);
  });

  testWidgets('ambient SmartDialog guard only dispatches back on commit', (
    tester,
  ) async {
    var overlays = 1;
    final observer = PiliBackObserver(
      overlayIsOpen: () => overlays > 0,
      onOverlayBack: () async {
        overlays--;
        return true;
      },
    );
    await mount(
      tester,
      const PiliPageSurface(child: Text('home')),
      observer: observer,
    );
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'updateBackGestureProgress', progress: .85);
    await backEvent(tester, 'cancelBackGesture');
    expect(overlays, 1);
    await backEvent(tester, 'startBackGesture');
    await backEvent(tester, 'commitBackGesture');
    expect(overlays, 0);
    expect(find.text('home'), findsOneWidget);
    await closeApp(tester);
  });
}
