import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import '../direction/text_direction.dart';
import 'mre_text_field.dart';
import 'mre_text_field_flags.dart';

/// What the hint changes about an `MRETextField` frame.
@internal
typedef MREHintLayout = ({
  InputDecoration decoration,
  TextDirection? direction,
  TextAlign align,
});

/// Resolves the hint's own direction and the field direction and alignment.
///
/// The hint follows the language it is written in, whatever the direction of
/// the field (an email field stays left to right, its Arabic hint still reads
/// right to left). An empty field with only a hint takes the hint direction.
@internal
MREHintLayout resolveMREHintLayout({
  required InputDecoration decoration,
  required MRETextField field,
  required MRETextFieldFlags flags,
}) {
  final hasText = flags.hasText;
  final align = field.textAlign ?? TextAlign.start;
  final hintText = decoration.hintText;
  final hintDirection =
      decoration.hintTextDirection ??
      (hintText == null ? null : detectStrongTextDirection(hintText));
  final direction =
      field.textDirection ??
      field.autofillKind?.defaultDirection ??
      flags.direction ??
      (hintText != null && !hasText ? hintDirection : null);

  // A fixed left/right alignment drags a hint of the other direction to the
  // wrong side. While empty, align from the start; the hint aligns to its own.
  final release =
      !hasText &&
      hintDirection != null &&
      direction != null &&
      hintDirection != direction &&
      ((align == TextAlign.left && direction == TextDirection.ltr) ||
          (align == TextAlign.right && direction == TextDirection.rtl));

  return (
    decoration: hintDirection == null
        ? decoration
        : decoration.copyWith(hintTextDirection: hintDirection),
    direction: direction,
    align: release ? TextAlign.start : align,
  );
}
