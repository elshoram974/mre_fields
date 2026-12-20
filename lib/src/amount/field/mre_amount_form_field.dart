import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../internal/mre_owned.dart';
import '../../internal/mre_validation_observer.dart';
import '../../theme/mre_field_error_builder.dart';
import '../../theme/mre_fields_strings.dart';
import '../../theme/mre_fields_theme.dart';
import '../model/mre_amount_value.dart';
import '../validation/mre_amount_validators.dart';
import 'mre_amount_controller.dart';
import 'mre_amount_field.dart';

/// A `FormField<MREAmountValue>` wrapping [MREAmountField] with built-in,
/// localizable validation, save, and reset.
///
/// {@example /doc/snippets/amount.dart#form}
///
/// {@category Amount}
class MREAmountFormField extends FormField<MREAmountValue> {
  /// Creates an amount form field.
  factory MREAmountFormField({
    Key? key,
    GlobalKey<FormFieldState<MREAmountValue>>? fieldKey,
    MREAmountController? controller,
    num? initialValue,
    int decimalDigits = 2,
    bool allowNegative = false,
    bool allowZero = true,
    double? min,
    double? max,
    bool groupThousands = true,
    String groupSeparator = ',',
    String decimalSeparator = '.',
    String? currencyPrefix,
    String? currencySuffix,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? labelText,
    String? hintText,
    String? helperText,
    String? errorText,
    MREFieldErrorBuilder? errorBuilder,
    bool showErrorText = true,
    bool showErrorBorder = true,
    ValueChanged<String?>? onValidationChanged,
    InputDecoration? decoration,
    ValueChanged<MREAmountValue>? onChanged,
    ValueChanged<MREAmountValue>? onFieldSubmitted,
    FocusNode? focusNode,
    TextInputAction? textInputAction,
    TextStyle? style,
    TextAlign? textAlign,
    double? borderRadius,
    EdgeInsetsGeometry? contentPadding,
    bool enabled = true,
    bool readOnly = false,
    bool autofocus = false,
    bool showClearButton = false,
    bool selectTextOnFocus = false,
    Iterable<String>? autofillHints = const [AutofillHints.transactionAmount],
    bool required = false,
    String? Function(MREAmountValue amount)? validator,
    FormFieldSetter<MREAmountValue>? onSaved,
    VoidCallback? onReset,
    AutovalidateMode autovalidateMode = AutovalidateMode.onUserInteraction,
  }) {
    var strings = const MREFieldsStrings();
    return MREAmountFormField._(
      key: fieldKey ?? key,
      controller: controller,
      initialNumber: initialValue,
      decimalDigits: decimalDigits,
      allowNegative: allowNegative,
      allowZero: allowZero,
      min: min,
      max: max,
      groupThousands: groupThousands,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
      updateStrings: (value) => strings = value,
      enabled: enabled,
      validator: (amount) {
        if (amount == null) return null;
        if (validator != null) return validator(amount);
        final error = amount.error;
        if (error == null || (!required && error == MREAmountError.empty)) {
          return null;
        }
        return strings.amountError(error);
      },
      onSaved: onSaved,
      onReset: onReset,
      autovalidateMode: autovalidateMode,
      builder: (field) {
        final state = field as _MREAmountFormFieldState;
        final resolvedError = errorText ?? state.errorText;
        return MREValidationObserver<String?>(
          value: resolvedError,
          onChanged: onValidationChanged,
          child: MREAmountField(
            controller: state._amount,
            decimalDigits: decimalDigits,
            allowNegative: allowNegative,
            allowZero: allowZero,
            min: min,
            max: max,
            groupThousands: groupThousands,
            groupSeparator: groupSeparator,
            decimalSeparator: decimalSeparator,
            currencyPrefix: currencyPrefix,
            currencySuffix: currencySuffix,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            labelText: labelText,
            hintText: hintText,
            helperText: helperText,
            errorText: resolvedError,
            errorBuilder: errorBuilder,
            showErrorText: showErrorText,
            showErrorBorder: showErrorBorder,
            decoration: decoration,
            onChanged: (val) {
              if (state._resetting) return;
              state.didChange(val);
              onChanged?.call(val);
            },
            onFieldSubmitted: onFieldSubmitted,
            focusNode: focusNode,
            textInputAction: textInputAction,
            style: style,
            textAlign: textAlign,
            borderRadius: borderRadius,
            contentPadding: contentPadding,
            enabled: enabled,
            readOnly: readOnly,
            autofocus: autofocus,
            showClearButton: showClearButton,
            selectTextOnFocus: selectTextOnFocus,
            autofillHints: autofillHints,
          ),
        );
      },
    );
  }

  const MREAmountFormField._({
    super.key,
    required this.controller,
    required this._initialNumber,
    required this.decimalDigits,
    required this.allowNegative,
    required this.allowZero,
    required this.min,
    required this.max,
    required this.groupThousands,
    required this.groupSeparator,
    required this.decimalSeparator,
    required this._updateStrings,
    required super.enabled,
    required super.validator,
    required super.onSaved,
    required super.onReset,
    required super.autovalidateMode,
    required super.builder,
  });

  /// Optional host controller.
  final MREAmountController? controller;

  /// Maximum fractional digits.
  final int decimalDigits;

  /// Whether negative amounts are accepted.
  final bool allowNegative;

  /// Whether zero is accepted.
  final bool allowZero;

  /// Optional minimum value.
  final double? min;

  /// Optional maximum value.
  final double? max;

  /// Whether integer digits are grouped every three places.
  final bool groupThousands;

  /// Thousands group separator character.
  final String groupSeparator;

  /// Decimal separator character.
  final String decimalSeparator;

  final num? _initialNumber;
  final void Function(MREFieldsStrings) _updateStrings;

  @override
  FormFieldState<MREAmountValue> createState() => _MREAmountFormFieldState();
}

class _MREAmountFormFieldState extends FormFieldState<MREAmountValue> {
  late MREOwned<MREAmountController> _controller;
  late String _startText;
  bool _resetting = false;

  MREAmountController get _amount => _controller.value;
  MREAmountFormField get _field => widget as MREAmountFormField;

  @override
  void initState() {
    super.initState();
    _adopt();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _field._updateStrings(MREFieldsTheme.of(context).strings);
  }

  MREAmountValue _readValue() {
    return _amount.amount(
      decimalDigits: _field.decimalDigits,
      allowNegative: _field.allowNegative,
      allowZero: _field.allowZero,
      min: _field.min,
      max: _field.max,
      groupSeparator: _field.groupSeparator,
      decimalSeparator: _field.decimalSeparator,
    );
  }

  void _adopt() {
    _controller = MREOwned(_field.controller, MREAmountController.new);
    if (_controller.isCreated && _field._initialNumber != null) {
      _amount.setValue(
        _field._initialNumber!,
        decimalDigits: _field.decimalDigits,
        groupThousands: _field.groupThousands,
        groupSeparator: _field.groupSeparator,
        decimalSeparator: _field.decimalSeparator,
      );
    }
    _startText = _amount.text.text;
    setValue(_readValue());
    _amount.text.addListener(_sync);
  }

  void _sync() {
    if (_resetting) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_resetting) _sync();
      });
      return;
    }
    final next = _readValue();
    if (next != value) didChange(next);
  }

  @override
  void didUpdateWidget(covariant MREAmountFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _field._updateStrings(MREFieldsTheme.of(context).strings);
    if (oldWidget.controller != _field.controller) {
      _amount.text.removeListener(_sync);
      final old = _controller;
      _adopt();
      old.disposeAfterFrame();
    }
  }

  @override
  void reset() {
    _resetting = true;
    _amount.text.text = _startText;
    super.reset();
    setValue(_readValue());
    _resetting = false;
  }

  @override
  void dispose() {
    _amount.text.removeListener(_sync);
    _controller.dispose();
    super.dispose();
  }
}
