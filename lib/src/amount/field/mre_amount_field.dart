import 'package:material_ui/material_ui.dart';

import '../../internal/mre_owned.dart';
import '../../text/field/mre_text_field.dart';
import '../../theme/mre_field_error_builder.dart';
import '../model/mre_amount_formatter.dart';
import '../model/mre_amount_value.dart';
import 'mre_amount_controller.dart';

/// Numeric and monetary input field with live thousands grouping, Arabic/Persian
/// digit normalization, and always-LTR digit order.
///
/// Use `MREAmountFormField` for validation, saving and resetting inside a `Form`.
///
/// {@example /doc/snippets/amount.dart#basic}
///
/// See also:
///
///  * `MREAmountFormField`, the `FormField` counterpart.
///  * [MREAmountValue], the structured parsed value.
///  * [MREAmountInputFormatter], the standalone formatter.
///
/// {@category Amount}
class MREAmountField extends StatefulWidget {
  /// Creates an amount input field.
  const MREAmountField({
    super.key,
    this.controller,
    this.initialValue,
    this.decimalDigits = 2,
    this.allowNegative = false,
    this.allowZero = true,
    this.min,
    this.max,
    this.groupThousands = true,
    this.groupSeparator = ',',
    this.decimalSeparator = '.',
    this.currencyPrefix,
    this.currencySuffix,
    this.prefixIcon,
    this.suffixIcon,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.errorBuilder,
    this.showErrorText = true,
    this.showErrorBorder = true,
    this.decoration,
    this.onChanged,
    this.onFieldSubmitted,
    this.focusNode,
    this.textInputAction,
    this.style,
    this.textAlign,
    this.borderRadius,
    this.contentPadding,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.showClearButton = false,
    this.selectTextOnFocus = false,
    this.autofillHints = const [AutofillHints.transactionAmount],
  }) : assert(decimalDigits >= 0, 'decimalDigits cannot be negative.');

  /// Optional controller owned by the host.
  final MREAmountController? controller;

  /// Initial numeric value when the field creates its own [controller].
  final num? initialValue;

  /// Maximum fractional digits (`0` for whole integers, `3` for KWD/BHD/JOD).
  final int decimalDigits;

  /// Whether negative values are accepted.
  final bool allowNegative;

  /// Whether `0` is considered valid in [MREAmountValue].
  final bool allowZero;

  /// Optional inclusive minimum value.
  final double? min;

  /// Optional inclusive maximum value.
  final double? max;

  /// Whether integer digits are grouped every three places while typing.
  final bool groupThousands;

  /// Thousands group separator character.
  final String groupSeparator;

  /// Decimal point character.
  final String decimalSeparator;

  /// Optional short currency text shown at the start of the number (such as `'$'` or `'EGP '`).
  final String? currencyPrefix;

  /// Optional short currency text shown after the number (such as `' SAR'`).
  final String? currencySuffix;

  /// Optional leading widget inside the border.
  final Widget? prefixIcon;

  /// Optional trailing widget inside the border.
  final Widget? suffixIcon;

  /// Label above the field.
  final String? labelText;

  /// Placeholder shown when empty.
  final String? hintText;

  /// Helper text below the field.
  final String? helperText;

  /// Explicit error message below the field.
  final String? errorText;

  /// Custom builder for [errorText]. Overrides `MREFieldsTheme.errorBuilder`.
  final MREFieldErrorBuilder? errorBuilder;

  /// Whether to render the error caption below the input when [errorText] is
  /// non-empty.
  final bool showErrorText;

  /// Whether to switch the input border to its error style when [errorText] is
  /// non-empty.
  final bool showErrorBorder;

  /// Base decoration merged with field tokens.
  final InputDecoration? decoration;

  /// Called with the parsed [MREAmountValue] whenever the text changes.
  final ValueChanged<MREAmountValue>? onChanged;

  /// Called when the user submits from the keyboard.
  final ValueChanged<MREAmountValue>? onFieldSubmitted;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Style of the typed digits.
  final TextStyle? style;

  /// Alignment of the digits; defaults to matching the ambient reading side.
  final TextAlign? textAlign;

  /// Corner radius override.
  final double? borderRadius;

  /// Content padding override.
  final EdgeInsetsGeometry? contentPadding;

  /// Whether the field accepts user interaction.
  final bool enabled;

  /// Whether the field is read-only.
  final bool readOnly;

  /// Whether to request focus when first mounted.
  final bool autofocus;

  /// Whether to show a clear button when non-empty.
  final bool showClearButton;

  /// Whether focusing the field selects all digits.
  final bool selectTextOnFocus;

  /// Hints for the platform autofill service (`[AutofillHints.transactionAmount]`
  /// by default).
  final Iterable<String>? autofillHints;

  @override
  State<MREAmountField> createState() => _MREAmountFieldState();
}

class _MREAmountFieldState extends State<MREAmountField> {
  late MREOwned<MREAmountController> _controller;
  String _previousText = '';

  MREAmountController get _amount => _controller.value;

  @override
  void initState() {
    super.initState();
    _controller = MREOwned(widget.controller, MREAmountController.new);
    _applyInitial();
    _amount.text.addListener(_onTextChanged);
    _previousText = _amount.text.text;
  }

  @override
  void didUpdateWidget(MREAmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _amount.text.removeListener(_onTextChanged);
      final old = _controller;
      _controller = MREOwned(widget.controller, MREAmountController.new);
      _applyInitial();
      _amount.text.addListener(_onTextChanged);
      _previousText = _amount.text.text;
      old.disposeAfterFrame();
    }
  }

  @override
  void dispose() {
    _amount.text.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _applyInitial() {
    if (_controller.isCreated && widget.initialValue != null) {
      _amount.setValue(
        widget.initialValue!,
        decimalDigits: widget.decimalDigits,
        groupThousands: widget.groupThousands,
        groupSeparator: widget.groupSeparator,
        decimalSeparator: widget.decimalSeparator,
      );
    }
  }

  MREAmountValue _currentValue() {
    return _amount.amount(
      decimalDigits: widget.decimalDigits,
      allowNegative: widget.allowNegative,
      allowZero: widget.allowZero,
      min: widget.min,
      max: widget.max,
      groupSeparator: widget.groupSeparator,
      decimalSeparator: widget.decimalSeparator,
    );
  }

  void _onTextChanged() {
    final current = _amount.text.text;
    if (current == _previousText) {
      return;
    }
    _previousText = current;
    widget.onChanged?.call(_currentValue());
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final effectiveDecoration = (widget.decoration ?? const InputDecoration())
        .copyWith(
          prefixText: widget.currencyPrefix ?? widget.decoration?.prefixText,
          suffixText: widget.currencySuffix ?? widget.decoration?.suffixText,
        );

    return MRETextField(
      controller: _amount.text,
      focusNode: widget.focusNode,
      labelText: widget.labelText,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      errorBuilder: widget.errorBuilder,
      showErrorText: widget.showErrorText,
      showErrorBorder: widget.showErrorBorder,
      prefixIcon: widget.prefixIcon,
      suffixIcon: widget.suffixIcon,
      decoration: effectiveDecoration,
      keyboardType: TextInputType.numberWithOptions(
        decimal: widget.decimalDigits > 0,
        signed: widget.allowNegative,
      ),
      inputFormatters: [
        MREAmountInputFormatter(
          decimalDigits: widget.decimalDigits,
          allowNegative: widget.allowNegative,
          groupThousands: widget.groupThousands,
          groupSeparator: widget.groupSeparator,
          decimalSeparator: widget.decimalSeparator,
        ),
      ],
      textDirection: TextDirection.ltr,
      textAlign: widget.textAlign ?? (rtl ? TextAlign.right : TextAlign.left),
      textInputAction: widget.textInputAction,
      onFieldSubmitted: (_) => widget.onFieldSubmitted?.call(_currentValue()),
      style: widget.style,
      borderRadius: widget.borderRadius,
      contentPadding: widget.contentPadding,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      showClearButton: widget.showClearButton,
      selectTextOnFocus: widget.selectTextOnFocus,
      autofillHints: widget.autofillHints,
    );
  }
}
