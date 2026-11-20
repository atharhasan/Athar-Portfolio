import 'package:flutter/scheduler.dart';

/// Runs [action] at a point in the frame where reading render geometry
/// (`localToGlobal`, `size`) and mutating listenables is safe.
///
/// Scroll positions notify their listeners from inside layout — a viewport
/// applying new content dimensions is a scroll notification. Doing geometry
/// work there re-enters layout, and with enough listeners on a long page that
/// turns into a frame that never finishes. Anything triggered by a scroll
/// notification goes through here.
void whenFrameIsSafe(VoidCallback action) {
  final phase = SchedulerBinding.instance.schedulerPhase;
  if (phase == SchedulerPhase.idle || phase == SchedulerPhase.postFrameCallbacks) {
    action();
    return;
  }
  SchedulerBinding.instance.addPostFrameCallback((_) => action());
}
