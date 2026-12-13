import 'package:PiliPlus/common/prism/controls.dart';
import 'package:material_ui/material_ui.dart';

class ToolbarIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Icon icon;
  final bool selected;
  final String? tooltip;

  const ToolbarIconButton({
    super.key,
    this.onPressed,
    required this.icon,
    required this.selected,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return SizedBox(
      width: 36,
      height: 36,
      child: PiliIconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: icon,
        highlightColor: colorScheme.secondaryContainer,
        color: selected
            ? colorScheme.onSecondaryContainer
            : colorScheme.outline,
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          backgroundColor: WidgetStatePropertyAll(
            selected ? colorScheme.secondaryContainer : null,
          ),
        ),
      ),
    );
  }
}
