import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../model/mre_password_rules.dart';

/// Status of a single [MREPasswordRules] requirement for a given password.
///
/// {@category Password}
@immutable
class MREPasswordRuleStatus {
  /// Creates a single password rule status snapshot.
  const MREPasswordRuleStatus({
    required this.rule,
    required this.label,
    required this.isSatisfied,
  });

  /// Which rule this item represents.
  final MREPasswordError rule;

  /// Localized human-readable description of the rule.
  final String label;

  /// Whether the current password satisfies this rule.
  final bool isSatisfied;

  @override
  bool operator ==(Object other) {
    return other is MREPasswordRuleStatus &&
        other.rule == rule &&
        other.label == label &&
        other.isSatisfied == isSatisfied;
  }

  @override
  int get hashCode => Object.hash(rule, label, isSatisfied);
}

/// Complete headless evaluation of a password against [MREPasswordRules].
///
/// Produced by `MREPasswordValidators.evaluate` for use in state management
/// (BLoC, Cubit, Riverpod), custom strength meters, or `MREPasswordChecklist`:
///
/// {@example /doc/snippets/password.dart#custom_checklist}
///
/// {@category Password}
@immutable
class MREPasswordEvaluation {
  /// Creates an evaluation snapshot.
  const MREPasswordEvaluation({
    required this.password,
    required this.errors,
    required this.items,
    this.isConfirmationMatch = true,
    this.firstErrorMessage,
  });

  /// Evaluated password text.
  final String password;

  /// Every [MREPasswordError] broken by [password] (empty when all rules pass).
  final List<MREPasswordError> errors;

  /// Checklist items with localized labels and satisfaction flags.
  final List<MREPasswordRuleStatus> items;

  /// Whether [password] matches the confirmation target (`true` when no
  /// confirmation target was supplied).
  final bool isConfirmationMatch;

  /// Localized message for the first failing rule or confirmation mismatch, or
  /// `null` when [isValid] is `true`.
  final String? firstErrorMessage;

  /// Number of checklist [items] currently satisfied.
  int get satisfiedCount => items.where((item) => item.isSatisfied).length;

  /// Total number of checklist [items].
  int get totalCount => items.length;

  /// Fraction (`0.0` to `1.0`) of checklist [items] satisfied — ready to drive
  /// a strength bar such as `LinearProgressIndicator(value: eval.progress)`.
  double get progress {
    if (password.isEmpty || items.isEmpty) return 0;
    return satisfiedCount / items.length;
  }

  /// Whether [password] passes every rule in [errors] and [isConfirmationMatch].
  bool get isValid => errors.isEmpty && isConfirmationMatch;

  @override
  bool operator ==(Object other) {
    return other is MREPasswordEvaluation &&
        other.password == password &&
        other.isConfirmationMatch == isConfirmationMatch &&
        other.firstErrorMessage == firstErrorMessage &&
        listEquals(other.errors, errors) &&
        listEquals(other.items, items);
  }

  @override
  int get hashCode => Object.hash(
    password,
    isConfirmationMatch,
    firstErrorMessage,
    Object.hashAll(errors),
    Object.hashAll(items),
  );
}

/// Builds a custom password checklist or strength indicator from [evaluation].
///
/// {@category Password}
typedef MREPasswordChecklistBuilder = Widget Function(
  BuildContext context,
  MREPasswordEvaluation evaluation,
);
