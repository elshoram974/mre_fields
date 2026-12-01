import 'package:material_ui/material_ui.dart';

const double _toggleIconSize = 20;

/// Eye button that toggles password visibility.
///
/// Used inside `MREPasswordField`, or standalone in custom fields:
///
/// {@example /doc/snippets/password.dart#toggle}
///
/// {@category Password}
class MREPasswordVisibilityButton extends StatelessWidget {
  /// Creates a password visibility toggle button.
  const MREPasswordVisibilityButton({
    super.key,
    required this.obscured,
    required this.onPressed,
    this.showTooltip,
    this.hideTooltip,
    this.showIcon = Icons.visibility_outlined,
    this.hideIcon = Icons.visibility_off_outlined,
  });

  /// Whether the password is currently hidden.
  final bool obscured;

  /// Called when the user taps the toggle, or null when disabled.
  final VoidCallback? onPressed;

  /// Tooltip and screen-reader label when [obscured] is true ("Show password").
  final String? showTooltip;

  /// Tooltip and screen-reader label when [obscured] is false ("Hide password").
  final String? hideTooltip;

  /// Icon displayed when [obscured] is true.
  final IconData showIcon;

  /// Icon displayed when [obscured] is false.
  final IconData hideIcon;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(obscured ? showIcon : hideIcon, size: _toggleIconSize),
      tooltip: obscured ? showTooltip : hideTooltip,
      onPressed: onPressed,
    );
  }
}
