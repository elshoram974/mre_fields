import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import '../../theme/mre_fields_theme.dart';
import '../../theme/mre_window_size.dart';
import 'mre_field_clear_button.dart';
import 'mre_text_composer.dart';
import 'mre_text_field.dart';

/// Returns [border] with [radius] when it is an outline border; any other
/// border is returned unchanged.
InputBorder? _withRadius(InputBorder? border, BorderRadius radius) {
  return border is OutlineInputBorder
      ? border.copyWith(borderRadius: radius)
      : border;
}

/// Builds the [InputDecoration] of an `MRETextField`.
///
/// Priority for padding and radius: the widget parameter, then the
/// [MREFieldsTheme] the host registered, then the host's own
/// `InputDecorationTheme`, then the package default. Without a radius from the
/// parameter or a registered [MREFieldsTheme], borders stay as the host theme
/// defines them.
@internal
InputDecoration resolveMRETextFieldDecoration({
  required InputDecoration base,
  required ThemeData theme,
  required MREWindowSize size,
  double? borderRadius,
  EdgeInsetsGeometry? contentPadding,
}) {
  final host = theme.inputDecorationTheme;
  final registered = theme.extension<MREFieldsTheme>();
  final tokens = registered ?? MREFieldsTheme.defaults;

  final padding =
      contentPadding ??
      base.contentPadding ??
      registered?.contentPaddingFor(size) ??
      host.contentPadding ??
      tokens.contentPaddingFor(size);

  final radius = borderRadius ?? registered?.fieldBorderRadius;
  if (radius == null) {
    return base.copyWith(contentPadding: padding);
  }

  final corners = BorderRadius.circular(radius);
  return base.copyWith(
    contentPadding: padding,
    border: _withRadius(
      base.border ?? host.border ?? const OutlineInputBorder(),
      corners,
    ),
    enabledBorder: _withRadius(
      base.enabledBorder ?? host.enabledBorder,
      corners,
    ),
    focusedBorder: _withRadius(
      base.focusedBorder ?? host.focusedBorder,
      corners,
    ),
    errorBorder: _withRadius(base.errorBorder ?? host.errorBorder, corners),
    focusedErrorBorder: _withRadius(
      base.focusedErrorBorder ?? host.focusedErrorBorder,
      corners,
    ),
    disabledBorder: _withRadius(
      base.disabledBorder ?? host.disabledBorder,
      corners,
    ),
  );
}

/// The widget after the input: the host's [suffixIcon], with a clear button in
/// front of it while [showClear] is true.
@internal
Widget? composeMRETextFieldSuffix({
  required Widget? suffixIcon,
  required bool showClear,
  required VoidCallback onClear,
  required String clearTooltip,
}) {
  if (!showClear) {
    return suffixIcon;
  }
  final clear = MREFieldClearButton(onPressed: onClear, tooltip: clearTooltip);
  if (suffixIcon == null) {
    return clear;
  }
  return Row(mainAxisSize: MainAxisSize.min, children: [clear, suffixIcon]);
}

/// Assembles and resolves the complete [InputDecoration] for [field].
@internal
InputDecoration buildMRETextFieldDecoration({
  required MRETextField field,
  required ThemeData theme,
  required MREFieldsTheme tokens,
  required MREWindowSize size,
  required bool hasText,
  required VoidCallback onClear,
}) {
  final effectiveSuffix = composeMRETextFieldSuffix(
    suffixIcon: field.suffixIcon,
    showClear:
        field.showClearButton && hasText && field.enabled && !field.readOnly,
    onClear: onClear,
    clearTooltip: field.clearTooltip ?? tokens.strings.clearTooltip,
  );
  final base = field.decoration ?? const InputDecoration();
  final rawError = field.errorText;
  final hasError = rawError != null && rawError.isNotEmpty;
  final useCustomOrHiddenError =
      hasError &&
      (!field.showErrorText ||
          (field.errorBuilder ?? tokens.errorBuilder) != null);

  InputDecoration merged = base.copyWith(
    hintText: field.hintText,
    labelText: field.labelText,
    label: field.label,
    helperText: field.helperText,
    prefixIcon: field.prefixIcon,
    prefix: field.prefix,
    suffix: field.suffix,
    suffixIcon: effectiveSuffix,
  );
  if (hasError) {
    if (!useCustomOrHiddenError) {
      merged = merged.copyWith(errorText: rawError);
    } else if (field.showErrorBorder) {
      merged = merged.copyWith(error: const SizedBox.shrink());
    }
  }
  return resolveMRETextFieldDecoration(
    base: merged,
    theme: theme,
    size: size,
    borderRadius: field.borderRadius,
    contentPadding: field.contentPadding,
  );
}

/// Default adaptive selection toolbar for `MRETextField`.
@internal
Widget buildMREDefaultContextMenu(
  BuildContext context,
  EditableTextState state,
) => AdaptiveTextSelectionToolbar.editableText(editableTextState: state);

/// Wraps [child] in [MRETextComposer] when [attachments] are active, and
/// appends any custom `errorBuilder` widget underneath.
@internal
Widget wrapMRETextFieldSurface({
  required BuildContext context,
  required MRETextField field,
  required MREFieldsTheme tokens,
  required InputDecoration decoration,
  required FocusNode focusNode,
  required Widget? attachments,
  required Widget child,
}) {
  final composed = attachments == null
      ? child
      : MRETextComposer(
          decoration: decoration.copyWith(enabled: field.enabled),
          focusNode: focusNode,
          attachments: attachments,
          expands: field.expands,
          child: child,
        );
  final rawError = field.errorText;
  final builder = field.errorBuilder ?? tokens.errorBuilder;
  if (rawError == null ||
      rawError.isEmpty ||
      !field.showErrorText ||
      builder == null) {
    return composed;
  }
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      composed,
      if (!field.showErrorBorder) const SizedBox(height: 6),
      builder(context, rawError),
    ],
  );
}
