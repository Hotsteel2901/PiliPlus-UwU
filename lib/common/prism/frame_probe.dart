import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Opt-in profile/debug diagnostics. Never logs routes, titles, URLs or account
/// data. Release builds and builds without the flag tree-shake this code.
void attachPiliFrameProbe() {
  if (kReleaseMode || !const bool.fromEnvironment('PILI_MOTION_LOG')) return;
  SchedulerBinding.instance.addTimingsCallback((frames) {
    for (final frame in frames) {
      debugPrintSynchronously(
        'PILI_FRAME ${frame.frameNumber} ${frame.buildDuration.inMicroseconds} '
        '${frame.rasterDuration.inMicroseconds} ${frame.totalSpan.inMicroseconds}',
      );
    }
  });
}
