import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

/// Visual box for a single character of an `MREOtpField`.
@internal
class MREOtpCell extends StatelessWidget {
  const MREOtpCell({
    super.key,
    required this.character,
    required this.isFocused,
    required this.hasError,
    required this.enabled,
    required this.width,
    required this.height,
    required this.borderRadius,
    this.textStyle,
    this.onTap,
  });

  final String character;
  final bool isFocused;
  final bool hasError;
  final bool enabled;
  final double width;
  final double height;
  final double borderRadius;
  final TextStyle? textStyle;
  final VoidCallback? onTap;

  static const double _focusedBorderWidth = 2;
  static const double _defaultBorderWidth = 1;
  static const double _disabledAlpha = 0.38;
  static const double _cursorWidth = 2;
  static const double _cursorHeightFactor = 0.45;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final defaultStyle =
        theme.textTheme.titleLarge ?? const TextStyle(fontSize: 20);
    final resolvedStyle = (textStyle ?? defaultStyle).copyWith(
      color: enabled
          ? (textStyle?.color ?? scheme.onSurface)
          : scheme.onSurface.withValues(alpha: _disabledAlpha),
    );

    final Color borderColor;
    if (!enabled) {
      borderColor = scheme.onSurface.withValues(alpha: _disabledAlpha);
    } else if (hasError) {
      borderColor = scheme.error;
    } else if (isFocused) {
      borderColor = scheme.primary;
    } else {
      borderColor = scheme.outline;
    }

    final fillColor = theme.inputDecorationTheme.filled
        ? (theme.inputDecorationTheme.fillColor ??
              scheme.surfaceContainerHighest)
        : null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: borderColor,
            width: isFocused && enabled
                ? _focusedBorderWidth
                : _defaultBorderWidth,
          ),
        ),
        child: character.isNotEmpty
            ? Text(
                character,
                textDirection: TextDirection.ltr,
                style: resolvedStyle,
                maxLines: 1,
              )
            : isFocused && enabled
            ? Container(
                width: _cursorWidth,
                height: height * _cursorHeightFactor,
                color: hasError ? scheme.error : scheme.primary,
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
