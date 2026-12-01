import 'package:material_ui/material_ui.dart';

import '../../theme/mre_fields_theme.dart';
import '../model/mre_password_rules.dart';
import '../validation/mre_password_validators.dart';

const double _checklistItemSpacing = 4;
const double _checklistIconGap = 8;
const double _checklistIconSize = 16;

/// Live checklist of [MREPasswordRules] showing which password requirements
/// are met as the user types.
///
/// Shown automatically below `MREPasswordFormField` when `showChecklist: true`,
/// or usable standalone next to any password input:
///
/// {@example /doc/snippets/password.dart#rules}
///
/// {@category Password}
class MREPasswordChecklist extends StatelessWidget {
  /// Creates a live password requirements checklist.
  const MREPasswordChecklist({
    super.key,
    required this.password,
    this.rules = MREPasswordRules.strong,
    this.identity = const [],
    this.labelBuilder,
  });

  /// Current password text to evaluate.
  final String password;

  /// Rules displayed and checked.
  final MREPasswordRules rules;

  /// User identity tokens disallowed when checking [MREPasswordError.containsIdentity].
  final Iterable<String> identity;

  /// Optional label override per [MREPasswordError].
  final String Function(MREPasswordError rule)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = MREFieldsTheme.of(context).strings;
    final broken = password.isEmpty
        ? rules.activeRules.toSet()
        : rules.check(password, identity: identity).toSet();

    final items = [
      ...rules.activeRules,
      if (identity.isNotEmpty) MREPasswordError.containsIdentity,
    ];
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _checklistItemSpacing,
      children: [
        for (final rule in items)
          _ChecklistRow(
            satisfied: password.isNotEmpty && !broken.contains(rule),
            label:
                labelBuilder?.call(rule) ??
                (rule == MREPasswordError.tooShort
                    ? strings.validation.tooShortFor(rules.minLength)
                    : strings.passwordError(rule, rules: rules)),
            activeColor: scheme.primary,
            mutedColor: scheme.onSurfaceVariant,
            textStyle: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.satisfied,
    required this.label,
    required this.activeColor,
    required this.mutedColor,
    this.textStyle,
  });

  final bool satisfied;
  final String label;
  final Color activeColor;
  final Color mutedColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final color = satisfied ? activeColor : mutedColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          satisfied
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: _checklistIconSize,
          color: color,
        ),
        const SizedBox(width: _checklistIconGap),
        Flexible(
          child: Text(label, style: textStyle?.copyWith(color: color)),
        ),
      ],
    );
  }
}
