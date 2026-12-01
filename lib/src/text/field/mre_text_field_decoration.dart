import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import '../../theme/mre_fields_theme.dart';
import '../../theme/mre_window_size.dart';
import 'mre_field_clear_button.dart';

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

/// Assembles and resolves the complete [InputDecoration] for `MRETextField`.
@internal
InputDecoration buildMRETextFieldDecoration({
  required InputDecoration? base,
  required ThemeData theme,
  required MREFieldsTheme tokens,
  required MREWindowSize size,
  required bool showClear,
  required VoidCallback onClear,
  String? hintText,
  String? labelText,
  Widget? label,
  String? helperText,
  String? errorText,
  Widget? prefixIcon,
  Widget? prefix,
  Widget? suffix,
  Widget? suffixIcon,
  String? clearTooltip,
  double? borderRadius,
  EdgeInsetsGeometry? contentPadding,
}) {
  final effectiveSuffix = composeMRETextFieldSuffix(
    suffixIcon: suffixIcon,
    showClear: showClear,
    onClear: onClear,
    clearTooltip: clearTooltip ?? tokens.strings.clearTooltip,
  );
  final merged = (base ?? const InputDecoration()).copyWith(
    hintText: hintText,
    labelText: labelText,
    label: label,
    helperText: helperText,
    errorText: errorText,
    prefixIcon: prefixIcon,
    prefix: prefix,
    suffix: suffix,
    suffixIcon: effectiveSuffix,
  );
  return resolveMRETextFieldDecoration(
    base: merged,
    theme: theme,
    size: size,
    borderRadius: borderRadius,
    contentPadding: contentPadding,
  );
}
