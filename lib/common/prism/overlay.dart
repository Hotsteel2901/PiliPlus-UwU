import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A SmartDialog is an OverlayEntry, not a PopupRoute. Without a PopScope
/// change on the root tab, Android may finish the Activity before the dialog
/// receives a back callback. Track the actual widget lifetime, never a toast
/// or an arbitrary delay. Several overlays may overlap during dismissal.
class PiliBackOverlay extends StatefulWidget {
  const PiliBackOverlay({super.key, required this.child});

  final Widget child;
  static final _visible = ValueNotifier<bool>(false);
  static ValueListenable<bool> get visible => _visible;
  static int _mounted = 0;

  static WidgetBuilder track(WidgetBuilder builder) =>
      (context) => PiliBackOverlay(child: builder(context));

  @override
  State<PiliBackOverlay> createState() => _PiliBackOverlayState();
}

class _PiliBackOverlayState extends State<PiliBackOverlay> {
  static void _change(int delta) {
    PiliBackOverlay._mounted += delta;
    assert(PiliBackOverlay._mounted >= 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PiliBackOverlay._visible.value = PiliBackOverlay._mounted > 0;
    });
  }

  @override
  void initState() {
    super.initState();
    _change(1);
  }

  @override
  void dispose() {
    _change(-1);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
