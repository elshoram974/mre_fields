import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import '../model/mre_pasted_image.dart';

/// Listens for browser file drag-and-drop events targeting the field bounds.
@internal
VoidCallback mreListenForDroppedImages({
  required bool Function(double x, double y) hitTest,
  required ValueChanged<bool> onHoverChanged,
  required ValueChanged<MREPastedImage> onImage,
}) {
  var active = true;
  var hovering = false;

  void setHover(bool next) {
    if (hovering == next || !active) return;
    hovering = next;
    onHoverChanged(next);
  }

  bool hasImageData(web.DataTransfer? data) {
    if (data == null) return false;
    final items = data.items;
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.kind == 'file' &&
          (item.type.isEmpty || item.type.startsWith('image/'))) {
        return true;
      }
    }
    return data.files.length > 0;
  }

  void onDragOver(web.Event event) {
    if (!active) return;
    final drag = event as web.DragEvent;
    final inside = hitTest(drag.clientX.toDouble(), drag.clientY.toDouble());
    if (!inside || !hasImageData(drag.dataTransfer)) {
      setHover(false);
      return;
    }
    drag.preventDefault();
    setHover(true);
  }

  void onDragLeave(web.Event event) {
    if (!active) return;
    final drag = event as web.DragEvent;
    if (!hitTest(drag.clientX.toDouble(), drag.clientY.toDouble())) {
      setHover(false);
    }
  }

  void onDrop(web.Event event) {
    if (!active) return;
    final drag = event as web.DragEvent;
    final inside = hitTest(drag.clientX.toDouble(), drag.clientY.toDouble());
    setHover(false);
    if (!inside) return;

    final data = drag.dataTransfer;
    if (data == null) return;
    final files = data.files;
    var handledAny = false;

    for (var i = 0; i < files.length; i++) {
      final file = files.item(i);
      if (file == null) continue;
      if (file.type.isNotEmpty && !file.type.startsWith('image/')) continue;
      handledAny = true;
      file.arrayBuffer().toDart.then((buffer) {
        if (!active) return;
        onImage(
          MREPastedImage(
            bytes: buffer.toDart.asUint8List(),
            mimeType: file.type,
            name: file.name,
          ),
        );
      });
    }
    if (handledAny) {
      drag.preventDefault();
    }
  }

  final overJs = onDragOver.toJS;
  final leaveJs = onDragLeave.toJS;
  final dropJs = onDrop.toJS;
  web.document.addEventListener('dragover', overJs);
  web.document.addEventListener('dragleave', leaveJs);
  web.document.addEventListener('drop', dropJs);

  return () {
    active = false;
    web.document.removeEventListener('dragover', overJs);
    web.document.removeEventListener('dragleave', leaveJs);
    web.document.removeEventListener('drop', dropJs);
  };
}
