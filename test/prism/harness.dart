import 'dart:io';
import 'dart:ui' as ui;

import 'package:PiliPlus/common/prism/host.dart';
import 'package:PiliPlus/common/prism/navigation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

final captureKey = GlobalKey();

Future<void> mount(
  WidgetTester tester,
  Widget home, {
  List<GetPage<dynamic>> pages = const [],
  PiliBackObserver? observer,
  bool reduce = false,
  Brightness brightness = Brightness.light,
  double scale = 1,
  bool contrast = false,
  TransitionBuilder? smartDialogs,
  TargetPlatform platform = TargetPlatform.android,
  Size size = const Size(412, 864),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  addTearDown(Get.reset);
  final back = observer ?? PiliBackObserver();
  final colors = harmonizePiliColors(
    ColorScheme.fromSeed(
      seedColor: const Color(0xffcc3867),
      brightness: brightness,
    ),
  );
  final theme = ThemeData(
    colorScheme: colors,
    platform: platform,
    fontFamily: 'PiliTest',
    scaffoldBackgroundColor: brightness == Brightness.light
        ? colors.surfaceContainer
        : colors.surface,
  );
  await tester.pumpWidget(
    GetMaterialApp(
      theme: theme,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        PiliUiDelegate(),
      ],
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
      initialRoute: '/',
      defaultTransition: Transition.native,
      onInit: () =>
          Get.addPages([GetPage(name: '/', page: () => home), ...pages]),
      onGenerateRoute: PiliRoute.generate,
      navigatorObservers: [
        back,
        if (smartDialogs != null) FlutterSmartDialog.observer,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduce,
          textScaler: TextScaler.linear(scale),
          highContrast: contrast,
        ),
        child: RepaintBoundary(
          key: captureKey,
          child: PiliPrismHost(
            observer: back,
            child: smartDialogs?.call(context, child) ?? child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  Get.reset();
}

/// Inject the Android embedding's actual Flutter channel messages. This tests
/// registration and fallback dispatch too, not just our observer in isolation.
Future<Object?> backEvent(
  WidgetTester tester,
  String method, {
  double progress = 0,
  int edge = 0,
}) async {
  const channel = SystemChannels.backGesture;
  final msg = channel.codec.encodeMethodCall(
    MethodCall(method, {
      'progress': progress,
      'swipeEdge': edge,
      'touchOffset': [progress * 164, 342.0],
    }),
  );
  Object? result;
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    channel.name,
    msg,
    (data) {
      if (data != null) result = channel.codec.decodeEnvelope(data);
    },
  );
  await tester.pump();
  return result;
}

Future<void> loadFonts(WidgetTester tester) async {
  if (Platform.environment['PILI_CAPTURE'] == null) return;
  await tester.runAsync(() async {
    final file = Platform.environment['PILI_FONT'];
    if (file == null) {
      throw StateError('Set PILI_FONT to a CJK font for evidence captures.');
    }
    final loader = FontLoader('PiliTest')
      ..addFont(File(file).readAsBytes().then(ByteData.sublistView));
    await loader.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    for (final (family, asset) in [
      ('custom_icon', 'assets/fonts/custom_icon.ttf'),
      (
        'packages/material_design_icons_flutter/Material Design Icons',
        'packages/material_design_icons_flutter/lib/fonts/materialdesignicons-webfont.ttf',
      ),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
}

Future<void> capture(
  WidgetTester tester,
  String name, {
  String? directoryOverride,
  double pixelRatio = 2,
}) async {
  final directory = directoryOverride ?? Platform.environment['PILI_CAPTURE'];
  if (directory == null) return;
  final boundary =
      captureKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await Directory(directory).create(recursive: true);
    await File('$directory/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
  });
}
