import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import '../model/mre_otp_digits.dart';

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
