import 'package:flutter/foundation.dart';

import '../model/mre_pasted_image.dart';

/// Listens for browser file drag-and-drop events. No-op on non-web platforms.
@internal
VoidCallback mreListenForDroppedImages({
  required bool Function(double x, double y) hitTest,
  required ValueChanged<bool> onHoverChanged,
  required ValueChanged<MREPastedImage> onImage,
}) {
  return () {};
}
