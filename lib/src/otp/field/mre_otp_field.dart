import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../internal/mre_owned.dart';
import '../../theme/mre_field_error_builder.dart';
import '../../theme/mre_fields_theme.dart';
import '../model/mre_otp_digits.dart';
import '../model/mre_sms_otp_reader.dart';
import 'mre_otp_backing_input.dart';
import 'mre_otp_sms_session.dart';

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
    this.errorBuilder,
    this.showErrorText = true,
    this.showErrorBorder = true,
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
    this.enableSmsAutofill = true,
    this.smsSenderPhoneNumber,
    this.smsReader = const MREPlatformSmsOtpReader(),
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

  /// Custom builder for [errorText]. Overrides `MREFieldsTheme.errorBuilder`.
  final MREFieldErrorBuilder? errorBuilder;

  /// Whether to render the error caption below the cells when [errorText] is
  /// non-empty.
  final bool showErrorText;

  /// Whether to highlight the cells and label in the error color when
  /// [errorText] is non-empty.
  final bool showErrorBorder;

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

  /// Whether to listen for incoming SMS codes via Android's SMS User Consent
  /// sheet ("Allow to read message and enter code?") and WebOTP on Web.
  final bool enableSmsAutofill;

  /// Optional sender address filter passed to Android SMS User Consent.
  final String? smsSenderPhoneNumber;

  /// SMS code reader used while [enableSmsAutofill] is true.
  final MRESmsOtpReader smsReader;

  /// Autofill hints passed to the backing input.
  final Iterable<String>? autofillHints;

  @override
  State<MREOtpField> createState() => _MREOtpFieldState();
}

class _MREOtpFieldState extends State<MREOtpField> {
  late MREOwned<TextEditingController> _controller;
  late MREOwned<FocusNode> _focusNode;
  final MREOtpSmsSession _smsSession = MREOtpSmsSession();
  String _previousText = '';
  String? _lastCompleted;

  TextEditingController get _text => _controller.value;
  FocusNode get _focus => _focusNode.value;

  bool get _canAutofillSms =>
      widget.enableSmsAutofill && widget.enabled && !widget.readOnly;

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
    _syncSmsListener();
  }

  @override
  void didUpdateWidget(MREOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _smsSession.stop();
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
    if (oldWidget.enableSmsAutofill != widget.enableSmsAutofill ||
        oldWidget.enabled != widget.enabled ||
        oldWidget.readOnly != widget.readOnly ||
        oldWidget.length != widget.length ||
        oldWidget.mode != widget.mode ||
        oldWidget.smsSenderPhoneNumber != widget.smsSenderPhoneNumber ||
        oldWidget.smsReader != widget.smsReader ||
        oldWidget.controller != widget.controller) {
      _syncSmsListener();
    }
  }

  @override
  void dispose() {
    _smsSession.dispose();
    _text.removeListener(_handleChanged);
    _focus.removeListener(_handleFocus);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _syncSmsListener() {
    _smsSession.sync(
      active: _canAutofillSms && _text.text.length < widget.length,
      reader: widget.smsReader,
      length: widget.length,
      mode: widget.mode,
      senderPhoneNumber: widget.smsSenderPhoneNumber,
      onCodeReceived: _applySmsCode,
    );
  }

  void _applySmsCode(String rawCode) {
    if (!mounted || !widget.enabled || widget.readOnly) {
      return;
    }
    final normalized = mreNormalizeOtpInput(
      rawCode,
      length: widget.length,
      mode: widget.mode,
    );
    if (normalized.isEmpty) {
      return;
    }
    _text.value = TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }

  void _handleFocus() {
    if (_focus.hasFocus && !_smsSession.isListening) {
      _syncSmsListener();
    }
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
    _syncSmsListener();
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
    final errorBorder = hasError && widget.showErrorBorder;
    final customErrorBuilder = widget.errorBuilder ?? mreTheme.errorBuilder;
    final code = _text.text;
    final activeIndex = _focus.hasFocus && !widget.readOnly
        ? (_text.selection.isValid
              ? _text.selection.extentOffset.clamp(0, widget.length - 1)
              : code.length.clamp(0, widget.length - 1))
        : -1;

    Widget? caption;
    if (hasError && widget.showErrorText) {
      caption = customErrorBuilder != null
          ? customErrorBuilder(context, widget.errorText!)
          : Text(
              widget.errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            );
    } else if (!hasError && widget.helperText != null) {
      caption = Text(
        widget.helperText!,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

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
                color: errorBorder
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: MREOtpField._captionGap),
          ],
          MREOtpCellsRow(
            controller: _text,
            focusNode: _focus,
            code: code,
            length: widget.length,
            mode: widget.mode,
            obscureText: widget.obscureText,
            obscuringCharacter: widget.obscuringCharacter,
            activeIndex: activeIndex,
            hasError: errorBorder,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            autofocus: widget.autofocus,
            cellWidth: widget.cellWidth,
            cellHeight: widget.cellHeight,
            spacing: widget.spacing,
            minSpacing: MREOtpField._minSpacing,
            borderRadius: radius,
            textStyle: widget.style,
            autofillHints: widget.autofillHints,
            onCellTap: _focusAt,
          ),
          if (caption != null) ...[
            const SizedBox(height: MREOtpField._captionGap),
            caption,
          ],
        ],
      ),
    );
  }
}
