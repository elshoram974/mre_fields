import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../internal/mre_owned.dart';
import '../../internal/mre_validation_observer.dart';
import '../../text/field/mre_safe_text_editing_controller.dart';
import '../../theme/mre_field_error_builder.dart';
import '../../theme/mre_fields_strings.dart';
import '../../theme/mre_fields_theme.dart';
import '../model/mre_password_rules.dart';
import '../validation/mre_password_evaluation.dart';
import '../validation/mre_password_validators.dart';
import 'mre_password_checklist.dart';
import 'mre_password_field.dart';

const double _checklistTopGap = 8;

/// A `FormField<String>` wrapping [MREPasswordField] with password-creation
/// [MREPasswordRules], confirmation matching, optional live checklist, save,
/// and reset.
///
/// {@example /doc/snippets/password.dart#form}
///
/// {@category Password}
class MREPasswordFormField extends FormField<String> {
  /// Creates a password form field.
  factory MREPasswordFormField({
    Key? key,
    GlobalKey<FormFieldState<String>>? fieldKey,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool initiallyObscured = true,
    bool showVisibilityToggle = true,
    ValueChanged<bool>? onVisibilityChanged,
    bool lockLtrDirection = true,
    bool showCapsLockWarning = true,
    String? capsLockWarningText,
    String? showPasswordTooltip,
    String? hidePasswordTooltip,
    String obscuringCharacter = '•',
    String? labelText,
    String? hintText,
    String? helperText,
    String? errorText,
    MREFieldErrorBuilder? errorBuilder,
    bool showErrorText = true,
    bool showErrorBorder = true,
    ValueChanged<String?>? onValidationChanged,
    Widget? prefixIcon,
    Widget? suffixIcon,
    InputDecoration? decoration,
    ValueChanged<String>? onChanged,
    VoidCallback? onEditingComplete,
    ValueChanged<String>? onFieldSubmitted,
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
    bool isNewPassword = false,
    Iterable<String>? autofillHints,
    bool required = false,
    int? minLength,
    MREPasswordRules? rules,
    Iterable<String> identity = const [],
    ValueGetter<String>? confirmOf,
    bool showChecklist = false,
    MREPasswordChecklistBuilder? checklistBuilder,
    ValueChanged<MREPasswordEvaluation>? onEvaluationChanged,
    FormFieldValidator<String>? validator,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onReset,
    AutovalidateMode autovalidateMode = AutovalidateMode.onUserInteraction,
  }) {
    var strings = const MREFieldsStrings();
    final effectiveRules =
        rules ??
        (minLength != null
            ? MREPasswordRules(minLength: minLength)
            : (isNewPassword
                  ? MREPasswordRules.strong
                  : const MREPasswordRules(minLength: 0)));

    return MREPasswordFormField._(
      key: fieldKey ?? key,
      controller: controller,
      initialPassword: initialValue,
      updateStrings: (value) => strings = value,
      enabled: enabled,
      validator: (text) {
        final current = text ?? '';
        if (validator != null) return validator(current);
        return MREPasswordValidators.valid(
          rules: effectiveRules,
          identity: identity,
          confirmOf: confirmOf,
          required: required,
          strings: strings,
        )(current);
      },
      onSaved: onSaved,
      onReset: onReset,
      autovalidateMode: autovalidateMode,
      builder: (field) {
        final state = field as _MREPasswordFormFieldState;
        final resolvedError = errorText ?? state.errorText;
        final input = MREPasswordField(
          controller: state._text,
          focusNode: focusNode,
          initiallyObscured: initiallyObscured,
          showVisibilityToggle: showVisibilityToggle,
          onVisibilityChanged: onVisibilityChanged,
          lockLtrDirection: lockLtrDirection,
          showCapsLockWarning: showCapsLockWarning,
          capsLockWarningText: capsLockWarningText,
          showPasswordTooltip: showPasswordTooltip,
          hidePasswordTooltip: hidePasswordTooltip,
          obscuringCharacter: obscuringCharacter,
          labelText: labelText,
          hintText: hintText,
          helperText: helperText,
          errorText: resolvedError,
          errorBuilder: errorBuilder,
          showErrorText: showErrorText,
          showErrorBorder: showErrorBorder,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          decoration: decoration,
          onChanged: (val) {
            if (state._resetting) return;
            state.didChange(val);
            onChanged?.call(val);
          },
          onEditingComplete: onEditingComplete,
          onFieldSubmitted: onFieldSubmitted,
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
          isNewPassword: isNewPassword,
          autofillHints: autofillHints,
        );
        final needsChecklist = showChecklist || checklistBuilder != null;
        final Widget body;
        if (!needsChecklist && onEvaluationChanged == null) {
          body = input;
        } else {
          body = ValueListenableBuilder<TextEditingValue>(
            valueListenable: state._text,
            builder: (context, value, _) {
              final evaluation = MREPasswordValidators.evaluate(
                value.text,
                rules: effectiveRules,
                identity: identity,
                confirmWith: confirmOf?.call(),
                strings: MREFieldsTheme.of(context).strings,
              );
              final content = !needsChecklist
                  ? input
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _checklistTopGap,
                      children: [
                        input,
                        MREPasswordChecklist(
                          password: value.text,
                          rules: effectiveRules,
                          identity: identity,
                          builder: checklistBuilder,
                        ),
                      ],
                    );
              return MREValidationObserver<MREPasswordEvaluation>(
                value: evaluation,
                onChanged: onEvaluationChanged,
                child: content,
              );
            },
          );
        }
        return MREValidationObserver<String?>(
          value: resolvedError,
          onChanged: onValidationChanged,
          child: body,
        );
      },
    );
  }

  const MREPasswordFormField._({
    super.key,
    required this.controller,
    required this._initialPassword,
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

  final String? _initialPassword;
  final void Function(MREFieldsStrings) _updateStrings;

  @override
  FormFieldState<String> createState() => _MREPasswordFormFieldState();
}

class _MREPasswordFormFieldState extends FormFieldState<String> {
  late MREOwned<TextEditingController> _controller;
  late String _startText;
  bool _resetting = false;

  TextEditingController get _text => _controller.value;
  MREPasswordFormField get _field => widget as MREPasswordFormField;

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
    _controller = MREOwned(
      _field.controller,
      () => MRESafeTextEditingController(text: _field._initialPassword),
    );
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
    if (_text.text != value) didChange(_text.text);
  }

  @override
  void didUpdateWidget(covariant MREPasswordFormField oldWidget) {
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
