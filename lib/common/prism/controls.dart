import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as p;

/// Map the host's per-control overrides. Do not flatten colors to their
/// enabled values: focused, disabled, selected and pressed are distinct.
p.ButtonStyle? _buttonStyle(
  ButtonStyle? source, {
  bool enabled = true,
  VisualDensity? density,
  Color? ink,
  Color? fill,
  Color? highlight,
}) {
  density ??= source?.visualDensity;
  if (source == null &&
      density == null &&
      ink == null &&
      fill == null &&
      highlight == null) {
    return null;
  }
  final states = <WidgetState>{if (!enabled) WidgetState.disabled};
  WidgetStateProperty<Color?>? fallback(
    WidgetStateProperty<Color?>? property,
    Color? color,
  ) => color == null
      ? property
      : WidgetStateProperty.resolveWith(
          (states) =>
              property?.resolve(states) ??
              (states.contains(WidgetState.disabled) ? null : color),
        );
  return p.ButtonStyle(
    foregroundColor: fallback(
      source?.foregroundColor ?? source?.iconColor,
      ink,
    ),
    backgroundColor: fallback(source?.backgroundColor, fill),
    overlayColor:
        source?.overlayColor ??
        (highlight == null
            ? null
            : WidgetStateProperty.resolveWith(
                (state) =>
                    state.contains(WidgetState.pressed) ? highlight : null,
              )),
    side: source?.side,
    shape: source?.shape?.resolve(states),
    textStyle: source?.textStyle?.resolve(states),
    padding: source?.padding?.resolve(states),
    minimumSize: source?.minimumSize?.resolve(states),
    maximumSize: source?.maximumSize?.resolve(states),
    fixedSize: source?.fixedSize?.resolve(states),
    iconSize: source?.iconSize?.resolve(states),
    visualDensity: density == null
        ? null
        : p.VisualDensity(
            horizontal: density.horizontal,
            vertical: density.vertical,
          ),
    tapTargetSize: switch (source?.tapTargetSize) {
      MaterialTapTargetSize.shrinkWrap => p.TapTargetSize.shrinkWrap,
      MaterialTapTargetSize.padded => p.TapTargetSize.padded,
      null => null,
    },
  );
}

enum _Kind { text, filled, tonal, outlined, elevated }

class PiliButton extends StatelessWidget {
  const PiliButton.text({
    super.key,
    required this.onPressed,
    this.style,
    required this.child,
  }) : _kind = _Kind.text,
       icon = null,
       iconAlignment = IconAlignment.start;
  const PiliButton.textIcon({
    super.key,
    required this.onPressed,
    this.style,
    this.icon,
    required Widget label,
    this.iconAlignment = IconAlignment.start,
  }) : _kind = _Kind.text,
       child = label;
  const PiliButton.filled({
    super.key,
    required this.onPressed,
    this.style,
    required this.child,
  }) : _kind = _Kind.filled,
       icon = null,
       iconAlignment = IconAlignment.start;
  const PiliButton.tonal({
    super.key,
    required this.onPressed,
    this.style,
    required this.child,
  }) : _kind = _Kind.tonal,
       icon = null,
       iconAlignment = IconAlignment.start;
  const PiliButton.outlined({
    super.key,
    required this.onPressed,
    this.style,
    required this.child,
  }) : _kind = _Kind.outlined,
       icon = null,
       iconAlignment = IconAlignment.start;
  const PiliButton.outlinedIcon({
    super.key,
    required this.onPressed,
    this.style,
    this.icon,
    required Widget label,
    this.iconAlignment = IconAlignment.start,
  }) : _kind = _Kind.outlined,
       child = label;
  const PiliButton.elevatedIcon({
    super.key,
    required this.onPressed,
    this.style,
    this.icon,
    required Widget label,
    this.iconAlignment = IconAlignment.start,
  }) : _kind = _Kind.elevated,
       child = label;

  final _Kind _kind;
  final Widget child;
  final Widget? icon;
  final IconAlignment iconAlignment;
  final VoidCallback? onPressed;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final tonal = _kind == _Kind.tonal;
    final scheme = p.Theme.of(context).colorScheme;
    final themed = switch (_kind) {
      _Kind.text => TextButtonTheme.of(context).style,
      _Kind.outlined => OutlinedButtonTheme.of(context).style,
      _Kind.elevated => ElevatedButtonTheme.of(context).style,
      _ => FilledButtonTheme.of(context).style,
    };
    final look = _buttonStyle(
      style?.merge(themed) ?? themed,
      enabled: onPressed != null,
      ink: tonal ? scheme.onSecondaryContainer : null,
      fill: tonal ? scheme.secondaryContainer : null,
    );
    final glyph = icon;
    final label = glyph == null
        ? child
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (iconAlignment == IconAlignment.start) glyph,
              Flexible(child: child),
              if (iconAlignment == IconAlignment.end) glyph,
            ],
          );
    return switch (_kind) {
      _Kind.text => p.TextButton(
        onPressed: onPressed,
        style: look,
        child: label,
      ),
      _Kind.outlined => p.OutlinedButton(
        onPressed: onPressed,
        style: look,
        child: label,
      ),
      _ => p.FilledButton(onPressed: onPressed, style: look, child: label),
    };
  }
}

class PiliIconButton extends StatelessWidget {
  const PiliIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.iconSize,
    this.padding,
    this.style,
    this.color,
    this.tooltip,
    this.highlightColor,
    this.visualDensity,
    this.outlined = false,
  });
  const PiliIconButton.outlined({
    super.key,
    required this.icon,
    required this.onPressed,
    this.iconSize,
    this.padding,
    this.style,
    this.color,
    this.tooltip,
    this.highlightColor,
    this.visualDensity,
  }) : outlined = true;

  final Widget icon;
  final VoidCallback? onPressed;
  final double? iconSize;
  final EdgeInsetsGeometry? padding;
  final ButtonStyle? style;
  final Color? color;
  final String? tooltip;
  final Color? highlightColor;
  final VisualDensity? visualDensity;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final defaults = IconButtonTheme.of(context).style;
    var effective = style?.merge(defaults) ?? defaults;
    if (outlined && effective?.side == null) {
      effective = (effective ?? const ButtonStyle()).copyWith(
        side: WidgetStatePropertyAll(
          BorderSide(color: p.Theme.of(context).colorScheme.outline),
        ),
      );
    }
    return p.IconButton(
      onPressed: onPressed,
      icon: icon,
      tooltip: tooltip,
      iconSize: iconSize,
      padding: padding,
      style: _buttonStyle(
        effective,
        density: visualDensity,
        ink: color,
        highlight: highlightColor,
        enabled: onPressed != null,
      ),
    );
  }
}

/// Use Prism's hit testing, focus overlays and input feedback. Secondary and
/// long presses remain separate recognizers so they never trigger navigation.
class PiliPress extends StatelessWidget {
  const PiliPress({
    super.key,
    this.child = const SizedBox.expand(),
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.onTapUp,
    this.onTapDown,
    this.onTapCancel,
    this.onSecondaryTapUp,
    this.customBorder,
    this.borderRadius,
    this.onFocusChange,
    this.mouseCursor,
    this.focusNode,
    this.overlayColor,
    this.enableFeedback = true,
    this.canRequestFocus = true,
    this.splashColor,
    this.hoverColor,
    this.focusColor,
    this.autofocus = false,
    this.statesController,
    this.onHover,
    this.splashFactory,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  final GestureTapUpCallback? onTapUp;
  final GestureTapDownCallback? onTapDown;
  final GestureTapCancelCallback? onTapCancel;
  final GestureTapUpCallback? onSecondaryTapUp;
  final ShapeBorder? customBorder;
  final BorderRadius? borderRadius;
  final ValueChanged<bool>? onFocusChange;
  final ValueChanged<bool>? onHover;
  final MouseCursor? mouseCursor;
  final FocusNode? focusNode;
  final WidgetStateProperty<Color?>? overlayColor;
  final bool? enableFeedback;
  final bool canRequestFocus;
  final bool autofocus;
  final Color? splashColor;
  final Color? focusColor;
  final Color? hoverColor;
  final WidgetStatesController? statesController;
  final InteractiveInkFeatureFactory? splashFactory;

  @override
  Widget build(BuildContext context) {
    final detailed =
        onTapUp != null || onTapDown != null || onTapCancel != null;
    final externalFocus = focusNode != null || autofocus;
    final states = statesController;
    final shape =
        customBorder ??
        RoundedSuperellipseBorder(
          borderRadius: borderRadius ?? p.AppRadius.md,
        );
    Widget content = child;
    if (onLongPress != null ||
        onSecondaryTap != null ||
        onSecondaryTapUp != null ||
        detailed) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: detailed ? onTap : null,
        onTapDown: onTapDown,
        onTapUp: onTapUp,
        onTapCancel: onTapCancel,
        onLongPress: onLongPress,
        onSecondaryTap: onSecondaryTap,
        onSecondaryTapUp: onSecondaryTapUp,
        child: content,
      );
    }
    final overlay =
        overlayColor ??
        (focusColor != null ||
                splashColor != null ||
                splashFactory == NoSplash.splashFactory
            ? WidgetStateProperty.resolveWith<Color?>((set) {
                if (set.contains(WidgetState.focused) && focusColor != null) {
                  return focusColor;
                }
                if (set.contains(WidgetState.pressed)) {
                  if (splashFactory == NoSplash.splashFactory) return null;
                  if (splashColor != null) return splashColor;
                }
                return p.PressRegion.pressOverlay.resolve(set);
              })
            : p.PressRegion.pressOverlay);
    content = p.PressRegion(
      onTap: onTap,
      onFocusChange: externalFocus ? null : onFocusChange,
      enableFeedback: enableFeedback ?? true,
      shape: shape,
      overlay: overlay,
      hoverColor: hoverColor,
      canRequestFocus: canRequestFocus && !externalFocus,
      mouseCursor: mouseCursor,
      onHover: states == null
          ? onHover
          : (value) {
              states.update(WidgetState.hovered, value);
              onHover?.call(value);
            },
      onPressedChanged: states == null
          ? null
          : (value) => states.update(WidgetState.pressed, value),
      child: content,
    );
    if (externalFocus) {
      return FocusableActionDetector(
        focusNode: focusNode,
        autofocus: autofocus,
        enabled: canRequestFocus,
        onFocusChange: onFocusChange,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => onTap?.call(),
          ),
        },
        child: content,
      );
    }
    return content;
  }
}

class PiliSwitch extends StatelessWidget {
  const PiliSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.thumbIcon,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final WidgetStateProperty<Icon?>? thumbIcon;
  @override
  Widget build(BuildContext context) {
    final label = thumbIcon?.resolve({
      if (value) WidgetState.selected,
    })?.semanticLabel;
    return p.Switch(value: value, onChanged: onChanged, semanticLabel: label);
  }
}

class PiliCheckbox extends StatelessWidget {
  const PiliCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.materialTapTargetSize,
    this.tristate = false,
    this.visualDensity,
  });
  final bool? value;
  final bool tristate;
  final ValueChanged<bool?>? onChanged;
  final MaterialTapTargetSize? materialTapTargetSize;
  final VisualDensity? visualDensity;
  @override
  Widget build(BuildContext context) {
    final callback = onChanged;
    final control = p.Checkbox(
      value: value,
      onChanged: callback == null || !tristate
          ? callback
          : (_) => callback(switch (value) {
              false => true,
              true => null,
              null => false,
            }),
    );
    return materialTapTargetSize == MaterialTapTargetSize.shrinkWrap ||
            visualDensity == VisualDensity.compact
        ? Align(widthFactor: .8, heightFactor: .8, child: control)
        : control;
  }
}

class PiliSlider extends StatelessWidget {
  const PiliSlider({
    super.key,
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.divisions,
    this.label,
    this.padding,
    this.secondaryTrackValue,
  });
  final double min;
  final double max;
  final double value;
  final double? secondaryTrackValue;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final int? divisions;
  final String? label;
  final EdgeInsetsGeometry? padding;
  @override
  Widget build(BuildContext context) {
    final range = max - min;
    final cached = secondaryTrackValue;
    final slider = p.Slider(
      min: min,
      max: range > 0 ? max : min + 1,
      value: value.clamp(min, range > 0 ? max : min).toDouble(),
      label: label,
      divisions: divisions != null && divisions! > 0 ? divisions : null,
      onChanged: range > 0 ? onChanged : null,
      onChangeEnd: onChangeEnd,
    );
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: cached == null || range <= 0
          ? slider
          : Stack(
              alignment: Alignment.center,
              children: [
                slider,
                PositionedDirectional(
                  start: 10,
                  end: 10,
                  bottom: 4,
                  child: ExcludeSemantics(
                    child: IgnorePointer(
                      child: p.LinearProgressIndicator(
                        value: ((cached - min) / range).clamp(0.0, 1.0),
                        minHeight: 2,
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
