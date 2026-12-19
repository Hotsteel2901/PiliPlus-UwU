import 'dart:async';

import 'package:PiliPlus/common/prism/video_motion.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/routes/get_transition_mixin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// Get's fork hard-codes native Android zoom. A theme alone never reaches it.
/// Keep Get's middleware, bindings, arguments, disposal and RouteAware identity.
class PiliRoute<T> extends GetPageRoute<T> with prism.CardRouteMixin<T> {
  PiliRoute({
    required super.page,
    super.settings,
    super.routeName,
    super.binding,
    super.bindings,
    super.parameter,
    super.middlewares,
    this.liveFlight,
  });

  @override
  Widget buildCardPage(BuildContext context) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: buildContent(context),
  );

  final VideoFlight? liveFlight;
  late final VideoFlight? flight = switch (settings.arguments) {
    {VideoFlight.argument: final VideoFlight source} => source,
    _ => liveFlight,
  };

  static Route<dynamic> generate(RouteSettings settings) {
    final redirect = PageRedirect(settings: settings);
    while (redirect.needRecheck()) {}
    final page = redirect.isUnknown ? null : redirect.route;
    if (page == null) throw FlutterError('Unknown route: $settings');
    return PiliRoute<dynamic>(
      page: page.page,
      liveFlight: page.name == '/liveRoom' ? VideoFlight.take() : null,
      settings: redirect.settings,
      routeName: page.name,
      parameter: page.parameters,
      binding: page.binding,
      bindings: page.bindings,
      middlewares: page.middlewares,
    );
  }

  static Future<R?>? open<R>(
    Object page, {
    String? routeName,
    Object? arguments,
    Bindings? binding,
    bool preventDuplicates = true,
  }) {
    final type = page.runtimeType;
    var name = (routeName ?? '/$type').replaceAll('() => ', '');
    if (!name.startsWith('/')) name = '/$name';
    name = Uri.tryParse(name)?.toString() ?? name;
    if (preventDuplicates && Get.currentRoute == name) return null;
    return Get.key.currentState?.push<R>(
      PiliRoute<R>(
        page: page is GetPageBuilder ? page : () => page as Widget,
        routeName: name,
        settings: RouteSettings(name: name, arguments: arguments),
        binding: binding,
      ),
    );
  }

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) {
    // The source must not slide out from under the shared poster.
    if (nextRoute is PiliRoute && nextRoute.flight != null) return false;
    return super.canTransitionTo(nextRoute);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    if (flight case final source?) {
      return VideoPageTransition(
        flight: source,
        animation: animation,
        child: child,
      );
    }
    if (Get.defaultTransition != Transition.native ||
        Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS) {
      return GetPageRouteTransitionMixin.buildPageTransitions<T>(
        this,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    return super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }

  @override
  TickerFuture settleTo(double target, {double? velocity}) {
    // Prism uses physics simulations rather than a duration. Bypass the
    // simulation too: hidden transitions must not leave the navigator busy.
    final media = navigator?.context
        .getInheritedWidgetOfExactType<MediaQuery>();
    if (media?.data.disableAnimations ??
        WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .disableAnimations) {
      return target == 0
          ? controller!.animateBack(0, duration: Duration.zero)
          : controller!.animateTo(1, duration: Duration.zero);
    }
    return super.settleTo(target, velocity: velocity);
  }

  @override
  void handleCancelBackGesture() {
    // Flutter balances didStartUserGesture. Replace only its linear forward
    // animation: settle from the current finger location with Prism's spring.
    super.handleCancelBackGesture();
    if (isCurrent && controller?.isCompleted == false) settleTo(1);
  }

  void restoreCoveredPage() {
    final current = controller;
    if (current != null && !current.isCompleted && !current.isAnimating) {
      current.value = current.upperBound;
    }
  }

  @override
  void dispose() {
    flight?.dispose();
    super.dispose();
  }
}

typedef _Preview = ({ModalRoute<dynamic> route, double progress, bool left});

/// Flutter calls all predictive gesture observers, not just the first. This
/// owner tracks the actual top route (including popup and gallery routes).
class PiliBackObserver extends NavigatorObserver with WidgetsBindingObserver {
  PiliBackObserver({this.overlayIsOpen, this.onOverlayBack});
  final Future<bool> Function()? onOverlayBack;
  final bool Function()? overlayIsOpen;
  final preview = ValueNotifier<_Preview?>(null);
  Route<dynamic>? _top;
  ModalRoute<dynamic>? _gesture;
  bool _guarded = false;
  bool _overlayGesture = false;
  final _interrupted = Expando<bool>();
  bool _attached = false;
  bool _reduce = false;
  bool _localPending = false;

  void attach() {
    if (_attached) return;
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
  }

  void detach() {
    if (!_attached) return;
    _attached = false;
    WidgetsBinding.instance.removeObserver(this);
    handleCancelBackGesture();
  }

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    _top = topRoute;
    if (_gesture != null && _gesture != topRoute) {
      // Closing a drag while Navigator is mutating its history can re-enter
      // observers. Balance it after that mutation, never popping the new UI.
      final original = _gesture;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (original == _gesture && original != _top) handleCancelBackGesture();
      });
    }
    if (topRoute is ModalRoute && _interrupted[topRoute] == true) {
      _interrupted[topRoute] = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (topRoute.isCurrent &&
            topRoute.navigator != null &&
            topRoute.animation?.isCompleted == false) {
          topRoute.handleUpdateBackGestureProgress(progress: 1);
        }
      });
    }
  }

  bool get _obscured => overlayIsOpen?.call() ?? false;

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    final top = _top;
    // Returning false during a previous gesture's settle makes the framework
    // fall back to handlePopRoute on commit, accidentally popping two pages.
    if (_gesture != null) {
      handleCancelBackGesture();
      return true;
    }
    if (_localPending || navigator?.userGestureInProgress == true) return true;
    if (top is! ModalRoute ||
        !top.isCurrent ||
        top.navigator != navigator ||
        top.animation?.isCompleted != true) {
      return false;
    }
    _overlayGesture = _obscured;
    final guarded =
        _overlayGesture ||
        top.popDisposition == RoutePopDisposition.doNotPop ||
        top.willHandlePopInternally;
    if (!guarded &&
        (top.isFirst || top.popDisposition != RoutePopDisposition.pop)) {
      return false;
    }
    _gesture = top;
    _guarded = guarded;
    final context = top.subtreeContext;
    _reduce =
        context != null &&
        MediaQuery.maybeOf(context)?.disableAnimations == true;
    if (_guarded || _reduce) {
      _updatePreview(top, backEvent);
    } else {
      top.handleStartBackGesture(progress: _value(backEvent));
    }
    return true;
  }

  // Never let progress alone dismiss a route, even at 100%.
  static double _value(PredictiveBackEvent event) =>
      (1 - event.progress).clamp(.0001, 1.0);

  void _updatePreview(ModalRoute<dynamic> route, PredictiveBackEvent event) {
    if (!_guarded || _reduce) return;
    preview.value = (
      route: route,
      progress: event.progress.clamp(0.0, 1.0),
      left: event.swipeEdge == SwipeEdge.left,
    );
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) {
    final route = _gesture;
    if (route == null || !route.isCurrent) return;
    if (_guarded || _reduce) {
      _updatePreview(route, backEvent);
    } else {
      route.handleUpdateBackGestureProgress(progress: _value(backEvent));
    }
  }

  @override
  void handleCancelBackGesture() {
    final route = _gesture;
    _gesture = null;
    preview.value = null;
    if (route == null || _guarded || _reduce) return;
    if (route.navigator != null) {
      if (route.isActive && !route.isCurrent) {
        // Flutter does not restore a non-current route's partial progress.
        // Resolve the underlying page before the covering popup animates in.
        if (route is PiliRoute) {
          route.restoreCoveredPage();
        } else {
          _interrupted[route] = true;
        }
      }
      route.handleCancelBackGesture();
    }
  }

  Future<void> _commitLocal(
    ModalRoute<dynamic> route,
    NavigatorState nav,
  ) async {
    _localPending = true;
    try {
      if (_overlayGesture && (await onOverlayBack?.call() ?? false)) return;
      if (nav.mounted && route.isCurrent && _top == route) {
        await nav.maybePop();
      }
    } finally {
      _localPending = false;
    }
  }

  @override
  void handleCommitBackGesture() {
    final route = _gesture;
    if (route == null) return;
    final blockedNow =
        _obscured ||
        route.popDisposition == RoutePopDisposition.doNotPop ||
        route.willHandlePopInternally;
    if (!route.isCurrent ||
        route != _top ||
        _overlayGesture != _obscured ||
        blockedNow != _guarded) {
      handleCancelBackGesture();
      return;
    }
    _gesture = null;
    preview.value = null;
    final nav = route.navigator;
    if (nav == null) return;
    if (_guarded || _reduce) {
      // Let the existing SmartDialog monitor apply normal/block/ignore and
      // onBack exactly once. A pop of Navigator would skip these contracts.
      unawaited(_commitLocal(route, nav));
      return;
    }
    // Flutter 3.47.9's handleCommitBackGesture reverses from the upper
    // bound. Continue from the finger instead, balancing didStartUserGesture.
    final animation = route.animation!;
    var stopped = false;
    void stop(AnimationStatus status) {
      if (stopped || status.isAnimating) return;
      stopped = true;
      animation.removeStatusListener(stop);
      if (nav.mounted && nav.userGestureInProgress) nav.didStopUserGesture();
    }

    animation.addStatusListener(stop);
    nav.pop();
    stop(animation.status);
  }
}

/// A local action (unlock, selection, root tab) cannot expose another route.
class BackPreview extends StatelessWidget {
  const BackPreview({super.key, required this.observer, required this.child});

  final PiliBackObserver observer;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      ValueListenableBuilder(
        valueListenable: observer.preview,
        builder: (context, item, _) {
          if (item == null) return const SizedBox.shrink();
          final scheme = prism.Theme.of(context).colorScheme;
          return IgnorePointer(
            child: Align(
              alignment: item.left
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: ExcludeSemantics(
                child: Transform.translate(
                  offset: Offset(
                    (item.left ? 1 : -1) * (item.progress * 41 - 31),
                    0,
                  ),
                  child: Opacity(
                    opacity: item.progress,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.primaryContainer,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                          item.left
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ],
  );
}
