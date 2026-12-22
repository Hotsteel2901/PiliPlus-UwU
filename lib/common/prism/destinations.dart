import 'dart:math' as math;

import 'package:PiliPlus/common/prism/preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as p;

typedef PiliDestination = ({String label, Widget icon});

/// Same routes, user ordering, reselect actions and live badges. The compact
/// non-floating preference remains a smaller, fixed navigation strip.
class PiliNavigation extends StatelessWidget {
  const PiliNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.floating,
    this.onSearch,
    required this.compact,
  });

  final List<PiliDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool floating;
  final VoidCallback? onSearch;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final items = [
      ...destinations,
      if (onSearch != null && PrismOption.quickSearch.of(context))
        (label: '搜索', icon: const Icon(Icons.search_rounded)),
    ];
    final count = items.length;
    void select(int index) {
      if (index == destinations.length) {
        onSearch?.call();
      } else {
        onSelected(index);
      }
    }

    final theme = p.Theme.of(context);
    final colors = theme.colorScheme;
    final tint = !media.highContrast && PrismOption.colorTrail.of(context)
        ? [colors.primary, colors.secondary, colors.tertiary][selectedIndex % 3]
        : colors.primary;
    final bounce =
        prismMotionAllowed(context) && PrismOption.bounce.of(context);
    Widget icon(int i) {
      final child = items[i].icon;
      if (!bounce || selectedIndex != i) return child;
      return TweenAnimationBuilder<double>(
        key: ValueKey(i),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 360),
        builder: (_, t, child) => Transform.translate(
          offset: Offset(0, -4 * math.sin(t * math.pi * 2) * (1 - t)),
          child: child,
        ),
        child: child,
      );
    }

    return p.Theme(
      data: theme.copyWith(colorScheme: colors.copyWith(primary: tint)),
      child: _bar(context, media, count, items, select, icon, tint),
    );
  }

  Widget _bar(
    BuildContext context,
    MediaQueryData media,
    int count,
    List<PiliDestination> items,
    ValueChanged<int> select,
    Widget Function(int) icon,
    Color tint,
  ) {
    final fits =
        count <= 5 &&
        media.size.width - media.padding.horizontal >= 48 * count + 40;
    final reduced =
        media.disableAnimations ||
        media.accessibleNavigation ||
        media.highContrast;
    if (floating && fits && !reduced && media.textScaler.scale(10) <= 15) {
      return SafeArea(
        top: false,
        bottom: false,
        child: p.NavigationDock(
          selectedIndex: selectedIndex,
          onSelected: select,
          destinations: [
            for (final (i, target) in items.indexed)
              p.NavigationDockDestination.custom(
                label: target.label,
                isAction: i == destinations.length,
                icon: icon(i),
              ),
          ],
        ),
      );
    }
    if (!compact && fits && media.textScaler.scale(12) <= 17) {
      return p.NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: select,
        destinations: [
          for (final (i, target) in items.indexed)
            p.NavigationDestination(label: target.label, icon: icon(i)),
        ],
      );
    }
    final colors = p.Theme.of(context).colorScheme;
    final space = media.size.width - media.padding.horizontal;
    final width = math.max(52.0, space / count);
    final height = math.max(60.0, media.textScaler.scale(12) + 46);
    return p.Surface(
      color: p.SurfaceLevel.floatingOf(colors).colorOf(colors),
      child: SafeArea(
        top: false,
        maintainBottomViewPadding: true,
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (index, target) in items.indexed)
                  SizedBox(
                    width: width,
                    height: height,
                    child: Semantics(
                      selected: selectedIndex == index,
                      button: true,
                      label: target.label,
                      child: p.PressRegion(
                        onTap: () => select(index),
                        overlay: p.PressRegion.pressOverlay,
                        shape: p.AppShape.all(16),
                        child: ExcludeSemantics(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconTheme.merge(
                                data: IconThemeData(
                                  size: 22,
                                  color: selectedIndex == index
                                      ? tint
                                      : colors.onSurfaceVariant,
                                ),
                                child: icon(index),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                target.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: selectedIndex == index
                                      ? tint
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PiliSidebar extends StatefulWidget {
  const PiliSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.expanded,
    required this.header,
    this.topInset = 0,
  });

  final List<PiliDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool expanded;
  final Widget header;
  final double topInset;
  @override
  State<PiliSidebar> createState() => _PiliSidebarState();
}

class _PiliSidebarState extends State<PiliSidebar> {
  static const _compactWidth = 72.0;
  static const _expandedWidth = 220.0;
  static const _expandDuration = Duration(milliseconds: 250);

  bool? _override;

  @override
  void didUpdateWidget(PiliSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded != oldWidget.expanded) {
      _override = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 640;
    final expanded = (_override ?? widget.expanded) && wide;
    final colors = p.Theme.of(context).colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _expandDuration;
    return p.Surface(
      color: p.SurfaceLevel.page.colorOf(colors),
      child: SafeArea(
        right: false,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: expanded ? _expandedWidth : _compactWidth),
          duration: duration,
          curve: Easing.standard,
          builder: (context, width, child) =>
              SizedBox(width: width, child: child),
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                if (widget.topInset > 0) SizedBox(height: widget.topInset),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: math.max(
                      0,
                      (constraints.maxHeight - widget.topInset) * .39,
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: widget.header,
                  ),
                ),
                Expanded(
                  child: p.NavigationSidebar(
                    destinations: [
                      for (final entry in widget.destinations)
                        p.SidebarDestination.custom(
                          label: entry.label,
                          icon: entry.icon,
                        ),
                    ],
                    selectedIndex: widget.selectedIndex,
                    expanded: expanded,
                    onSelected: widget.onSelected,
                    windowControls: const Size(_compactWidth, 0),
                    onToggle: wide
                        ? () => setState(() => _override = !expanded)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
