import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../internal/mre_owned.dart';
import '../../text/field/mre_text_field.dart';
import '../../theme/mre_field_error_builder.dart';
import '../../theme/mre_fields_theme.dart';
import 'mre_password_visibility_button.dart';

/// Password input field with a show/hide toggle, LTR lock inside RTL apps, and
/// live Caps Lock detection on hardware keyboards.
///
/// Use `MREPasswordFormField` inside a `Form` for validation, save, and reset.
///
/// {@example /doc/snippets/password.dart#basic}
///
/// See also:
///
///  * `MREPasswordFormField`, the `FormField` counterpart.
///  * [MREPasswordVisibilityButton], the standalone toggle button.
///
/// {@category Password}
class MREPasswordField extends StatefulWidget {
  /// Creates a password input field.
  const MREPasswordField({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.initiallyObscured = true,
    this.showVisibilityToggle = true,
    this.onVisibilityChanged,
    this.lockLtrDirection = true,
    this.showCapsLockWarning = true,
    this.capsLockWarningText,
    this.showPasswordTooltip,
    this.hidePasswordTooltip,
    this.obscuringCharacter = '•',
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.errorBuilder,
    this.showErrorText = true,
    this.showErrorBorder = true,
    this.prefixIcon,
    this.suffixIcon,
    this.decoration,
    this.onChanged,
    this.onEditingComplete,
    this.onFieldSubmitted,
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
    this.isNewPassword = false,
    this.autofillHints,
  }) : assert(
         obscuringCharacter.length == 1,
         'obscuringCharacter must be a single character.',
       );

  /// Optional external text controller.
  final TextEditingController? controller;

  /// Initial password when the field creates its own [controller].
  final String? initialValue;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether the password starts obscured.
  final bool initiallyObscured;

  /// Whether to render the eye visibility toggle button.
  final bool showVisibilityToggle;

  /// Called when the user toggles visibility (`true` = obscured).
  final ValueChanged<bool>? onVisibilityChanged;

  /// Whether to keep text direction locked to left-to-right even inside RTL
  /// interfaces so Latin/symbol passwords do not reorder visually.
  final bool lockLtrDirection;

  /// Whether to warn when hardware Caps Lock is active while focused.
  final bool showCapsLockWarning;

  /// Override for the Caps Lock warning text (`MREFieldsStrings.capsLockActive`).
  final String? capsLockWarningText;

  /// Override for the "show password" tooltip.
  final String? showPasswordTooltip;

  /// Override for the "hide password" tooltip.
  final String? hidePasswordTooltip;

  /// Masking character used while obscured.
  final String obscuringCharacter;

  /// Label above the field.
  final String? labelText;

  /// Hint inside the field when empty.
  final String? hintText;

  /// Helper text below the field.
  final String? helperText;

  /// Error message below the field.
  final String? errorText;

  /// Custom builder for [errorText]. Overrides `MREFieldsTheme.errorBuilder`.
  final MREFieldErrorBuilder? errorBuilder;

  /// Whether to render the error caption below the input when [errorText] is
  /// non-empty.
  final bool showErrorText;

  /// Whether to switch the input border to its error style when [errorText] is
  /// non-empty.
  final bool showErrorBorder;

  /// Optional leading icon inside the border.
  final Widget? prefixIcon;

  /// Optional additional trailing widget inside the border.
  final Widget? suffixIcon;

  /// Base decoration merged with field tokens.
  final InputDecoration? decoration;

  /// Called when the password text changes.
  final ValueChanged<String>? onChanged;

  /// Called when editing completes.
  final VoidCallback? onEditingComplete;

  /// Called when submitted from the keyboard.
  final ValueChanged<String>? onFieldSubmitted;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Text style override.
  final TextStyle? style;

  /// Text alignment override.
  final TextAlign? textAlign;

  /// Corner radius override.
  final double? borderRadius;

  /// Content padding override.
  final EdgeInsetsGeometry? contentPadding;

  /// Whether user interaction is enabled.
  final bool enabled;

  /// Whether the password is read-only.
  final bool readOnly;

  /// Whether to request focus when first mounted.
  final bool autofocus;

  /// Whether to display a clear button alongside the visibility toggle.
  final bool showClearButton;

  /// Whether focusing selects the whole password.
  final bool selectTextOnFocus;

  /// Whether the user is creating a new password (`AutofillHints.newPassword`)
  /// rather than signing in (`AutofillHints.password`).
  final bool isNewPassword;

  /// Explicit autofill hints override. Defaults to `[AutofillHints.newPassword]`
  /// when [isNewPassword] is true, and `[AutofillHints.password]` otherwise.
  final Iterable<String>? autofillHints;

  @override
  State<MREPasswordField> createState() => _MREPasswordFieldState();
}

class _MREPasswordFieldState extends State<MREPasswordField> {
  late MREOwned<FocusNode> _focusNode;
  late bool _obscured;
  bool _capsLockOn = false;

  FocusNode get _focus => _focusNode.value;

  @override
  void initState() {
    super.initState();
    _obscured = widget.initiallyObscured;
    _focusNode = MREOwned(widget.focusNode, FocusNode.new);
    _focus.addListener(_handleFocusChanged);
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void didUpdateWidget(MREPasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _focus.removeListener(_handleFocusChanged);
      final old = _focusNode;
      _focusNode = MREOwned(widget.focusNode, FocusNode.new);
      _focus.addListener(_handleFocusChanged);
      old.disposeAfterFrame();
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _focus.removeListener(_handleFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    final nextCaps =
        _focus.hasFocus &&
        HardwareKeyboard.instance.lockModesEnabled.contains(
          KeyboardLockMode.capsLock,
        );
    if (nextCaps != _capsLockOn && mounted) {
      setState(() => _capsLockOn = nextCaps);
    }
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (!_focus.hasFocus || !widget.showCapsLockWarning) {
      return false;
    }
    final nextCaps = HardwareKeyboard.instance.lockModesEnabled.contains(
      KeyboardLockMode.capsLock,
    );
    if (nextCaps != _capsLockOn && mounted) {
      setState(() => _capsLockOn = nextCaps);
    }
    return false;
  }

  void _toggleVisibility() {
    if (!widget.enabled) return;
    setState(() => _obscured = !_obscured);
    widget.onVisibilityChanged?.call(_obscured);
  }

  @override
  Widget build(BuildContext context) {
    final strings = MREFieldsTheme.of(context).strings;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final showCaps =
        widget.showCapsLockWarning &&
        widget.enabled &&
        !widget.readOnly &&
        _capsLockOn;
    final capsMessage = widget.capsLockWarningText ?? strings.capsLockActive;

    Widget? trailing = widget.suffixIcon;
    if (widget.showVisibilityToggle) {
      final toggle = MREPasswordVisibilityButton(
        obscured: _obscured,
        onPressed: widget.enabled ? _toggleVisibility : null,
        showTooltip: widget.showPasswordTooltip ?? strings.showPasswordTooltip,
        hideTooltip: widget.hidePasswordTooltip ?? strings.hidePasswordTooltip,
      );
      trailing = trailing == null
          ? toggle
          : Row(mainAxisSize: MainAxisSize.min, children: [toggle, trailing]);
    }

    if (showCaps && widget.helperText != null) {
      final capsBadge = Tooltip(
        message: capsMessage,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.keyboard_capslock_rounded, size: 18),
        ),
      );
      trailing = trailing == null
          ? capsBadge
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [capsBadge, trailing],
            );
    }

    final baseDecoration = (widget.decoration ?? const InputDecoration());

    return MRETextField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      focusNode: _focus,
      labelText: widget.labelText,
      hintText: widget.hintText,
      helperText: widget.helperText ?? (showCaps ? capsMessage : null),
      errorText: widget.errorText,
      errorBuilder: widget.errorBuilder,
      showErrorText: widget.showErrorText,
      showErrorBorder: widget.showErrorBorder,
      prefixIcon: widget.prefixIcon,
      suffixIcon: trailing,
      decoration: baseDecoration,
      obscureText: _obscured,
      obscuringCharacter: widget.obscuringCharacter,
      keyboardType: TextInputType.visiblePassword,
      textDirection: widget.lockLtrDirection ? TextDirection.ltr : null,
      textAlign:
          widget.textAlign ??
          (widget.lockLtrDirection
              ? (rtl ? TextAlign.right : TextAlign.left)
              : null),
      autocorrect: false,
      enableSuggestions: false,
      autofillHints:
          widget.autofillHints ??
          (widget.isNewPassword
              ? const [AutofillHints.newPassword]
              : const [AutofillHints.password]),
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onEditingComplete: widget.onEditingComplete,
      onFieldSubmitted: widget.onFieldSubmitted,
      style: widget.style,
      borderRadius: widget.borderRadius,
      contentPadding: widget.contentPadding,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      showClearButton: widget.showClearButton,
      selectTextOnFocus: widget.selectTextOnFocus,
    );
  }
}
