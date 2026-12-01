import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../internal/mre_owned.dart';
import '../../theme/mre_fields_theme.dart';
import '../model/mre_otp_digits.dart';
import 'mre_otp_cell.dart';

/// One-time code / PIN input with always-LTR cells, full-code paste,
/// Arabic-Indic and Persian digit normalization, and OS SMS autofill.
///
/// Use `MREOtpFormField` inside a `Form` for validation, save, and reset.
///
/// {@example /doc/snippets/otp.dart#basic}
///
/// {@category OTP}
class MREOtpField extends StatefulWidget {
  /// Creates an OTP verification field.
  const MREOtpField({
    super.key,
    this.controller,
    this.initialValue,
    this.length = defaultLength,
    this.mode = MREOtpMode.digitsOnly,
    this.obscureText = false,
    this.obscuringCharacter = '•',
    this.labelText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onCompleted,
    this.focusNode,
    this.style,
    this.borderRadius,
    this.cellWidth = defaultCellWidth,
    this.cellHeight = defaultCellHeight,
    this.spacing = defaultSpacing,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.autofillHints = const [AutofillHints.oneTimeCode],
  }) : assert(length > 0, 'length must be positive.'),
       assert(
         obscuringCharacter.length == 1,
         'obscuringCharacter must be one character.',
       );

  /// Default number of code cells.
  static const int defaultLength = 6;

  /// Default preferred width of one cell in logical pixels.
  static const double defaultCellWidth = 48;

  /// Default height of one cell in logical pixels.
  static const double defaultCellHeight = 56;

  /// Default horizontal spacing between cells in logical pixels.
  static const double defaultSpacing = 8;

  static const double _minSpacing = 4;
  static const double _captionGap = 6;

  /// Optional controller holding the normalized OTP text.
  final TextEditingController? controller;

  /// Initial code when the field creates its own [controller].
  final String? initialValue;

  /// Number of code cells.
  final int length;

  /// Accepted character set.
  final MREOtpMode mode;

  /// Whether typed characters are masked with [obscuringCharacter].
  final bool obscureText;

  /// Single character shown when [obscureText] is true.
  final String obscuringCharacter;

  /// Optional label shown above the cells (follows ambient text direction).
  final String? labelText;

  /// Optional helper text shown below the cells.
  final String? helperText;

  /// Optional error message shown below the cells.
  final String? errorText;

  /// Called whenever the normalized code changes.
  final ValueChanged<String>? onChanged;

  /// Called when the code reaches [length] characters.
  final ValueChanged<String>? onCompleted;

  /// Optional focus node for the backing input.
  final FocusNode? focusNode;

  /// Text style inside each cell.
  final TextStyle? style;

  /// Corner radius override; falls back to [MREFieldsTheme.fieldBorderRadius].
  final double? borderRadius;

  /// Preferred width of each cell when space allows; shrinks automatically on
  /// narrow containers so the row never overflows.
  final double cellWidth;

  /// Height of each cell.
  final double cellHeight;

  /// Preferred gap between cells.
  final double spacing;

  /// Whether the user can interact with the field.
  final bool enabled;

  /// Whether the code can be read/copied without modification.
  final bool readOnly;

  /// Whether to request focus on mount.
  final bool autofocus;

  /// Autofill hints passed to the backing input.
  final Iterable<String>? autofillHints;

  @override
  State<MREOtpField> createState() => _MREOtpFieldState();
}

class _MREOtpFieldState extends State<MREOtpField> {
  late MREOwned<TextEditingController> _controller;
  late MREOwned<FocusNode> _focusNode;
  String _previousText = '';
  String? _lastCompleted;

  TextEditingController get _text => _controller.value;
  FocusNode get _focus => _focusNode.value;

  @override
  void initState() {
    super.initState();
    _controller = MREOwned(widget.controller, () {
      final normalized = widget.initialValue == null
          ? ''
          : mreNormalizeOtpInput(
              widget.initialValue!,
              length: widget.length,
              mode: widget.mode,
            );
      return TextEditingController(text: normalized);
    });
    _focusNode = MREOwned(widget.focusNode, FocusNode.new);
    _previousText = _text.text;
    if (_previousText.length == widget.length) {
      _lastCompleted = _previousText;
    }
    _text.addListener(_handleChanged);
    _focus.addListener(_handleFocus);
  }

  @override
  void didUpdateWidget(MREOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _text.removeListener(_handleChanged);
      final old = _controller;
      _controller = MREOwned(widget.controller, TextEditingController.new);
      _previousText = _text.text;
      _text.addListener(_handleChanged);
      old.disposeAfterFrame();
    }
    if (widget.focusNode != oldWidget.focusNode) {
      _focus.removeListener(_handleFocus);
      final oldFocus = _focusNode;
      _focusNode = MREOwned(widget.focusNode, FocusNode.new);
      _focus.addListener(_handleFocus);
      oldFocus.disposeAfterFrame();
    }
  }

  @override
  void dispose() {
    _text.removeListener(_handleChanged);
    _focus.removeListener(_handleFocus);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocus() {
    if (mounted) setState(() {});
  }

  void _handleChanged() {
    final current = mreNormalizeOtpInput(
      _text.text,
      length: widget.length,
      mode: widget.mode,
    );
    if (current != _text.text) {
      _text.value = TextEditingValue(
        text: current,
        selection: TextSelection.collapsed(offset: current.length),
      );
      return;
    }
    if (mounted) setState(() {});
    if (current == _previousText) {
      return;
    }
    _previousText = current;
    widget.onChanged?.call(current);
    if (current.length == widget.length) {
      if (_lastCompleted != current) {
        _lastCompleted = current;
        widget.onCompleted?.call(current);
      }
    } else {
      _lastCompleted = null;
    }
  }

  void _focusAt(int cellIndex) {
    if (!widget.enabled) return;
    _focus.requestFocus();
    final targetOffset = math.min(cellIndex, _text.text.length);
    _text.selection = TextSelection.collapsed(offset: targetOffset);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mreTheme = MREFieldsTheme.of(context);
    final radius = widget.borderRadius ?? mreTheme.fieldBorderRadius;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final code = _text.text;
    final activeIndex = _focus.hasFocus && !widget.readOnly
        ? (_text.selection.isValid
              ? _text.selection.extentOffset.clamp(0, widget.length - 1)
              : code.length.clamp(0, widget.length - 1))
        : -1;

    return Semantics(
      textField: true,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      label: widget.labelText,
      value: widget.obscureText
          ? widget.obscuringCharacter * code.length
          : code,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.labelText != null) ...[
            Text(
              widget.labelText!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: hasError
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: MREOtpField._captionGap),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final maxW = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : widget.length * widget.cellWidth +
                        (widget.length - 1) * widget.spacing;
              var gap = widget.spacing;
              var boxWidth = widget.cellWidth;
              final needed =
                  widget.length * boxWidth + (widget.length - 1) * gap;
              if (needed > maxW && widget.length > 0) {
                gap = math.min(gap, MREOtpField._minSpacing);
                final availableForCells = math.max(
                  0.0,
                  maxW - (widget.length - 1) * gap,
                );
                boxWidth = availableForCells / widget.length;
              }

              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  // Hidden backing TextField for keyboard, paste, and SMS autofill.
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      child: IgnorePointer(
                        child: TextField(
                          controller: _text,
                          focusNode: _focus,
                          enabled: widget.enabled,
                          readOnly: widget.readOnly,
                          autofocus: widget.autofocus,
                          keyboardType: widget.mode == MREOtpMode.digitsOnly
                              ? TextInputType.number
                              : TextInputType.text,
                          textDirection: TextDirection.ltr,
                          autofillHints: widget.enabled && !widget.readOnly
                              ? widget.autofillHints
                              : null,
                          enableSuggestions: false,
                          autocorrect: false,
                          showCursor: false,
                          inputFormatters: [
                            MREOtpInputFormatter(
                              length: widget.length,
                              mode: widget.mode,
                            ),
                          ],
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < widget.length; i++) ...[
                          if (i > 0) SizedBox(width: gap),
                          MREOtpCell(
                            character: i < code.length
                                ? (widget.obscureText
                                      ? widget.obscuringCharacter
                                      : code[i])
                                : '',
                            isFocused: i == activeIndex,
                            hasError: hasError,
                            enabled: widget.enabled,
                            width: boxWidth,
                            height: widget.cellHeight,
                            borderRadius: radius,
                            textStyle: widget.style,
                            onTap: () => _focusAt(i),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          if (hasError || widget.helperText != null) ...[
            const SizedBox(height: MREOtpField._captionGap),
            Text(
              hasError ? widget.errorText! : widget.helperText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: hasError
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
