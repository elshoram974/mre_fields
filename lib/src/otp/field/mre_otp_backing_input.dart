import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import '../model/mre_otp_digits.dart';
import 'mre_otp_cell.dart';

/// The invisible input behind the cells of an `MREOtpField`.
///
/// It owns the keyboard, paste and the operating system's one-time-code
/// autofill (`AutofillHints.oneTimeCode`): the suggestion above the keyboard on
/// Android and iOS, and the password manager on desktop. It joins the nearest
/// [AutofillGroup], or makes one when the host has none.
@internal
class MREOtpBackingInput extends StatelessWidget {
  /// Creates the input for [controller] and [focusNode].
  const MREOtpBackingInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.length,
    required this.mode,
    required this.enabled,
    required this.readOnly,
    required this.autofocus,
    required this.autofillHints,
  });

  /// The code text.
  final TextEditingController controller;

  /// Focus of the input.
  final FocusNode focusNode;

  /// Number of characters in the code.
  final int length;

  /// Accepted characters.
  final MREOtpMode mode;

  /// Whether the user can type.
  final bool enabled;

  /// Whether the code can be read but not changed.
  final bool readOnly;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Autofill hints; ignored while the field is locked.
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final input = TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      keyboardType: mode == MREOtpMode.digitsOnly
          ? TextInputType.number
          : TextInputType.text,
      textDirection: TextDirection.ltr,
      autofillHints: enabled && !readOnly ? autofillHints : null,
      enableSuggestions: false,
      autocorrect: false,
      showCursor: false,
      inputFormatters: [MREOtpInputFormatter(length: length, mode: mode)],
      decoration: const InputDecoration(
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
    );
    return AutofillGroup.maybeOf(context) == null
        ? AutofillGroup(child: input)
        : input;
  }
}

/// Responsive LTR row of [MREOtpCell]s stacked over [MREOtpBackingInput].
@internal
class MREOtpCellsRow extends StatelessWidget {
  const MREOtpCellsRow({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.code,
    required this.length,
    required this.mode,
    required this.obscureText,
    required this.obscuringCharacter,
    required this.activeIndex,
    required this.hasError,
    required this.enabled,
    required this.readOnly,
    required this.autofocus,
    required this.cellWidth,
    required this.cellHeight,
    required this.spacing,
    required this.minSpacing,
    required this.borderRadius,
    required this.textStyle,
    required this.autofillHints,
    required this.onCellTap,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String code;
  final int length;
  final MREOtpMode mode;
  final bool obscureText;
  final String obscuringCharacter;
  final int activeIndex;
  final bool hasError;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final double cellWidth;
  final double cellHeight;
  final double spacing;
  final double minSpacing;
  final double borderRadius;
  final TextStyle? textStyle;
  final Iterable<String>? autofillHints;
  final ValueChanged<int> onCellTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : length * cellWidth + (length - 1) * spacing;
        var gap = spacing;
        var boxWidth = cellWidth;
        final needed = length * boxWidth + (length - 1) * gap;
        if (needed > maxW && length > 0) {
          gap = math.min(gap, minSpacing);
          final availableForCells = math.max(0.0, maxW - (length - 1) * gap);
          boxWidth = availableForCells / length;
        }

        return Stack(
          alignment: Alignment.centerLeft,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: IgnorePointer(
                  child: MREOtpBackingInput(
                    controller: controller,
                    focusNode: focusNode,
                    length: length,
                    mode: mode,
                    enabled: enabled,
                    readOnly: readOnly,
                    autofocus: autofocus,
                    autofillHints: autofillHints,
                  ),
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < length; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    MREOtpCell(
                      character: i < code.length
                          ? (obscureText ? obscuringCharacter : code[i])
                          : '',
                      isFocused: i == activeIndex,
                      hasError: hasError,
                      enabled: enabled,
                      width: boxWidth,
                      height: cellHeight,
                      borderRadius: borderRadius,
                      textStyle: textStyle,
                      onTap: () => onCellTap(i),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
