import 'package:PiliPlus/common/prism/controls.dart';
import 'package:PiliPlus/common/prism/preferences.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as p;

/// A Prism surface still supplies transparent Material to the specialized
/// media controls, drag handles and platform views lower in the tree.
class PiliPageSurface extends StatelessWidget {
  const PiliPageSurface({super.key, required this.child, this.color});
  final Widget child;
  final Color? color;
  @override
  Widget build(BuildContext context) => p.SurfaceScope(
    level: p.SurfaceLevel.page,
    child: p.Surface(
      color: color ?? Theme.of(context).scaffoldBackgroundColor,
      child: Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient:
                color != null ||
                    MediaQuery.highContrastOf(context) ||
                    !PrismOption.aurora.of(context)
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: const Alignment(.3, -.25),
                    colors: [
                      Theme.of(context).colorScheme.primary
                          .withValues(alpha: .10),
                      Theme.of(context).colorScheme.tertiary
                          .withValues(alpha: .055),
                      Colors.transparent,
                    ],
                  ),
          ),
          child: child,
        ),
      ),
    ),
  );
}

class PiliAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PiliAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.bottom,
    this.automaticallyImplyLeading = true,
    this.automaticallyImplyActions = true,
    this.primary = true,
    this.toolbarHeight,
    this.titleSpacing,
    this.centerTitle,
    this.backgroundColor,
    this.foregroundColor,
    this.systemOverlayStyle,
    this.titleTextStyle,
    this.shape,
    this.clipBehavior,
    this.flexibleSpace,
    this.elevation,
    this.scrolledUnderElevation,
    this.shadowColor,
    this.surfaceTintColor,
    this.iconTheme,
    this.actionsIconTheme,
    this.excludeHeaderSemantics = false,
    this.leadingWidth,
    this.toolbarTextStyle,
    this.forceMaterialTransparency = false,
    this.useDefaultSemanticsOrder = true,
    this.actionsPadding,
  });

  final Widget? leading;
  final Widget? title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool automaticallyImplyLeading;
  final bool automaticallyImplyActions;
  final bool primary;
  final double? toolbarHeight;
  final double? titleSpacing;
  final bool? centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final SystemUiOverlayStyle? systemOverlayStyle;
  final TextStyle? titleTextStyle;
  final ShapeBorder? shape;
  final Clip? clipBehavior;
  final Widget? flexibleSpace;
  final double? elevation;
  final double? scrolledUnderElevation;
  final Color? shadowColor;
  final Color? surfaceTintColor;
  final IconThemeData? iconTheme;
  final IconThemeData? actionsIconTheme;
  final bool excludeHeaderSemantics;
  final double? leadingWidth;
  final TextStyle? toolbarTextStyle;
  final bool forceMaterialTransparency;
  final bool useDefaultSemanticsOrder;
  final EdgeInsetsGeometry? actionsPadding;

  @override
  Size get preferredSize => Size.fromHeight(
    (toolbarHeight ?? kToolbarHeight) + (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appBar = theme.appBarTheme;
    final ink =
        foregroundColor ??
        appBar.foregroundColor ??
        theme.colorScheme.onSurface;
    final route = ModalRoute.of(context);
    final scaffold = Scaffold.maybeOf(context);
    final toolbar = toolbarHeight ?? kToolbarHeight;
    final height = toolbar + (primary ? MediaQuery.paddingOf(context).top : 0);
    Widget? first = leading;
    if (first == null && automaticallyImplyLeading) {
      if (scaffold?.hasDrawer ?? false) {
        first = PiliIconButton(
          icon: const Icon(Icons.menu),
          onPressed: scaffold!.openDrawer,
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
        );
      } else if (route?.impliesAppBarDismissal ?? false) {
        first = PiliIconButton(
          icon: Icon(
            route is PageRoute && route.fullscreenDialog
                ? Icons.close_rounded
                : Icons.arrow_back_rounded,
            color: ink,
          ),
          onPressed: () => Navigator.maybePop(context),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        );
      }
    }
    if (first != null && (leadingWidth != null || iconTheme != null)) {
      first = SizedBox(
        width: leadingWidth,
        child: IconTheme.merge(
          data: iconTheme ?? IconThemeData(color: ink),
          child: first,
        ),
      );
    }
    final right =
        actions ??
        [
          if (automaticallyImplyActions && (scaffold?.hasEndDrawer ?? false))
            PiliIconButton(
              icon: const Icon(Icons.menu),
              onPressed: scaffold!.openEndDrawer,
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            ),
        ];
    final style = titleTextStyle ?? toolbarTextStyle ?? appBar.titleTextStyle;
    Widget bar = SizedBox(
      height: height,
      child: toolbar == 0
          ? const SizedBox.shrink()
          : p.AppBar(
              leading: first,
              title: excludeHeaderSemantics && title != null
                  ? ExcludeSemantics(child: title!)
                  : title,
              centerTitle: centerTitle ?? appBar.centerTitle ?? false,
              actions: right.isEmpty
                  ? const []
                  : [
                      Padding(
                        padding:
                            actionsPadding ??
                            const EdgeInsetsDirectional.only(end: 4),
                        child: IconTheme.merge(
                          data: actionsIconTheme ?? IconThemeData(color: ink),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: right,
                          ),
                        ),
                      ),
                    ],
              titleSpacing: titleSpacing,
              toolbarHeight: toolbar,
              titleTextStyle:
                  style?.copyWith(color: style.color ?? ink) ??
                  (foregroundColor == null
                      ? null
                      : theme.textTheme.titleLarge?.copyWith(color: ink)),
              systemOverlayStyle:
                  systemOverlayStyle ?? appBar.systemOverlayStyle,
              clipBehavior: clipBehavior ?? Clip.hardEdge,
            ),
    );
    if (!primary) {
      bar = MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: bar,
      );
    }
    final flexible = flexibleSpace;
    final lower = bottom;
    final background = forceMaterialTransparency
        ? Colors.transparent
        : backgroundColor ??
              appBar.backgroundColor ??
              theme.colorScheme.surface;
    final raised =
        context
            .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()
            ?.isScrolledUnder ==
        true;
    final depth = (raised ? scrolledUnderElevation : null) ?? elevation ?? 0;
    return p.Surface(
      color: ElevationOverlay.applySurfaceTint(
        background,
        surfaceTintColor,
        depth,
      ),
      shape: shape,
      clipBehavior: clipBehavior ?? Clip.none,
      shadowColor: shadowColor,
      elevation: depth,
      child: Material(
        type: MaterialType.transparency,
        child: flexible == null
            ? Column(mainAxisSize: MainAxisSize.min, children: [bar, ?lower])
            : Stack(
                fit: StackFit.passthrough,
                children: [
                  flexible,
                  Align(alignment: Alignment.topCenter, child: bar),
                  if (lower != null)
                    Positioned(left: 0, right: 0, bottom: 0, child: lower),
                ],
              ),
      ),
    );
  }
}

class PiliCard extends StatelessWidget {
  const PiliCard({super.key, required this.child, this.shape, this.margin});
  final Widget child;
  final ShapeBorder? shape;
  final EdgeInsetsGeometry? margin;
  @override
  Widget build(BuildContext context) {
    final card = p.Card(
      padding: EdgeInsets.zero,
      shape: shape is OutlinedBorder ? shape as OutlinedBorder : null,
      child: Material(type: MaterialType.transparency, child: child),
    );
    return Padding(padding: margin ?? const EdgeInsets.all(4), child: card);
  }
}

class PiliListTile extends StatelessWidget {
  const PiliListTile({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.dense,
    this.enabled = true,
    this.selected = false,
    this.isThreeLine = false,
    this.onTap,
    this.onSecondaryTap,
    this.onLongPress,
    this.onTapUp,
    this.onSecondaryTapUp,
    this.contentPadding,
    this.minTileHeight,
    this.minLeadingWidth,
    this.tileColor,
    this.selectedColor,
    this.selectedTileColor,
    this.textColor,
    this.iconColor,
    this.titleTextStyle,
    this.visualDensity,
    this.safeArea = true,
    this.shape,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.enableFeedback,
    this.titleAlignment,
    this.internalAddSemanticForOnTap = false,
  });

  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final Widget? trailing;
  final bool? dense;
  final bool enabled;
  final bool selected;
  final bool isThreeLine;
  final VoidCallback? onTap;
  final VoidCallback? onSecondaryTap;
  final VoidCallback? onLongPress;
  final GestureTapUpCallback? onTapUp;
  final GestureTapUpCallback? onSecondaryTapUp;
  final EdgeInsetsGeometry? contentPadding;
  final double? minTileHeight;
  final double? minLeadingWidth;
  final Color? tileColor;
  final Color? selectedColor;
  final Color? selectedTileColor;
  final Color? textColor;
  final Color? iconColor;
  final TextStyle? titleTextStyle;
  final VisualDensity? visualDensity;
  final bool safeArea;
  final ShapeBorder? shape;
  final bool autofocus;
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChange;
  final bool? enableFeedback;
  final ListTileTitleAlignment? titleAlignment;
  final bool internalAddSemanticForOnTap;

  @override
  Widget build(BuildContext context) {
    final colors = p.Theme.of(context).colorScheme;
    final compact = dense == true || (visualDensity?.vertical ?? 0) < 0;
    final muted = colors.onSurface.withValues(alpha: .38);
    final accent = selectedColor ?? colors.primary;
    final text = !enabled
        ? muted
        : selected
        ? accent
        : textColor;
    final icon = !enabled
        ? muted
        : selected
        ? accent
        : iconColor;
    Widget style(Widget child, {bool small = false}) => DefaultTextStyle.merge(
      style:
          (small ? null : titleTextStyle) ??
          TextStyle(
            fontSize: compact ? (small ? 12 : 14) : null,
            color: small && enabled && !selected
                ? colors.onSurfaceVariant
                : text,
          ),
      child: child,
    );
    Widget? iconSlot(Widget? child) => child == null || icon == null
        ? child
        : IconTheme.merge(
            data: IconThemeData(color: icon),
            child: child,
          );
    final first = iconSlot(leading);
    final secondary = subtitle;
    final height =
        minTileHeight ??
        (isThreeLine
            ? 76.0
            : secondary == null
            ? (compact ? 48.0 : 54.0)
            : (compact ? 62.0 : 72.0));
    Widget row = p.ListRow(
      leading: first == null || minLeadingWidth == null
          ? first
          : ConstrainedBox(
              constraints: BoxConstraints(minWidth: minLeadingWidth!),
              child: first,
            ),
      title: style(title ?? const SizedBox.shrink()),
      subtitle: secondary == null ? null : style(secondary, small: true),
      trailing: iconSlot(trailing),
      horizontalTitleGap: compact ? 12 : 16,
      minVerticalPadding: compact ? 4 : 8,
      minHeight: height,
      alignment: titleAlignment == ListTileTitleAlignment.top
          ? p.ListRowAlignment.top
          : p.ListRowAlignment.center,
      padding:
          contentPadding ??
          const EdgeInsetsDirectional.symmetric(horizontal: 16),
    );
    if (!safeArea) {
      row = MediaQuery.removePadding(
        context: context,
        removeLeft: true,
        removeRight: true,
        child: row,
      );
    }
    return Semantics(
      selected: selected ? true : null,
      enabled: enabled,
      button: internalAddSemanticForOnTap && onTap != null ? true : null,
      child: p.Surface(
        color:
            (selected ? selectedTileColor : null) ??
            tileColor ??
            Colors.transparent,
        shape: shape,
        child: PiliPress(
          customBorder: shape,
          onTap: enabled ? onTap : null,
          onLongPress: enabled ? onLongPress : null,
          onTapUp: enabled ? onTapUp : null,
          onSecondaryTap: enabled ? onSecondaryTap : null,
          onSecondaryTapUp: enabled ? onSecondaryTapUp : null,
          enableFeedback: enableFeedback,
          canRequestFocus: enabled,
          focusNode: focusNode,
          autofocus: autofocus,
          onFocusChange: onFocusChange,
          child: row,
        ),
      ),
    );
  }
}

class PiliSwitchListTile extends StatelessWidget {
  const PiliSwitchListTile({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.dense,
    this.controlAffinity = ListTileControlAffinity.trailing,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? title, subtitle;
  final bool? dense;
  final ListTileControlAffinity controlAffinity;
  @override
  Widget build(BuildContext context) {
    final control = PiliSwitch(value: value, onChanged: onChanged);
    final first = controlAffinity == ListTileControlAffinity.leading;
    return MergeSemantics(
      child: PiliListTile(
        title: title,
        subtitle: subtitle,
        dense: dense,
        enabled: onChanged != null,
        onTap: () => onChanged?.call(!value),
        leading: first ? control : null,
        trailing: first ? null : control,
      ),
    );
  }
}

class PiliCheckboxListTile extends StatelessWidget {
  const PiliCheckboxListTile({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.secondary,
    this.dense,
  });
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final Widget? title, secondary;
  final bool? dense;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: PiliListTile(
      title: title,
      dense: dense,
      enabled: onChanged != null,
      onTap: () => onChanged?.call(value != true),
      leading: PiliCheckbox(value: value, onChanged: onChanged),
      trailing: secondary,
    ),
  );
}

class PiliDivider extends StatelessWidget {
  const PiliDivider({
    super.key,
    this.height,
    this.thickness,
    this.indent,
    this.endIndent,
    this.color,
    this.radius,
  });
  final double? height, thickness, indent, endIndent;
  final Color? color;
  final BorderRadiusGeometry? radius;
  @override
  Widget build(BuildContext context) {
    final hairline = p.Divider(height: height ?? 16, thickness: thickness ?? 0);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: indent ?? 0,
        end: endIndent ?? 0,
      ),
      child: color == null && radius == null
          ? hairline
          : SizedBox(
              height: height ?? 16,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color ?? p.Divider.colorOf(context),
                    borderRadius: radius,
                  ),
                  child: SizedBox(
                    height: (thickness ?? 0) == 0
                        ? 1 / MediaQuery.devicePixelRatioOf(context)
                        : thickness,
                    width: double.infinity,
                  ),
                ),
              ),
            ),
    );
  }
}
