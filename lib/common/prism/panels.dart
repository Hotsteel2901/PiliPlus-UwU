import 'dart:math' as math;

import 'package:PiliPlus/common/prism/controls.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as p;

/// Preserve the caller's video/night theme without capturing a Navigator or
/// a route-scoped controller. The builder runs under the new modal route.
Widget _captured(BuildContext context, WidgetBuilder builder) {
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context).context,
  );
  return themes.wrap(
    Material(
      type: MaterialType.transparency,
      child: Builder(builder: builder),
    ),
  );
}

Future<T?> showPiliDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool? requestFocus,
}) => p.showFloatingDialog<T>(
  context: context,
  dismissible: barrierDismissible,
  requestFocus: requestFocus,
  child: _captured(context, builder),
);

class PiliDialog extends StatelessWidget {
  const PiliDialog({
    super.key,
    required this.child,
    this.constraints,
    this.clipBehavior,
  });
  final Widget child;
  final BoxConstraints? constraints;
  final Clip? clipBehavior;

  @override
  Widget build(BuildContext context) {
    final colors = p.Theme.of(context).colorScheme;
    final level = p.SurfaceLevel.floatingOf(colors);
    final size = MediaQuery.sizeOf(context);
    final inset = EdgeInsets.symmetric(
      horizontal: size.width < 400 ? 16 : 28,
      vertical: 20,
    );
    return AnimatedPadding(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      padding: MediaQuery.viewInsetsOf(context) + inset,
      child: MediaQuery.removeViewInsets(
        context: context,
        removeTop: true,
        removeBottom: true,
        removeLeft: true,
        removeRight: true,
        child: Center(
          child: ConstrainedBox(
            constraints:
                constraints ??
                const BoxConstraints(minWidth: 280, maxWidth: 460),
            child: p.SurfaceScope(
              level: level,
              child: p.Surface(
                color: level.colorOf(colors),
                clipBehavior: clipBehavior ?? Clip.antiAlias,
                shape: p.AppShape.all(p.AppCorner.alert),
                child: Material(type: MaterialType.transparency, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PiliAlert extends StatelessWidget {
  const PiliAlert({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.constraints,
    this.clipBehavior,
    this.titlePadding,
    this.contentPadding,
    this.actionsPadding,
    this.titleTextStyle,
  });
  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final BoxConstraints? constraints;
  final Clip? clipBehavior;
  final EdgeInsetsGeometry? titlePadding;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? actionsPadding;
  final TextStyle? titleTextStyle;
  @override
  Widget build(BuildContext context) {
    final heading = title;
    final body = content;
    final buttons = actions;
    // The native compact alert intrinsically measures its body. A lazy list,
    // video texture, viewport or LayoutBuilder must never be asked for that.
    if (heading is Text &&
        heading.data != null &&
        (body == null || body is Text) &&
        titleTextStyle == null &&
        constraints == null &&
        titlePadding == null &&
        actionsPadding == null &&
        (buttons?.length ?? 0) <= 3 &&
        MediaQuery.sizeOf(context).width >= 340 &&
        MediaQuery.textScalerOf(context).scale(16) <= 21) {
      return p.AlertDialog(
        title: heading.data!,
        actions: buttons,
        padding: contentPadding?.resolve(Directionality.of(context)),
        child: body,
      );
    }
    final theme = Theme.of(context);
    return PiliDialog(
      constraints: constraints,
      clipBehavior: clipBehavior,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (heading != null)
            Padding(
              padding: titlePadding ?? const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Semantics(
                header: true,
                namesRoute: true,
                child: DefaultTextStyle(
                  style: titleTextStyle ?? theme.textTheme.titleLarge!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  child: heading,
                ),
              ),
            ),
          if (body != null)
            Flexible(
              child: Padding(
                padding:
                    contentPadding ??
                    EdgeInsets.fromLTRB(20, heading == null ? 20 : 12, 20, 16),
                child: DefaultTextStyle(
                  style: theme.textTheme.bodyMedium!,
                  child: body is Text
                      ? SingleChildScrollView(child: body)
                      : body,
                ),
              ),
            ),
          if (buttons != null && buttons.isNotEmpty)
            Padding(
              padding:
                  actionsPadding ?? const EdgeInsets.fromLTRB(12, 2, 12, 12),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: buttons,
              ),
            ),
        ],
      ),
    );
  }
}

class PiliChoices extends StatelessWidget {
  const PiliChoices({
    super.key,
    this.title,
    required this.children,
    this.contentPadding,
    this.titlePadding,
    this.clipBehavior,
  });
  final Widget? title;
  final List<Widget> children;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? titlePadding;
  final Clip? clipBehavior;
  @override
  Widget build(BuildContext context) => PiliDialog(
    clipBehavior: clipBehavior,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final text?)
          Padding(
            padding: titlePadding ?? const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Semantics(
              header: true,
              child: DefaultTextStyle(
                style: Theme.of(context).textTheme.titleLarge!,
                child: text,
              ),
            ),
          ),
        Flexible(
          child: SingleChildScrollView(
            padding: contentPadding ?? const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    ),
  );
}

Future<T?> showPiliSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required bool isScrollControlled,
  required bool useSafeArea,
  BoxConstraints? constraints,
  Clip? clipBehavior,
  bool enableDrag = true,
  bool ownsDrag = false,
}) {
  final colors = p.Theme.of(context).colorScheme;
  final level = p.SurfaceLevel.floatingOf(colors);
  final body = _captured(context, builder);
  Widget sheet(BuildContext context) => p.SurfaceScope(
    level: level,
    child: p.Surface(
      color: level.colorOf(colors),
      clipBehavior: clipBehavior ?? Clip.antiAlias,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: ConstrainedBox(
        constraints: constraints ?? const BoxConstraints(maxWidth: 640),
        child: body,
      ),
    ),
  );
  if (p.ViewScope.isMobileOf(context) &&
      enableDrag &&
      !ownsDrag &&
      isScrollControlled &&
      useSafeArea) {
    return p.showSheet<T>(
      context: context,
      builder: sheet,
      props: p.SheetProps(
        backgroundColor: level.colorOf(colors),
        detents: const [.94],
      ),
    );
  }
  // Download/mention sheets already own a DraggableScrollableController, and
  // desktop sheets rely on ModalBottomSheetLayout sizing rather than a tight
  // full-height side sheet. Keep Flutter's modal sheet transport for both.
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    enableDrag: enableDrag,
    constraints: constraints,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: sheet,
  );
}

/// Keep the original typed result, null cancellation and custom entry widgets.
/// The stock Prism PopupMenu is string-only and cannot host sliders, badges
/// or multi-line bilingual entries, so use its own AnchoredPopupRoute.
Future<T?> _menu<T>({
  required BuildContext context,
  required Rect? Function() anchor,
  required List<PopupMenuEntry<T>> entries,
  required p.PopupPlacement placement,
  T? initialValue,
  bool? requestFocus,
  Color? color,
}) {
  final nav = Navigator.of(context);
  final colors = p.Theme.of(context).colorScheme;
  final level = p.SurfaceLevel.floatingOf(colors);
  final selected = initialValue == null
      ? -1
      : entries.indexWhere((item) => item.represents(initialValue));
  final size = MediaQuery.sizeOf(context);
  final maxHeight = math.max(48.0, size.height * .65);
  final maxWidth = math.min(312.0, math.max(48.0, size.width - 38));
  final offset = selected < 0
      ? 0.0
      : entries
            .take(selected)
            .fold<double>(0, (total, item) => total + item.height);
  final content = _captured(
    context,
    (context) => Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: MaterialLocalizations.of(context).popupMenuLabel,
      child: p.Surface(
        color: color ?? level.colorOf(colors),
        shape: p.AppShape.all(22),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
          child: _MenuScroll(
            offset: math.max(0, offset - maxHeight / 3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, entry) in entries.indexed)
                  if (index == selected)
                    Semantics(
                      selected: true,
                      child: p.Surface(
                        shape: p.AppShape.all(14),
                        color: colors.secondaryContainer.withValues(alpha: .64),
                        child: entry,
                      ),
                    )
                  else
                    entry,
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return nav.push(
    p.AnchoredPopupRoute<T>(
      builder: (_) => content,
      anchorOf: anchor,
      placement: placement,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      requestFocus: requestFocus,
      bareSource: true,
    ),
  );
}

class _MenuScroll extends StatefulWidget {
  const _MenuScroll({required this.offset, required this.child});
  final double offset;
  final Widget child;
  @override
  State<_MenuScroll> createState() => _MenuScrollState();
}

class _MenuScrollState extends State<_MenuScroll> {
  late final controller = ScrollController(initialScrollOffset: widget.offset);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: controller,
    padding: const EdgeInsets.all(6),
    child: widget.child,
  );
}

Future<T?> showPiliMenu<T>({
  required BuildContext context,
  required RelativeRect position,
  required List<PopupMenuEntry<T>> items,
  T? initialValue,
  bool? requestFocus,
}) => _menu<T>(
  context: context,
  entries: items,
  initialValue: initialValue,
  requestFocus: requestFocus,
  anchor: () => Rect.fromLTWH(position.left, position.top, 1, 1),
  placement: p.PopupPlacement.belowPoint,
);

class PiliMenuButton<T> extends StatelessWidget {
  const PiliMenuButton({
    super.key,
    required this.itemBuilder,
    this.initialValue,
    this.onSelected,
    this.child,
    this.icon,
    this.tooltip,
    this.requestFocus,
    this.color,
    this.padding = const EdgeInsets.all(8),
    this.position,
    this.borderRadius,
    this.iconSize,
    this.iconColor,
  });
  final PopupMenuItemBuilder<T> itemBuilder;
  final T? initialValue;
  final PopupMenuItemSelected<T>? onSelected;
  final Widget? child;
  final Widget? icon;
  final String? tooltip;
  final bool? requestFocus;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final PopupMenuPosition? position;
  final BorderRadius? borderRadius;
  final double? iconSize;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    Future<void> open() async {
      final items = itemBuilder(context);
      if (items.isEmpty) return;
      final overlay = Navigator.of(context).overlay!.context.findRenderObject();
      Rect? anchor() {
        if (!context.mounted || overlay == null || !overlay.attached) {
          return null;
        }
        final box = context.findRenderObject();
        if (box is! RenderBox || !box.attached || !box.hasSize) return null;
        return box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
      }

      final value = await _menu<T>(
        context: context,
        anchor: anchor,
        entries: items,
        initialValue: initialValue,
        requestFocus: requestFocus,
        color: color,
        placement: position == PopupMenuPosition.over
            ? p.PopupPlacement.overAnchorEnd
            : p.PopupPlacement.belowPoint,
      );
      if (value != null && context.mounted) onSelected?.call(value);
    }

    final label = tooltip ?? MaterialLocalizations.of(context).showMenuTooltip;
    return child == null
        ? PiliIconButton(
            icon: icon ?? const Icon(Icons.more_vert_rounded),
            onPressed: open,
            tooltip: label,
            padding: padding,
            iconSize: iconSize,
            color: iconColor,
          )
        : Semantics(
            button: true,
            label: label,
            child: PiliPress(
              onTap: open,
              borderRadius: borderRadius,
              child: child!,
            ),
          );
  }
}

class PiliMenuItem<T> extends PopupMenuItem<T> {
  const PiliMenuItem({
    super.key,
    super.value,
    super.onTap,
    super.enabled,
    super.height,
    super.padding,
    required super.child,
  });
  @override
  PopupMenuItemState<T, PiliMenuItem<T>> createState() => _ItemState<T>();
}

class _ItemState<T> extends PopupMenuItemState<T, PiliMenuItem<T>> {
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.enabled,
    child: p.PressRegion(
      shape: p.AppShape.all(14),
      overlay: p.PressRegion.pressOverlay,
      onTap: widget.enabled ? handleTap : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.height),
        child: Padding(
          padding:
              widget.padding ??
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: widget.enabled
                    ? p.Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).disabledColor,
              ),
              child: widget.child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    ),
  );
}
