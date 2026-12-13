import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

Widget selectMask(
  ColorScheme colorScheme,
  bool checked, {
  BorderRadiusGeometry borderRadius = Style.mdRadius,
}) {
  // Decorative only: a transparent selection mask must not swallow a hit
  // on the video artwork or expose a "deselect" action when not selected.
  return IgnorePointer(
    child: Builder(
      builder: (context) {
        final reduced = MediaQuery.disableAnimationsOf(context);
        return AnimatedOpacity(
          opacity: checked ? 1 : 0,
          duration: reduced ? Duration.zero : const Duration(milliseconds: 200),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              color: Colors.black.withValues(alpha: 0.6),
            ),
            child: AnimatedScale(
              scale: checked ? 1 : 0,
              duration: reduced
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colorScheme.surface.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.done_all_outlined,
                  color: colorScheme.primary,
                  semanticLabel: checked ? '已选择' : null,
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
