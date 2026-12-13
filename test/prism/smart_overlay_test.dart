import 'package:PiliPlus/common/prism/navigation.dart';
import 'package:PiliPlus/common/prism/overlay.dart';
import 'package:PiliPlus/common/prism/panels.dart';
import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('a SmartDialog on the root page owns back until dismissal', (
    tester,
  ) async {
    var requests = 0;
    final observer = PiliBackObserver(
      overlayIsOpen: () =>
          SmartDialog.checkExist() || SmartDialog.config.notify.isExist,
      onOverlayBack: () async {
        await tester.binding.handlePopRoute();
        return true;
      },
    );
    await mount(
      tester,
      ValueListenableBuilder(
        valueListenable: PiliBackOverlay.visible,
        builder: (context, overlay, child) =>
            PopScope<Object?>(canPop: !overlay, child: child!),
        child: const PiliPageSurface(child: Text('root')),
      ),
      observer: observer,
      smartDialogs: FlutterSmartDialog.init(
        loadingBuilder: (msg) => PiliBackOverlay(child: Text(msg)),
      ),
    );
    final route = ModalRoute.of(tester.element(find.text('root')))!;
    expect(route.popDisposition, RoutePopDisposition.bubble);
    SmartDialog.show<void>(
      builder: PiliBackOverlay.track(
        (_) => const PiliAlert(title: Text('choice')),
      ),
      onBack: () => ++requests == 1,
    );
    await tester.pumpAndSettle();
    expect(find.text('choice'), findsOneWidget);
    expect(route.popDisposition, RoutePopDisposition.doNotPop);
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'updateBackGestureProgress', progress: .71);
    await backEvent(tester, 'cancelBackGesture');
    await tester.pumpAndSettle();
    expect(requests, 0);
    expect(find.text('choice'), findsOneWidget);
    for (var i = 1; i <= 2; i++) {
      expect(await backEvent(tester, 'startBackGesture'), true);
      await backEvent(tester, 'commitBackGesture');
      await tester.pumpAndSettle();
      expect(requests, i);
      expect(find.text('choice'), i == 1 ? findsOneWidget : findsNothing);
    }
    expect(route.popDisposition, RoutePopDisposition.bubble);
    expect(find.text('root'), findsOneWidget);
    SmartDialog.showLoading<void>(
      msg: 'loading',
      backType: SmartBackType.block,
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('loading'), findsOneWidget);
    expect(route.popDisposition, RoutePopDisposition.doNotPop);
    await backEvent(tester, 'startBackGesture', edge: 1);
    await backEvent(tester, 'commitBackGesture', edge: 1);
    await tester.pumpAndSettle();
    expect(find.text('loading'), findsOneWidget);
    SmartDialog.dismiss<void>(status: SmartStatus.loading);
    await tester.pumpAndSettle();
    expect(route.popDisposition, RoutePopDisposition.bubble);
    expect(PiliBackOverlay.visible.value, false);
    await closeApp(tester);
  });
}
