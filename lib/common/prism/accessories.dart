import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as p;

/// Keep TabController, TabBarView and the horizontal-drag patch as one unit.
/// Plain groups use the native Prism picker. Rich/scrolling labels keep the
/// controller's animated indicator, accessibility, focus and auto-scrolling.
class PiliTabs extends StatelessWidget implements PreferredSizeWidget {
  const PiliTabs({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.isScrollable = false,
    this.dividerHeight,
    this.dividerColor,
    this.tabAlignment,
    this.padding,
    this.labelColor,
    this.labelStyle,
    this.indicator,
    this.unselectedLabelColor,
    this.overlayColor,
    this.splashFactory,
    this.indicatorPadding = EdgeInsets.zero,
    this.indicatorSize,
    this.indicatorWeight = 2,
    this.labelPadding,
    this.indicatorColor,
    this.splashBorderRadius,
  });
  final List<Widget> tabs;
  final TabController? controller;
  final ValueChanged<int>? onTap;
  final bool isScrollable;
  final double? dividerHeight;
  final Color? dividerColor;
  final TabAlignment? tabAlignment;
  final EdgeInsetsGeometry? padding;
  final Color? labelColor;
  final TextStyle? labelStyle;
  final Decoration? indicator;
  final Color? unselectedLabelColor;
  final WidgetStateProperty<Color?>? overlayColor;
  final InteractiveInkFeatureFactory? splashFactory;
  final EdgeInsetsGeometry indicatorPadding;
  final TabBarIndicatorSize? indicatorSize;
  final double indicatorWeight;
  final EdgeInsetsGeometry? labelPadding;
  final Color? indicatorColor;
  final BorderRadius? splashBorderRadius;

  @override
  Size get preferredSize => TabBar(
    tabs: tabs,
    indicatorWeight: indicatorWeight,
    indicator: indicator,
  ).preferredSize;

  @override
  Widget build(BuildContext context) {
    final binding = controller ?? DefaultTabController.maybeOf(context);
    final colors = p.Theme.of(context).colorScheme;
    final simple =
        binding != null &&
        binding.length == tabs.length &&
        tabs.length >= 2 &&
        tabs.length <= 4 &&
        !isScrollable &&
        onTap == null &&
        indicator == null &&
        labelColor == null &&
        labelStyle == null &&
        tabs.every(
          (item) => item is Tab && item.text != null && item.icon == null,
        );
    if (simple) {
      return SizedBox(
        height: preferredSize.height,
        child: Padding(
          padding:
              padding ??
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: ListenableBuilder(
            listenable: binding,
            builder: (context, _) => p.SegmentedControl<int>(
              size: p.TonalButtonSize.compact,
              stretches: true,
              value: binding.index,
              onChanged: binding.animateTo,
              segments: [
                for (final (i, tab) in tabs.indexed) (i, (tab as Tab).text!),
              ],
            ),
          ),
        ),
      );
    }
    final custom =
        indicator != null || indicatorColor != null || indicatorWeight != 2;
    return p.Surface.transparent(
      child: TabBar(
        tabs: tabs,
        controller: controller,
        onTap: onTap,
        isScrollable: isScrollable,
        dividerHeight: dividerHeight ?? 0,
        dividerColor: dividerColor,
        tabAlignment: tabAlignment,
        padding: padding,
        labelColor:
            labelColor ??
            (custom ? colors.primary : colors.onSecondaryContainer),
        labelStyle: labelStyle,
        indicator: custom
            ? indicator
            : ShapeDecoration(
                color: colors.secondaryContainer,
                shape: p.AppShape.full,
              ),
        unselectedLabelColor: unselectedLabelColor ?? colors.onSurfaceVariant,
        overlayColor: overlayColor,
        splashFactory: splashFactory,
        indicatorPadding: custom
            ? indicatorPadding
            : const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        indicatorSize:
            indicatorSize ?? (custom ? null : TabBarIndicatorSize.tab),
        indicatorWeight: indicatorWeight,
        labelPadding: labelPadding,
        indicatorColor: indicatorColor,
        splashBorderRadius: splashBorderRadius ?? p.AppRadius.full,
      ),
    );
  }
}

class PiliFab extends StatelessWidget {
  const PiliFab({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.heroTag,
    this.backgroundColor,
    this.foregroundColor,
  });
  final VoidCallback? onPressed;
  final Widget child;
  final String? tooltip;
  final Object? heroTag;
  final Color? backgroundColor, foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = p.Theme.of(context).colorScheme;
    final button = p.Surface(
      elevation: 3,
      color: backgroundColor ?? colors.primaryContainer,
      shape: p.AppShape.all(18),
      shadowColor: colors.onSurface.withValues(alpha: .12),
      child: SizedBox.square(
        dimension: 56,
        child: p.IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          icon: child,
          style: p.ButtonStyle.from(
            foregroundColor: foregroundColor ?? colors.onPrimaryContainer,
            shape: p.AppShape.all(18),
          ),
        ),
      ),
    );
    return heroTag == null ? button : Hero(tag: heroTag!, child: button);
  }
}

class PiliLinearProgress extends StatelessWidget {
  const PiliLinearProgress({
    super.key,
    this.value,
    this.minHeight,
    this.backgroundColor,
    this.borderRadius,
    this.color,
    this.valueColor,
    this.stopIndicatorColor,
    this.year2023,
  });
  final double? value;
  final double? minHeight;
  final Color? backgroundColor, color, stopIndicatorColor;
  final BorderRadiusGeometry? borderRadius;
  final Animation<Color?>? valueColor;
  final bool? year2023;
  @override
  Widget build(BuildContext context) {
    final theme = p.Theme.of(context);
    Widget bar(Color? ink) {
      Widget child = p.LinearProgressIndicator(
        value: value?.clamp(0.0, 1.0),
        backgroundColor: backgroundColor,
        minHeight: minHeight ?? 4,
      );
      if (ink != null) {
        child = p.Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(primary: ink),
          ),
          child: child,
        );
      }
      if (borderRadius != null) {
        child = ClipRRect(borderRadius: borderRadius!, child: child);
      }
      return Semantics(
        value: value == null ? null : '${(value! * 100).round()}%',
        child: child,
      );
    }

    final animation = valueColor;
    return animation == null
        ? bar(color)
        : AnimatedBuilder(
            animation: animation,
            builder: (_, _) => bar(animation.value ?? color),
          );
  }
}

class PiliActivity extends StatelessWidget {
  const PiliActivity({super.key, this.strokeWidth, this.valueColor});
  final double? strokeWidth;
  final Animation<Color?>? valueColor;
  @override
  Widget build(BuildContext context) {
    final animation = valueColor;
    final size = strokeWidth == null ? null : strokeWidth! * 10;
    if (animation == null) return p.ActivityIndicator(size: size);
    return AnimatedBuilder(
      animation: animation,
      builder: (_, _) =>
          p.ActivityIndicator(color: animation.value, size: size),
    );
  }
}

class PiliHint extends StatelessWidget {
  const PiliHint({
    super.key,
    required this.message,
    required this.child,
    this.preferBelow,
    this.excludeFromSemantics,
    this.verticalOffset,
  });
  final String? message;
  final Widget child;
  final bool? preferBelow, excludeFromSemantics;
  final double? verticalOffset;
  @override
  Widget build(BuildContext context) => message == null || message!.isEmpty
      ? child
      : p.Tooltip(
          message: message!,
          preferBelow: preferBelow ?? true,
          excludeFromSemantics: excludeFromSemantics ?? false,
          child: child,
        );
}

/// Register with Flutter RadioGroup so arrow-key traversal and selection
/// continue to work. Prism draws the indicator rather than a Material Radio.
class PiliRadioTile<T> extends StatefulWidget {
  const PiliRadioTile({
    super.key,
    required this.value,
    this.title,
    this.subtitle,
    this.dense,
    this.toggleable = false,
  });
  final T value;
  final Widget? title, subtitle;
  final bool? dense;
  final bool toggleable;
  @override
  State<PiliRadioTile<T>> createState() => _RadioTileState<T>();
}

class _RadioTileState<T> extends State<PiliRadioTile<T>> with RadioClient<T> {
  @override
  final focusNode = FocusNode();
  @override
  T get radioValue => widget.value;
  @override
  bool get tristate => widget.toggleable;
  @override
  bool get enabled => registry != null;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    registry = RadioGroup.maybeOf<T>(context);
  }

  void _toggle() {
    if (registry?.groupValue != widget.value) {
      registry?.onChanged(widget.value);
    } else if (widget.toggleable) {
      registry?.onChanged(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.value == registry?.groupValue;
    return MergeSemantics(
      child: Semantics(
        checked: active,
        inMutuallyExclusiveGroup: true,
        child: PiliListTile(
          title: widget.title,
          subtitle: widget.subtitle,
          dense: widget.dense,
          focusNode: focusNode,
          enabled: enabled,
          onTap: _toggle,
          leading: ExcludeFocus(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: p.Checkbox(
                  value: active,
                  isCircle: true,
                  onChanged: (_) => _toggle(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    registry = null;
    focusNode.dispose();
    super.dispose();
  }
}

class PiliExpansion extends StatefulWidget {
  const PiliExpansion({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
    this.initiallyExpanded = false,
    this.minTileHeight,
    this.dense,
    this.collapsedIconColor,
    this.iconColor,
  });
  final Widget title;
  final Widget? trailing;
  final List<Widget> children;
  final bool initiallyExpanded;
  final bool? dense;
  final Color? collapsedIconColor, iconColor;
  final double? minTileHeight;
  @override
  State<PiliExpansion> createState() => _ExpansionState();
}

class _ExpansionState extends State<PiliExpansion> {
  late bool open = widget.initiallyExpanded;
  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          expanded: open,
          child: PiliListTile(
            title: widget.title,
            trailing:
                widget.trailing ??
                AnimatedRotation(
                  turns: open ? .5 : 0,
                  duration: duration,
                  child: Icon(
                    Icons.expand_more,
                    color: open ? widget.iconColor : widget.collapsedIconColor,
                  ),
                ),
            minTileHeight: widget.minTileHeight,
            dense: widget.dense,
            onTap: () => setState(() => open = !open),
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: widget.children,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
