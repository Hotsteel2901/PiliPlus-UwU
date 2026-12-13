import 'dart:math' as math;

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
    required this.compact,
  });

  final List<PiliDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool floating;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final count = destinations.length;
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
          onSelected: onSelected,
          destinations: [
            for (final target in destinations)
              p.NavigationDockDestination.custom(
                label: target.label,
                icon: target.icon,
              ),
          ],
        ),
      );
    }
    if (!compact && fits && media.textScaler.scale(12) <= 17) {
      return p.NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        destinations: [
          for (final target in destinations)
            p.NavigationDestination(label: target.label, icon: target.icon),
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
                for (final (index, target) in destinations.indexed)
                  SizedBox(
                    width: width,
                    height: height,
                    child: Semantics(
                      selected: selectedIndex == index,
                      button: true,
                      label: target.label,
                      child: p.PressRegion(
                        onTap: () => onSelected(index),
                        shape: p.AppShape.all(16),
                        child: ExcludeSemantics(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconTheme.merge(
                                data: IconThemeData(
                                  size: 22,
                                  color: selectedIndex == index
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                                child: target.icon,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                target.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: selectedIndex == index
                                      ? colors.primary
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
  });

  final List<PiliDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool expanded;
  final Widget header;
  @override
  State<PiliSidebar> createState() => _PiliSidebarState();
}

class _PiliSidebarState extends State<PiliSidebar> {
  bool? _override;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 640;
    final expanded = (_override ?? widget.expanded) && wide;
    final colors = p.Theme.of(context).colorScheme;
    return p.Surface(
      color: p.SurfaceLevel.page.colorOf(colors),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: expanded ? 220 : 72,
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight * .39,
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
                    windowControls: const Size(72, 0),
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
