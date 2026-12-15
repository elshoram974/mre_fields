import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../attachments/paste/mre_image_paste_behavior.dart';
import '../../attachments/paste/mre_image_paste_scope.dart';
import '../../theme/mre_field_error_builder.dart';
import '../../theme/mre_fields_theme.dart';
import '../../theme/mre_window_size.dart';
import '../../internal/mre_owned.dart';
import 'mre_autofill.dart';
import 'mre_debouncer.dart';
import 'mre_safe_text_editing_controller.dart';
import 'mre_suggestion_keyboard.dart';
import 'mre_text_field_decoration.dart';
import 'mre_text_field_flags.dart';
import 'mre_text_field_suggestions.dart';
import 'mre_hint_direction.dart';

/// A text field that follows the language of what the user types.
///
/// Direction follows the first strong Unicode character while typing, across
/// all writing systems. Set [textDirection] to lock it. The field also offers
/// a clear button, select-all on focus, and suggestions.
///
/// It is a standalone [TextField]. Use `MRETextFormField` for validation,
/// saving and resetting inside a [Form]. Both inherit your `ThemeData`.
///
/// {@example /doc/snippets/text_field.dart#basic}
///
/// Change one field without touching the theme:
///
/// {@example /doc/snippets/text_field.dart#override_one_field}
///
/// Order of priority for [borderRadius] and [contentPadding]: the parameter,
/// then [MREFieldsTheme], then your `InputDecorationTheme`, then the default.
///
/// Paste images with [imagePaste]:
///
/// {@example /doc/snippets/attachments.dart#attachments}
///
/// See also:
///
///  * [MREFieldsTheme], the tokens every field shares.
///  * [MRESuggestionBar] and [MREFieldClearButton], the pieces this field uses.
///  * [MRESafeTextEditingController], the controller used when you pass none.
///
/// {@category Fields}
class MRETextField extends StatefulWidget {
  /// Creates a text field.
  const MRETextField({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.hintText,
    this.labelText,
    this.label,
    this.helperText,
    this.errorText,
    this.errorBuilder,
    this.showErrorText = true,
    this.showErrorBorder = true,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.suffix,
    this.decoration,
    this.style,
    this.textAlign,
    this.textDirection,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.expands = false,
    this.onChanged,
    this.onChangedDebounced,
    this.debounceDuration = MREDebouncer.defaultDuration,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.onTap,
    this.onTapOutside,
    this.textInputAction,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.autofillKind,
    this.autofillHints,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.obscureText = false,
    this.obscuringCharacter = '•',
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
    this.cursorColor,
    this.mouseCursor,
    this.borderRadius,
    this.contentPadding,
    this.showClearButton = false,
    this.clearTooltip,
    this.selectTextOnFocus = false,
    this.suggestions,
    this.maxSuggestions = 20,
    this.onSuggestionSelected,
    this.imagePaste = const MRENoImagePaste(),
  });

  /// The text controller. The field creates and disposes its own when null.
  final TextEditingController? controller;

  /// Text to start with when [controller] is null. A new value replaces the
  /// text, but only when the field owns its controller.
  final String? initialValue;

  /// The focus node. The field creates and disposes its own when null.
  final FocusNode? focusNode;

  /// Hint shown while the field is empty.
  final String? hintText;

  /// Label that floats above the field.
  final String? labelText;

  /// A widget label. Wins over [labelText].
  final Widget? label;

  /// Text shown under the field.
  final String? helperText;

  /// Error shown under the field. Form variants use this to display validation.
  final String? errorText;

  /// Custom builder for [errorText]. Overrides `MREFieldsTheme.errorBuilder`.
  final MREFieldErrorBuilder? errorBuilder;

  /// Whether to render the error caption below the input when [errorText] is
  /// non-empty. Set `false` when displaying errors elsewhere via a callback.
  final bool showErrorText;

  /// Whether to switch the input border to its error style when [errorText] is
  /// non-empty.
  final bool showErrorBorder;

  /// Widget before the input, inside the border.
  final Widget? prefixIcon;

  /// Widget after the input. Shown after the clear button when both are on.
  final Widget? suffixIcon;

  /// Widget directly before the text, such as a currency symbol.
  final Widget? prefix;

  /// Widget directly after the text, such as a unit.
  final Widget? suffix;

  /// Start from this decoration. The parameters above and the theme values are
  /// applied on top of it.
  final InputDecoration? decoration;

  /// Style of the typed text.
  final TextStyle? style;

  /// Alignment of the text. Follows the detected direction when null.
  final TextAlign? textAlign;

  /// Locks the direction and turns detection off. Use
  /// [TextDirection.ltr] for emails, links and numbers.
  final TextDirection? textDirection;

  /// See [TextField.maxLines].
  final int? maxLines;

  /// See [TextField.minLines].
  final int? minLines;

  /// See [TextField.maxLength].
  final int? maxLength;

  /// See [TextField.expands].
  final bool expands;

  /// Called on every change, also when the clear button or a suggestion
  /// changes the text.
  final ValueChanged<String>? onChanged;

  /// Called after [debounceDuration] of typing inactivity. Any pending call is
  /// cancelled automatically when the field is disposed or disabled.
  final ValueChanged<String>? onChangedDebounced;

  /// Delay before [onChangedDebounced] runs (`300 ms` by default).
  final Duration debounceDuration;

  /// See [TextField.onEditingComplete].
  final VoidCallback? onEditingComplete;

  /// Called when the user submits the field.
  final ValueChanged<String>? onFieldSubmitted;

  /// See [TextField.onTap].
  final GestureTapCallback? onTap;

  /// See [TextField.onTapOutside].
  final TapRegionCallback? onTapOutside;

  /// The keyboard action button. Defaults to newline for multiline fields and
  /// to the platform default otherwise.
  final TextInputAction? textInputAction;

  /// The keyboard type.
  final TextInputType? keyboardType;

  /// Filters or formats what the user types.
  final List<TextInputFormatter>? inputFormatters;

  /// How the keyboard capitalizes. Defaults to none.
  final TextCapitalization textCapitalization;

  /// Semantic autofill preset configuring hints, keyboard, capitalization and
  /// direction defaults when those parameters are omitted.
  final MREAutofillKind? autofillKind;

  /// Hints for the platform autofill service.
  final Iterable<String>? autofillHints;

  /// See [TextField.autocorrect].
  final bool autocorrect;

  /// See [TextField.enableSuggestions].
  final bool enableSuggestions;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Character used to mask text when [obscureText] is true.
  final String obscuringCharacter;

  /// Whether to take focus when first built.
  final bool autofocus;

  /// Whether the user can interact with the field.
  final bool enabled;

  /// Whether the text can be read and copied but not changed.
  final bool readOnly;

  /// Color of the cursor. Defaults to the theme.
  final Color? cursorColor;

  /// Mouse cursor over the field.
  final MouseCursor? mouseCursor;

  /// Corner radius of the border. Defaults to [MREFieldsTheme.fieldBorderRadius]
  /// when the theme is registered; otherwise the border stays as your theme
  /// defines it. Only outline borders have a radius.
  final double? borderRadius;

  /// Padding inside the border. Defaults to [MREFieldsTheme.contentPadding] on
  /// compact and medium widths and [MREFieldsTheme.expandedContentPadding] on
  /// expanded widths.
  final EdgeInsetsGeometry? contentPadding;

  /// Whether to show a clear button while the field has text.
  final bool showClearButton;

  /// Tooltip of the clear button. Defaults to [MREFieldsStrings.clearTooltip].
  final String? clearTooltip;

  /// Whether to select all text when the field gets focus.
  final bool selectTextOnFocus;

  /// Suggestions shown under the field while it has focus.
  final List<String>? suggestions;

  /// The most suggestions to show at once.
  final int maxSuggestions;

  /// Called after the user picks a suggestion. [onChanged] is called too.
  final ValueChanged<String>? onSuggestionSelected;

  /// What to do when the user pastes an image. Defaults to nothing: the field
  /// pastes text only. See [MREImagePasteBehavior].
  final MREImagePasteBehavior imagePaste;

  @override
  State<MRETextField> createState() => _MRETextFieldState();
}

class _MRETextFieldState extends State<MRETextField> {
  late MREOwned<TextEditingController> _controller;
  late MREOwned<FocusNode> _focus;
  late final MRETextFieldFlagsTracker _flags;
  late final MRESuggestionKeyController _suggestionKeys;
  late final MREDebouncer _debouncer;

  TextEditingController get _text => _controller.value;

  FocusNode get _focusNode => _focus.value;

  @override
  void initState() {
    super.initState();
    _controller = _adoptController();
    _focus = MREOwned(widget.focusNode, FocusNode.new);
    _flags = MRETextFieldFlagsTracker(_text);
    _suggestionKeys = MRESuggestionKeyController(_text);
    _debouncer = MREDebouncer(duration: widget.debounceDuration);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(MRETextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _debouncer.duration = widget.debounceDuration;
    if ((!widget.enabled || widget.readOnly) &&
        (oldWidget.enabled && !oldWidget.readOnly)) {
      _debouncer.cancel();
      _suggestionKeys.reset();
    }

    if (widget.controller != oldWidget.controller) {
      _debouncer.cancel();
      final old = _controller;
      _controller = _adoptController();
      _flags.follow(_text);
      _suggestionKeys.follow(_text);
      old.disposeAfterFrame();
    } else if (_controller.isCreated &&
        widget.initialValue != oldWidget.initialValue) {
      _setTextAfterBuild(widget.initialValue ?? '');
    }

    if (widget.focusNode != oldWidget.focusNode) {
      _focusNode.removeListener(_onFocusChanged);
      final old = _focus;
      _focus = MREOwned(widget.focusNode, FocusNode.new);
      _focusNode.addListener(_onFocusChanged);
      old.disposeAfterFrame();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _debouncer.dispose();
    _suggestionKeys.dispose();
    _flags.dispose();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  MREOwned<TextEditingController> _adoptController() {
    return MREOwned(
      widget.controller,
      () => MRESafeTextEditingController(text: widget.initialValue),
    );
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) return _suggestionKeys.reset();
    if (!widget.selectTextOnFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focusNode.hasFocus) {
        _text.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _text.text.length,
        );
      }
    });
  }

  void _emitChanged(String value) {
    widget.onChanged?.call(value);
    final debounced = widget.onChangedDebounced;
    if (debounced == null || !widget.enabled || widget.readOnly) return;
    _debouncer.run(() {
      if (mounted && widget.enabled && !widget.readOnly) debounced(value);
    });
  }

  /// Sets the text once the frame is built, because the controller notifies
  /// listeners and the field may be building right now.
  void _setTextAfterBuild(String text) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _text.text != text) {
        _setText(text);
      }
    });
  }

  /// Replaces the text and puts the cursor at its end.
  void _setText(String text) {
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _clear() {
    if (!widget.enabled || widget.readOnly) return;
    _text.clear();
    _emitChanged('');
  }

  void _pick(String suggestion) {
    if (!widget.enabled || widget.readOnly) return;
    _setText(suggestion);
    _emitChanged(suggestion);
    widget.onSuggestionSelected?.call(suggestion);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = MREFieldsTheme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = tokens.windowSizeFor(constraints.maxWidth);
        final field = MREImagePasteScope(
          behavior: widget.imagePaste,
          enabled: widget.enabled && !widget.readOnly,
          builder: (context, hooks) =>
              ValueListenableBuilder<MRETextFieldFlags>(
                valueListenable: _flags,
                builder: (context, flags, _) =>
                    _buildField(theme, tokens, size, flags, hooks),
              ),
        );

        return MRETextFieldSuggestions.wrap(
          field: field,
          suggestions: widget.suggestions,
          editable: widget.enabled && !widget.readOnly,
          multiline: widget.maxLines == null || widget.maxLines! > 1,
          limit: widget.maxSuggestions,
          controller: _text,
          focusNode: _focusNode,
          keyController: _suggestionKeys,
          onSelected: _pick,
        );
      },
    );
  }

  Widget _buildField(
    ThemeData theme,
    MREFieldsTheme tokens,
    MREWindowSize size,
    MRETextFieldFlags flags,
    MREImagePasteHooks hooks,
  ) {
    final multiline = widget.maxLines == null || widget.maxLines! > 1;

    final hint = resolveMREHintLayout(
      decoration: buildMRETextFieldDecoration(
        field: widget,
        theme: theme,
        tokens: tokens,
        size: size,
        hasText: flags.hasText,
        onClear: _clear,
      ),
      field: widget,
      flags: flags,
    );
    final decoration = hint.decoration;
    final attachments = hooks.attachments;
    final field = TextField(
      controller: _text,
      focusNode: _focusNode,
      decoration: attachments == null
          ? decoration
          : InputDecoration.collapsed(
              hintText: decoration.hintText,
              hintStyle: decoration.hintStyle,
              hintTextDirection: decoration.hintTextDirection,
            ),
      style: widget.style,
      textAlign: hint.align,
      textDirection: hint.direction,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      expands: widget.expands,
      onChanged: _emitChanged,
      onEditingComplete: widget.onEditingComplete,
      onSubmitted: widget.onFieldSubmitted,
      onTap: widget.onTap,
      onTapOutside: widget.onTapOutside,
      textInputAction:
          widget.textInputAction ??
          (multiline ? TextInputAction.newline : null),
      keyboardType: widget.keyboardType ?? widget.autofillKind?.keyboardType,
      inputFormatters: widget.inputFormatters,
      textCapitalization:
          widget.autofillKind?.resolveCapitalization(
            widget.textCapitalization,
          ) ??
          widget.textCapitalization,
      autofillHints: widget.enabled && !widget.readOnly
          ? (widget.autofillHints ?? widget.autofillKind?.hints)
          : null,
      autocorrect:
          widget.autocorrect && (widget.autofillKind?.autocorrect ?? true),
      enableSuggestions: widget.enableSuggestions,
      obscureText: widget.obscureText,
      obscuringCharacter: widget.obscuringCharacter,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      cursorColor: widget.cursorColor,
      mouseCursor: widget.mouseCursor,
      contentInsertionConfiguration: hooks.contentInsertionConfiguration,
      contextMenuBuilder:
          hooks.contextMenuBuilder ?? buildMREDefaultContextMenu,
    );
    return wrapMRETextFieldSurface(
      context: context,
      field: widget,
      tokens: tokens,
      decoration: decoration,
      focusNode: _focusNode,
      attachments: attachments,
      child: field,
    );
  }
}
