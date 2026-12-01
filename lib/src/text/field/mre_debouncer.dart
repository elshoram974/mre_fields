import 'dart:async';

import 'package:flutter/foundation.dart';

/// Delays an action until [duration] has elapsed without another call.
///
/// Used inside `MRETextField` for `onChangedDebounced`, or standalone for
/// search inputs and live validation:
///
/// {@example /doc/snippets/text_field.dart#debounce}
///
/// Always call [dispose] when the owning state is disposed.
///
/// {@category Fields}
class MREDebouncer {
  /// Creates a debouncer with [duration].
  MREDebouncer({this.duration = defaultDuration});

  /// Default debounce delay (`300 ms`).
  static const Duration defaultDuration = Duration(milliseconds: 300);

  /// Inactivity delay before the latest action runs.
  Duration duration;

  Timer? _timer;
  bool _disposed = false;

  /// Whether a scheduled action is waiting to run.
  bool get isPending => _timer?.isActive ?? false;

  /// Cancels any pending call and schedules [action] after [duration].
  void run(VoidCallback action) {
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer(duration, () {
      if (!_disposed) {
        action();
      }
    });
  }

  /// Cancels any pending call without disposing the debouncer.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Cancels any pending call and ignores future [run] calls.
  void dispose() {
    _disposed = true;
    cancel();
  }
}
