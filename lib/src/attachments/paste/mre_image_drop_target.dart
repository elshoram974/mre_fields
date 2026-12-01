import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/mre_fields_theme.dart';
import '../model/mre_pasted_image.dart';
import 'drop_events_stub.dart'
    if (dart.library.js_interop) 'drop_events_web.dart';
import 'mre_image_paste_handler.dart';

/// Wraps an image-accepting field so dropped `MREPastedImage`s, `Uint8List`
/// payloads, and browser image files flow into [handler].
@internal
class MREImageDropTarget extends StatefulWidget {
  const MREImageDropTarget({
    super.key,
    required this.enabled,
    required this.handler,
    required this.child,
  });

  final bool enabled;
  final MREImagePasteHandler handler;
  final Widget child;

  @override
  State<MREImageDropTarget> createState() => _MREImageDropTargetState();
}

class _MREImageDropTargetState extends State<MREImageDropTarget> {
  static const double _hoverOverlayAlpha = 0.08;
  static const double _hoverBorderWidth = 2;

  VoidCallback? _stopWebDrop;
  bool _webHovering = false;

  @override
  void initState() {
    super.initState();
    _syncWebDrop();
  }

  @override
  void didUpdateWidget(MREImageDropTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.handler.behavior != widget.handler.behavior) {
      _syncWebDrop();
    }
  }

  @override
  void dispose() {
    _stopWebDrop?.call();
    super.dispose();
  }

  bool _containsGlobalPoint(double x, double y) {
    if (!mounted) return false;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return false;
    final topLeft = renderObject.localToGlobal(Offset.zero);
    return (topLeft & renderObject.size).contains(Offset(x, y));
  }

  void _syncWebDrop() {
    _stopWebDrop?.call();
    _stopWebDrop = null;
    if (_webHovering) {
      _webHovering = false;
    }
    if (!kIsWeb || !widget.enabled) return;

    _stopWebDrop = mreListenForDroppedImages(
      hitTest: _containsGlobalPoint,
      onHoverChanged: (hovering) {
        if (mounted && _webHovering != hovering) {
          setState(() => _webHovering = hovering);
        }
      },
      onImage: (dropped) {
        final normalized = widget.handler.behavior.imageFromBytes(
          dropped.bytes,
          dropped.mimeType,
        );
        widget.handler.accept(
          MREPastedImage(
            bytes: normalized.bytes,
            mimeType: normalized.mimeType,
            name: dropped.name,
          ),
        );
      },
    );
  }

  void _acceptPayload(Object data) {
    if (!widget.enabled) return;
    if (data is MREPastedImage) {
      final normalized = widget.handler.behavior.imageFromBytes(
        data.bytes,
        data.mimeType,
      );
      widget.handler.accept(
        MREPastedImage(
          bytes: normalized.bytes,
          mimeType: normalized.mimeType,
          name: data.name,
        ),
      );
    } else if (data is Uint8List) {
      widget.handler.accept(
        widget.handler.behavior.imageFromBytes(
          data,
          'application/octet-stream',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }
    final radius = MREFieldsTheme.of(context).fieldBorderRadius;
    final primary = Theme.of(context).colorScheme.primary;

    return DragTarget<Object>(
      onWillAcceptWithDetails: (details) =>
          widget.enabled &&
          (details.data is MREPastedImage || details.data is Uint8List),
      onAcceptWithDetails: (details) => _acceptPayload(details.data),
      builder: (context, candidates, _) {
        final hovering = _webHovering || candidates.isNotEmpty;
        if (!hovering) {
          return widget.child;
        }
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: _hoverOverlayAlpha),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: primary, width: _hoverBorderWidth),
          ),
          child: widget.child,
        );
      },
    );
  }
}
