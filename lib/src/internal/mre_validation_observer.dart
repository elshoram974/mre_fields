import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Notifies [onChanged] after the frame whenever [value] changes.
///
/// Used by `MRE*FormField` widgets to report validation state changes (`String?`
/// error messages or `MREPasswordEvaluation` snapshots) without triggering host
/// `setState` calls synchronously during `FormField.builder`.
@internal
class MREValidationObserver<T> extends StatefulWidget {
  const MREValidationObserver({
    super.key,
    required this.value,
    required this.onChanged,
    required this.child,
    this.notifyInitial = false,
  });

  final T value;
  final ValueChanged<T>? onChanged;
  final Widget child;
  final bool notifyInitial;

  @override
  State<MREValidationObserver<T>> createState() =>
      _MREValidationObserverState<T>();
}

class _MREValidationObserverState<T> extends State<MREValidationObserver<T>> {
  late T _lastReported;

  @override
  void initState() {
    super.initState();
    _lastReported = widget.value;
    if (widget.notifyInitial && widget.onChanged != null) {
      _scheduleReport(widget.value);
    }
  }

  @override
  void didUpdateWidget(covariant MREValidationObserver<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _lastReported) {
      _lastReported = widget.value;
      if (widget.onChanged != null) {
        _scheduleReport(widget.value);
      }
    }
  }

  void _scheduleReport(T snapshot) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _lastReported == snapshot) {
        widget.onChanged?.call(snapshot);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
