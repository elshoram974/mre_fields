import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../internal/mre_owned.dart';
import '../../internal/mre_validation_observer.dart';
import '../../theme/mre_field_error_builder.dart';
import '../../theme/mre_fields_strings.dart';
import '../../theme/mre_fields_theme.dart';
import '../model/mre_otp_digits.dart';
import '../model/mre_sms_otp_reader.dart';
import '../validation/mre_otp_validators.dart';
import 'mre_otp_field.dart';

/// A `FormField<String>` wrapping [MREOtpField] with built-in length validation,
/// save, and reset.
///
/// {@example /doc/snippets/otp.dart#form}
///
/// {@category OTP}
class MREOtpFormField extends FormField<String> {
  /// Creates an OTP form field.
  factory MREOtpFormField({
    Key? key,
    GlobalKey<FormFieldState<String>>? fieldKey,
    TextEditingController? controller,
    String? initialValue,
    int length = MREOtpField.defaultLength,
    MREOtpMode mode = MREOtpMode.digitsOnly,
    bool obscureText = false,
    String obscuringCharacter = '•',
    String? labelText,
    String? helperText,
    String? errorText,
    MREFieldErrorBuilder? errorBuilder,
    bool showErrorText = true,
    bool showErrorBorder = true,
    ValueChanged<String?>? onValidationChanged,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onCompleted,
    FocusNode? focusNode,
    TextStyle? style,
    double? borderRadius,
    double cellWidth = MREOtpField.defaultCellWidth,
    double cellHeight = MREOtpField.defaultCellHeight,
    double spacing = MREOtpField.defaultSpacing,
    bool enabled = true,
    bool readOnly = false,
    bool autofocus = false,
    bool enableSmsAutofill = true,
    String? smsSenderPhoneNumber,
    MRESmsOtpReader smsReader = const MREPlatformSmsOtpReader(),
    Iterable<String>? autofillHints = const [AutofillHints.oneTimeCode],
    bool required = false,
    FormFieldValidator<String>? validator,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onReset,
    AutovalidateMode autovalidateMode = AutovalidateMode.onUserInteraction,
  }) {
    var strings = const MREFieldsStrings();
    return MREOtpFormField._(
      key: fieldKey ?? key,
      controller: controller,
      initialCode: initialValue,
      length: length,
      mode: mode,
      updateStrings: (value) => strings = value,
      enabled: enabled,
      validator: (code) {
        final current = code ?? '';
        if (validator != null) return validator(current);
        final error = MREOtpValidators.check(
          current,
          length: length,
          mode: mode,
        );
        if (error == null || (!required && error == MREOtpError.empty)) {
          return null;
        }
        return strings.otpError(error);
      },
      onSaved: onSaved,
      onReset: onReset,
      autovalidateMode: autovalidateMode,
      builder: (field) {
        final state = field as _MREOtpFormFieldState;
        final resolvedError = errorText ?? state.errorText;
        return MREValidationObserver<String?>(
          value: resolvedError,
          onChanged: onValidationChanged,
          child: MREOtpField(
            controller: state._text,
            length: length,
            mode: mode,
            obscureText: obscureText,
            obscuringCharacter: obscuringCharacter,
            labelText: labelText,
            helperText: helperText,
            errorText: resolvedError,
            errorBuilder: errorBuilder,
            showErrorText: showErrorText,
            showErrorBorder: showErrorBorder,
            onChanged: (val) {
              if (state._resetting) return;
              state.didChange(val);
              onChanged?.call(val);
            },
            onCompleted: onCompleted,
            focusNode: focusNode,
            style: style,
            borderRadius: borderRadius,
            cellWidth: cellWidth,
            cellHeight: cellHeight,
            spacing: spacing,
            enabled: enabled,
            readOnly: readOnly,
            autofocus: autofocus,
            enableSmsAutofill: enableSmsAutofill,
            smsSenderPhoneNumber: smsSenderPhoneNumber,
            smsReader: smsReader,
            autofillHints: autofillHints,
          ),
        );
      },
    );
  }

  const MREOtpFormField._({
    super.key,
    required this.controller,
    required this._initialCode,
    required this.length,
    required this.mode,
    required this._updateStrings,
    required super.enabled,
    required super.validator,
    required super.onSaved,
    required super.onReset,
    required super.autovalidateMode,
    required super.builder,
  });

  /// Optional external controller.
  final TextEditingController? controller;

  /// Number of code cells.
  final int length;

  /// Accepted character mode.
  final MREOtpMode mode;

  final String? _initialCode;
  final void Function(MREFieldsStrings) _updateStrings;

  @override
  FormFieldState<String> createState() => _MREOtpFormFieldState();
}

class _MREOtpFormFieldState extends FormFieldState<String> {
  late MREOwned<TextEditingController> _controller;
  late String _startText;
  bool _resetting = false;

  TextEditingController get _text => _controller.value;
  MREOtpFormField get _field => widget as MREOtpFormField;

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

  void _adopt() {
    _controller = MREOwned(_field.controller, () {
      final normalized = _field._initialCode == null
          ? ''
          : mreNormalizeOtpInput(
              _field._initialCode!,
              length: _field.length,
              mode: _field.mode,
            );
      return TextEditingController(text: normalized);
    });
    _startText = _text.text;
    setValue(_text.text);
    _text.addListener(_sync);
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
    final normalized = mreNormalizeOtpInput(
      _text.text,
      length: _field.length,
      mode: _field.mode,
    );
    if (normalized != value) didChange(normalized);
  }

  @override
  void didUpdateWidget(covariant MREOtpFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _field._updateStrings(MREFieldsTheme.of(context).strings);
    if (oldWidget.controller != _field.controller) {
      _text.removeListener(_sync);
      final old = _controller;
      _adopt();
      old.disposeAfterFrame();
    }
  }

  @override
  void reset() {
    _resetting = true;
    _text.text = _startText;
    super.reset();
    setValue(_startText);
    _resetting = false;
  }

  @override
  void dispose() {
    _text.removeListener(_sync);
    _controller.dispose();
    super.dispose();
  }
}
