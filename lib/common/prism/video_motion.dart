import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:PiliPlus/common/prism/preferences.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

/// Identifies a mounted *card instance*, not a video. No global last-tap cache:
/// two asynchronous CID lookups may resolve in opposite order.
final _activationKey = Object();
final _pendingPress = Expando<_Activation>();
// Hit testing sends the same down event to the innermost forwarded card and
// to its parent dynamic. Only the card under the finger should compress.
final _handledDown = Expando<bool>();

class VideoPress extends StatefulWidget {
  const VideoPress({
    super.key,
    required this.identity,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.onDoubleTap,
    this.borderRadius,
    this.behavior,
    this.enabled = true,
    this.excludeFromSemantics = false,
  });

  final Object? identity;
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  final VoidCallback? onDoubleTap;
  final BorderRadius? borderRadius;
  final HitTestBehavior? behavior;
  final bool enabled;
  final bool excludeFromSemantics;

  @override
  State<VideoPress> createState() => _VideoPressState();
}

class _VideoPressState extends State<VideoPress>
    with SingleTickerProviderStateMixin {
  final _art = <_ArtworkState>{};
  final _boundary = GlobalKey();
  late final _scale = AnimationController.unbounded(
    vsync: this,
    value: 1,
    debugLabel: 'PiliPlus video press',
  );
  static final _down = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 190),
  );
  static final _up = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 300),
    bounce: 0.14,
  );
  int? _pointer;
  Offset? _origin;
  Alignment _contact = Alignment.center;
  bool _tactile = false;
  bool _reduce = false;
  int _generation = 0;
  _Activation? _activation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.disableAnimationsOf(context);
    if (_reduce || !TickerMode.valuesOf(context).enabled) _reset();
  }

  @override
  void didUpdateWidget(VideoPress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.identity != oldWidget.identity || !widget.enabled) {
      _generation++;
      _activation = null;
      _reset();
    }
  }

  void _reset() {
    _origin = null;
    _pointer = null;
    if (_scale.isAnimating || _scale.value != 1) _scale.value = 1;
  }

  void _moveTo(double end) {
    if (_reduce) return;
    final velocity = _scale.velocity;
    _scale.animateWith(
      SpringSimulation(
        end < 1 ? _down : _up,
        _scale.value,
        end,
        velocity,
        snapToEnd: true,
        tolerance: const Tolerance(distance: .0001, velocity: .001),
      ),
    );
  }

  void _start(PointerDownEvent e) {
    if (_pointer != null ||
        e.buttons != kPrimaryButton ||
        !widget.enabled ||
        _reduce) {
      return;
    }
    final event = e.original ?? e;
    if (_handledDown[event] == true) return;
    _handledDown[event] = true;
    _pointer = e.pointer;
    _origin = e.position;
    final size = context.size!;
    if (!size.isEmpty) {
      _contact = Alignment(
        (2 * e.localPosition.dx / size.width - 1).clamp(-1, 1),
        (2 * e.localPosition.dy / size.height - 1).clamp(-1, 1),
      );
    }
    _moveTo(.958);
  }

  void _move(PointerMoveEvent e) {
    if (_pointer != e.pointer) return;
    final slop = computeHitSlop(e.kind, MediaQuery.gestureSettingsOf(context));
    if ((e.position - _origin!).distanceSquared > slop * slop ||
        !(Offset.zero & context.size!).contains(e.localPosition)) {
      _end(e);
    }
  }

  void _end(PointerEvent e) {
    if (_pointer != e.pointer) return;
    _pointer = null;
    _origin = null;
    _moveTo(1);
  }

  void _activate() {
    if (!mounted || !widget.enabled || widget.onTap == null) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    if (_tactile) feedBack();
    _activation?.superseded = true;
    final activation = _Activation(this);
    if (route != null) {
      // Two cards on one page can resolve their CID requests out of order.
      // Only the newest unclaimed intent may navigate. A claimed flight still
      // needs its own origin for the return transition.
      final earlier = _pendingPress[route];
      if (earlier != null && !earlier.claimed) earlier.superseded = true;
      _pendingPress[route] = activation;
    }
    _activation = activation;
    runZoned<void>(
      widget.onTap!,
      zoneValues: {_activationKey: activation},
    );
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _tactile = PrismOption.tactile.of(context);
    final motion = prismMotionAllowed(context);
    final halo = motion && PrismOption.halo.of(context);
    final tilt = motion && PrismOption.tilt.of(context);
    final canPress =
        widget.enabled &&
        (widget.onTap != null ||
            widget.onLongPress != null ||
            widget.onDoubleTap != null);
    Widget result = prism.PressRegion(
      onTap: widget.enabled && widget.onTap != null ? _activate : null,
      overlay: prism.PressRegion.hoverOverlay,
      excludeFromSemantics: widget.excludeFromSemantics,
      shape: RoundedSuperellipseBorder(
        borderRadius: widget.borderRadius ?? prism.AppRadius.md,
      ),
      child: _VideoScope(owner: this, child: widget.child),
    );
    if (widget.onLongPress != null ||
        widget.onSecondaryTap != null ||
        widget.onDoubleTap != null) {
      result = GestureDetector(
        behavior: widget.behavior ?? HitTestBehavior.opaque,
        onLongPress: widget.enabled ? widget.onLongPress : null,
        onSecondaryTap: widget.enabled ? widget.onSecondaryTap : null,
        onDoubleTap: widget.enabled ? widget.onDoubleTap : null,
        excludeFromSemantics: widget.excludeFromSemantics,
        child: result,
      );
    }
    Widget card = RepaintBoundary(key: _boundary, child: result);
    if (halo || tilt) {
      final light = prism.Theme.of(context).colorScheme.primary;
      card = AnimatedBuilder(
        animation: _scale,
        child: card,
        builder: (context, child) {
          final depth = ((1 - _scale.value) / .042).clamp(0.0, 1.0);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .001)
              ..rotateY(tilt ? _contact.x * depth * .055 : 0)
              ..rotateX(tilt ? -_contact.y * depth * .055 : 0),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: widget.borderRadius ?? prism.AppRadius.md,
                gradient: !halo || depth == 0
                    ? null
                    : RadialGradient(
                        center: _contact,
                        radius: .85,
                        colors: [
                          light.withValues(alpha: .28 * depth),
                          light.withValues(alpha: 0),
                        ],
                      ),
              ),
              child: child,
            ),
          );
        },
      );
    }
    return Listener(
      behavior: widget.behavior ?? HitTestBehavior.opaque,
      onPointerDown: canPress ? _start : null,
      onPointerMove: _move,
      onPointerCancel: _end,
      onPointerUp: _end,
      child: ScaleTransition(
        scale: _scale,
        child: card,
      ),
    );
  }
}

class _VideoScope extends InheritedWidget {
  const _VideoScope({required this.owner, required super.child});
  final _VideoPressState owner;

  @override
  bool updateShouldNotify(_VideoScope oldWidget) => oldWidget.owner != owner;
}

/// Registers only covers beneath a card. Avatars, badges and emojis do not fly.
class VideoArtwork extends StatefulWidget {
  const VideoArtwork({
    super.key,
    required this.identity,
    required this.child,
    this.radius = prism.AppRadius.md,
  });

  final Object? identity;
  final BorderRadius radius;
  final Widget child;

  static Widget wrap(
    BuildContext context, {
    required Object? identity,
    required Widget child,
    required BorderRadius radius,
  }) => context.dependOnInheritedWidgetOfExactType<_VideoScope>() == null
      ? child
      : VideoArtwork(identity: identity, radius: radius, child: child);

  @override
  State<VideoArtwork> createState() => _ArtworkState();
}

class _ArtworkState extends State<VideoArtwork> {
  _VideoPressState? _owner;
  final boundary = GlobalKey();
  int revision = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = context
        .dependOnInheritedWidgetOfExactType<_VideoScope>()
        ?.owner;
    if (current == _owner) return;
    _owner?._art.remove(this);
    _owner = current;
    current?._art.add(this);
  }

  @override
  void didUpdateWidget(VideoArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.identity != widget.identity) revision++;
  }

  @override
  void dispose() {
    _owner?._art.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(key: boundary, child: widget.child);
}

class _Activation {
  _Activation(_VideoPressState state)
    : card = WeakReference(state),
      generation = state._generation;

  final WeakReference<_VideoPressState> card;
  final int generation;
  bool claimed = false;
  bool superseded = false;

  _VideoPressState? get live {
    final state = card.target;
    if (state == null ||
        !state.mounted ||
        state._generation != generation ||
        state._activation != this) {
      return null;
    }
    return state;
  }
}

RenderRepaintBoundary? _painted(GlobalKey key) {
  final element = key.currentContext;
  if (element == null || !element.mounted) return null;
  final box = element.findRenderObject();
  if (box is! RenderRepaintBoundary ||
      !box.attached ||
      !box.hasSize ||
      box.size.isEmpty) {
    return null;
  }
  return box;
}

Rect? _bounds(RenderBox? box, RenderObject? overlay) {
  if (box == null ||
      !box.attached ||
      !box.hasSize ||
      box.size.isEmpty ||
      overlay == null ||
      !overlay.attached) {
    return null;
  }
  final rect = MatrixUtils.transformRect(
    box.getTransformTo(overlay),
    Offset.zero & box.size,
  );
  return rect.isFinite && !rect.isEmpty ? rect : null;
}

/// Owned by exactly one pushed route. The snapshot is bounded independently
/// of display DPI, and neither it nor this object retains the feed/controller.
class VideoFlight {
  VideoFlight._(
    this._activation,
    this._art,
    this._revision,
    this.image,
    this.start,
    this.cardStart,
    this.radius,
    this.cardRadius,
  );

  static const argument = 'pili.video.flight';
  final _Activation _activation;
  final WeakReference<_ArtworkState> _art;
  final int _revision;
  final ui.Image image;
  final Rect start;
  final Rect cardStart;
  final BorderRadius radius;
  final BorderRadius cardRadius;
  final target = GlobalKey();
  bool _disposed = false;
  bool _posterRevealed = false;

  static bool get superseded =>
      (Zone.current[_activationKey] as _Activation?)?.superseded ?? false;

  static VideoFlight? take({bool replace = false}) {
    final token = Zone.current[_activationKey] as _Activation?;
    if (token == null || token.claimed) return null;
    token.claimed = true;
    final state = token.live;
    if (replace ||
        state == null ||
        state._reduce ||
        ModalRoute.of(state.context)?.isCurrent == false) {
      return null;
    }
    final overlay = Navigator.of(state.context).overlay?.context
        .findRenderObject();
    final card = _painted(state._boundary);
    final bounds = _bounds(card, overlay);
    if (card == null || bounds == null) return null;
    var surface = card;
    _ArtworkState? chosen;
    double area = 0;
    for (final art in state._art) {
      final box = _painted(art.boundary);
      if (box == null || !art.mounted) continue;
      final size = box.size;
      if (size.width * size.height > area) {
        chosen = art;
        surface = box;
        area = size.width * size.height;
      }
    }
    // MV chips, textual live-room buttons and failed/missing artwork are
    // legitimate entry points but must not stretch a text row as a poster.
    if (chosen == null) return null;
    final rect = _bounds(surface, overlay);
    if (rect == null ||
        !rect.overlaps(Offset.zero & MediaQuery.sizeOf(state.context))) {
      return null;
    }
    // Capture the actually decoded thumbnail (including local/offline covers).
    // A fresh network request here would flash a placeholder in both directions.
    try {
      final ratio = math.min(
        MediaQuery.devicePixelRatioOf(state.context),
        960 / surface.size.longestSide,
      );
      final image = surface.toImageSync(pixelRatio: ratio);
      return VideoFlight._(
        token,
        WeakReference(chosen),
        chosen.revision,
        image,
        rect,
        bounds,
        chosen.widget.radius,
        state.widget.borderRadius ?? prism.AppRadius.md,
      );
    } on Object {
      // Platform textures and detached/dirty layers need a page-only fallback.
      return null;
    }
  }

  (Rect, Rect)? currentSource(RenderObject? overlay, Size viewport) {
    final state = _activation.live;
    if (state == null || _disposed) return null;
    final art = _art.target;
    if (art == null ||
        !art.mounted ||
        art._owner != state ||
        art.revision != _revision) {
      return null;
    }
    final card = _bounds(_painted(state._boundary), overlay);
    final cover = _bounds(_painted(art.boundary), overlay);
    if (cover == null ||
        card == null ||
        !cover.overlaps(Offset.zero & viewport)) {
      return null;
    }
    return (cover, card);
  }

  void dispose() {
    if (!_disposed) image.dispose();
    _disposed = true;
  }
}

/// Clips the incoming page and the actual thumbnail independently. Both
/// directions use the same interpolation, including a mid-drag reversal.
class VideoPageTransition extends StatefulWidget {
  const VideoPageTransition({
    super.key,
    required this.animation,
    required this.flight,
    required this.child,
  });

  final Animation<double> animation;
  final VideoFlight flight;
  final Widget child;

  @override
  State<VideoPageTransition> createState() => _VideoPageTransitionState();
}

class _VideoPageTransitionState extends State<VideoPageTransition> {
  final _pageBox = GlobalKey();
  bool _arrived = false;
  bool _fallback = false;
  (Rect, Rect)? _returnSource;
  Rect? _player;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final overlay = Navigator.of(context).overlay?.context.findRenderObject();
    final flight = widget.flight;
    return AnimatedBuilder(
      animation: widget.animation,
      child: widget.child,
      builder: (context, child) {
        final t = widget.animation.value.clamp(0.0, 1.0);
        if (t == 1) {
          _arrived = true;
          _returnSource = null;
          _fallback = false;
        }
        final render = flight.target.currentContext?.findRenderObject();
        // Work in untransformed page coordinates. Re-measuring the transformed
        // player in overlay space creates a feedback loop on every animation tick.
        if (render is RenderBox) {
          _player =
              _bounds(render, _pageBox.currentContext?.findRenderObject()) ??
              _player;
        }
        if (_arrived && t < 1 && !_fallback) {
          _returnSource = flight.currentSource(overlay, size);
          _fallback = _returnSource == null || _player == null;
        }
        final source = _returnSource ?? (flight.start, flight.cardStart);
        final end =
            _player ?? Rect.fromLTWH(0, 0, size.width, size.width * 9 / 16);
        final fraction = t;
        final cover = Rect.lerp(source.$1, end, fraction)!;
        final page = Rect.lerp(source.$2, Offset.zero & size, fraction)!;
        final radius = BorderRadius.lerp(
          flight.radius,
          BorderRadius.zero,
          fraction,
        )!;
        // Do not use the artwork's often square top corners for the whole
        // surface. Keep the original silhouette at both ends of the flight.
        final lift = math.sin(math.pi * fraction);
        final pageRadius =
            BorderRadius.lerp(
              flight.cardRadius,
              BorderRadius.zero,
              fraction,
            )! +
            BorderRadius.circular(8 * lift);
        final reduced = MediaQuery.disableAnimationsOf(context);
        final simple = _fallback || reduced || end.width <= 0;
        final showImage = !simple && t < 1;
        // Anchor the page content to the same moving player instead of
        // revealing controls/text at their final position under a floating image.
        final scale = simple ? 1.0 : cover.width / end.width;
        final delta = simple
            ? Offset.zero
            : cover.topLeft - end.topLeft * scale;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (showImage && lift > 0)
              Positioned.fromRect(
                rect: page,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: RoundedSuperellipseBorder(
                        borderRadius: pageRadius,
                      ),
                      shadows: [
                        BoxShadow(
                          color: prism.Theme.of(context).colorScheme.shadow
                              .withValues(alpha: .14 * lift),
                          blurRadius: 15,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Opacity(
              key: const ValueKey('video-page-body'),
              opacity: reduced
                  ? 1
                  : _fallback
                  ? t
                  : Curves.easeOut.transform((fraction * 1.85).clamp(0.0, 1.0)),
              child: ClipRSuperellipse(
                clipper: _PageClip(page, pageRadius),
                clipBehavior: simple || t == 1 ? Clip.none : Clip.antiAlias,
                child: ColoredBox(
                  color: prism.Theme.of(context).scaffoldBackgroundColor,
                  child: Transform.translate(
                    offset: delta,
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.topLeft,
                      child: SizedBox.expand(key: _pageBox, child: child),
                    ),
                  ),
                ),
              ),
            ),
            if (showImage)
              Positioned.fromRect(
                rect: cover,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: ((1 - fraction) * 12).clamp(0.0, 1.0),
                      child: ClipRSuperellipse(
                        borderRadius: radius,
                        child: RawImage(image: flight.image, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PageClip extends CustomClipper<RSuperellipse> {
  const _PageClip(this.rect, this.radius);
  final Rect rect;
  final BorderRadius radius;

  @override
  RSuperellipse getClip(Size size) => radius.toRSuperellipse(rect);

  @override
  bool shouldReclip(_PageClip oldClipper) =>
      rect != oldClipper.rect || radius != oldClipper.radius;
}

/// Do not replace the shared poster with an uninitialised video texture.
/// The timeout only uncovers error/retry UI; it never controls playback.
class PlayerPoster extends StatefulWidget {
  const PlayerPoster({
    super.key,
    required this.flight,
    required this.firstFrame,
    this.hasVideoOutput,
    this.outputChanges,
  });
  final VideoFlight flight;
  final Future<void>? firstFrame;

  // media_kit completes firstFrame once per controller, not once per open.
  // A reused controller must also have decoded *this* source's output.
  final bool Function()? hasVideoOutput;
  final Stream<Object?>? outputChanges;

  @override
  State<PlayerPoster> createState() => _PlayerPosterState();
}

class _PlayerPosterState extends State<PlayerPoster> {
  bool _ready = false;
  Timer? _timeout;
  StreamSubscription<Object?>? _output;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    // Reparenting the player during rotation or PiP must not flash its
    // initial thumbnail after playback has already started.
    _ready = widget.flight._posterRevealed;
    if (!_ready) {
      _timeout = Timer(const Duration(seconds: 6), _reveal);
      _listen();
    }
  }

  void _listen() {
    _output?.cancel();
    _output = null;
    final generation = ++_generation;
    bool active() => mounted && !_ready && generation == _generation;
    void failed(Object error, StackTrace stack) {
      if (active()) _reveal();
    }

    widget.firstFrame?.then<void>(
      (_) {
        if (!active()) return;
        final changes = widget.outputChanges;
        if (changes == null || widget.hasVideoOutput?.call() != false) {
          _reveal();
          return;
        }
        _output = changes.listen(
          (_) {
            if (active() && widget.hasVideoOutput?.call() == true) _reveal();
          },
          onError: failed,
          onDone: () {
            if (active()) _reveal();
          },
        );
      },
      onError: failed,
    );
  }

  @override
  void didUpdateWidget(PlayerPoster oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ready &&
        (widget.firstFrame != oldWidget.firstFrame ||
            widget.outputChanges != oldWidget.outputChanges)) {
      _listen();
    }
  }

  void _reveal() {
    if (!mounted || _ready) return;
    _timeout?.cancel();
    _output?.cancel();
    _output = null;
    widget.flight._posterRevealed = true;
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _output?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: AnimatedOpacity(
        opacity: _ready ? 0 : 1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 130),
        child: RawImage(image: widget.flight.image, fit: BoxFit.cover),
      ),
    ),
  );
}
