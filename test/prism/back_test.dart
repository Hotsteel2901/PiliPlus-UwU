import 'package:PiliPlus/common/prism/navigation.dart';
import 'package:PiliPlus/common/prism/panels.dart';
import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  const home = PiliPageSurface(child: Center(child: Text('home')));

  testWidgets(
    'Get route middleware and query, left cancel then right commit at 60%',
    (tester) async {
      final observer = PiliBackObserver();
      var popped = 0;
      await mount(
        tester,
        home,
        observer: observer,
        pages: [
          GetPage(
            name: '/player',
            page: () => PopScope<Object?>(
              onPopInvokedWithResult: (didPop, result) {
                if (didPop) popped++;
              },
              child: PiliPageSurface(child: Text(Get.parameters['cid']!)),
            ),
          ),
        ],
      );
      expect(Get.currentRoute, '/');
      expect(await backEvent(tester, 'startBackGesture'), false);
      await backEvent(tester, 'cancelBackGesture');
      Get.toNamed('/player?cid=42');
      await tester.pumpAndSettle();
      expect(find.text('42'), findsOneWidget);
      final route = ModalRoute.of(tester.element(find.text('42')))!;
      expect(route, isA<PiliRoute>());
      expect(await backEvent(tester, 'startBackGesture'), true);
      await backEvent(tester, 'updateBackGestureProgress', progress: .46);
      expect(route.animation!.value, closeTo(.54, .005));
      await backEvent(tester, 'updateBackGestureProgress', progress: 1);
      expect(route.animation!.value, greaterThan(0));
      await backEvent(tester, 'cancelBackGesture');
      await tester.pumpAndSettle();
      expect(route.animation!.isCompleted, true);
      expect(popped, 0);
      expect(Get.key.currentState!.userGestureInProgress, false);
      expect(await backEvent(tester, 'startBackGesture', edge: 1), true);
      await backEvent(
        tester,
        'updateBackGestureProgress',
        edge: 1,
        progress: .6,
      );
      final before = route.animation!.value;
      await backEvent(tester, 'commitBackGesture', edge: 1);
      expect(route.animation!.value, lessThanOrEqualTo(before + .001));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(popped, 1);
      expect(Get.key.currentState!.userGestureInProgress, false);
      await closeApp(tester);
    },
  );

  testWidgets('local action is commit-only; a new guard during swipe cancels', (
    tester,
  ) async {
    final observer = PiliBackObserver();
    final locked = ValueNotifier(true);
    var releases = 0;
    await mount(tester, home, observer: observer);
    PiliRoute.open(
      () => ValueListenableBuilder(
        valueListenable: locked,
        builder: (context, value, child) => PopScope<Object?>(
          canPop: !value,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && value) {
              releases++;
              locked.value = false;
            }
          },
          child: const PiliPageSurface(child: Text('detail')),
        ),
      ),
      routeName: '/detail',
    );
    await tester.pumpAndSettle();
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'updateBackGestureProgress', progress: .8);
    expect(observer.preview.value?.progress, .8);
    await backEvent(tester, 'cancelBackGesture');
    expect(observer.preview.value, isNull);
    expect(releases, 0);
    expect(locked.value, true);
    await backEvent(tester, 'startBackGesture');
    await backEvent(tester, 'commitBackGesture');
    await tester.pumpAndSettle();
    expect(releases, 1);
    expect(find.text('detail'), findsOneWidget);
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'updateBackGestureProgress', progress: .5);
    locked.value = true;
    await tester.pump();
    await backEvent(tester, 'commitBackGesture');
    await tester.pumpAndSettle();
    expect(releases, 1);
    expect(find.text('detail'), findsOneWidget);
    expect(Get.key.currentState!.userGestureInProgress, false);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(releases, 2);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    await closeApp(tester);
    locked.dispose();
  });

  testWidgets('LocalHistoryEntry takes one back without dismissing its route', (
    tester,
  ) async {
    var removed = 0;
    await mount(tester, home);
    PiliRoute.open(
      () => const PiliPageSurface(child: Text('layer')),
      routeName: '/layer',
    );
    await tester.pumpAndSettle();
    ModalRoute.of(tester.element(find.text('layer')))!
        .addLocalHistoryEntry(LocalHistoryEntry(onRemove: () => removed++));
    await tester.pumpAndSettle();
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'updateBackGestureProgress', progress: .45);
    await backEvent(tester, 'cancelBackGesture');
    expect(removed, 0);
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'commitBackGesture');
    await tester.pumpAndSettle();
    expect(removed, 1);
    expect(find.text('layer'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('dialog cancels and commits; page and result stay independent', (
    tester,
  ) async {
    await mount(tester, home);
    var resolved = false;
    showPiliDialog<int>(
      context: tester.element(find.text('home')),
      builder: (context) =>
          const PiliAlert(title: Text('confirm'), content: Text('details')),
    ).then((_) => resolved = true);
    await tester.pumpAndSettle();
    expect(find.text('details'), findsOneWidget);
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'updateBackGestureProgress', progress: .45);
    await backEvent(tester, 'cancelBackGesture');
    await tester.pumpAndSettle();
    expect(resolved, false);
    expect(await backEvent(tester, 'startBackGesture'), true);
    await backEvent(tester, 'updateBackGestureProgress', progress: .6);
    await backEvent(tester, 'commitBackGesture');
    await tester.pumpAndSettle();
    expect(resolved, true);
    expect(find.text('details'), findsNothing);
    expect(find.text('home'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets(
    'reduced motion skips visual progress but preserves cancellation',
    (tester) async {
      await mount(tester, home, reduce: true);
      PiliRoute.open(
        () => const PiliPageSurface(child: Text('next')),
        routeName: '/second',
      );
      await tester.pump();
      final route = ModalRoute.of(tester.element(find.text('next')))!;
      expect(route.animation!.isCompleted, isTrue);
      expect(await backEvent(tester, 'startBackGesture'), true);
      await backEvent(tester, 'updateBackGestureProgress', progress: .8);
      expect(route.animation!.value, 1);
      await backEvent(tester, 'cancelBackGesture');
      expect(find.text('next'), findsOneWidget);
      await backEvent(tester, 'startBackGesture');
      await backEvent(tester, 'commitBackGesture');
      await tester.pump();
      expect(find.text('home'), findsOneWidget);
      expect(find.text('next'), findsNothing);
      await closeApp(tester);
    },
  );

  testWidgets(
    'a second system swipe during settle cannot pop through two pages',
    (tester) async {
      await mount(tester, home);
      for (final name in ['middle', 'top']) {
        PiliRoute.open(
          () => PiliPageSurface(child: Text(name)),
          routeName: '/$name',
        );
        await tester.pumpAndSettle();
      }
      expect(await backEvent(tester, 'startBackGesture'), true);
      await backEvent(tester, 'updateBackGestureProgress', progress: .32);
      await backEvent(tester, 'commitBackGesture');
      expect(Get.key.currentState!.userGestureInProgress, true);
      expect(await backEvent(tester, 'startBackGesture', edge: 1), true);
      await backEvent(
        tester,
        'updateBackGestureProgress',
        progress: .92,
        edge: 1,
      );
      await backEvent(tester, 'commitBackGesture', edge: 1);
      await tester.pumpAndSettle();
      expect(find.text('middle'), findsOneWidget);
      expect(Get.key.currentState!.userGestureInProgress, false);
      expect(await backEvent(tester, 'startBackGesture'), true);
      await backEvent(tester, 'commitBackGesture');
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      await closeApp(tester);
    },
  );

  testWidgets(
    'a new route during a drag restores the covered page without popping either',
    (tester) async {
      await mount(tester, home);
      PiliRoute.open(
        () => const PiliPageSurface(child: Text('underneath')),
        routeName: '/underneath',
      );
      await tester.pumpAndSettle();
      final previous = ModalRoute.of(tester.element(find.text('underneath')))!;
      expect(await backEvent(tester, 'startBackGesture'), true);
      await backEvent(tester, 'updateBackGestureProgress', progress: .8);
      PiliRoute.open(
        () => const PiliPageSurface(child: Text('covering')),
        routeName: '/covering',
      );
      await tester.pump();
      await backEvent(tester, 'commitBackGesture');
      await tester.pumpAndSettle();
      expect(find.text('covering'), findsOneWidget);
      expect(previous.animation!.value, 1);
      expect(Get.key.currentState!.userGestureInProgress, false);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('underneath'), findsOneWidget);
      await closeApp(tester);
    },
  );
}
