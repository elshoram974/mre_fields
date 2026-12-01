import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

import 'demo_frame.dart';

const _demoRules = MREPasswordRules(
  minLength: 8,
  requireUppercase: true,
  requireLowercase: true,
  requireDigit: true,
  requireSymbol: true,
);

/// Password creation checklist, masking, and visibility toggle. Recorded for
/// `doc/images/password-field.gif`.
class PasswordDemo extends StatefulWidget {
  /// Creates the demo page.
  const PasswordDemo({super.key});

  @override
  State<PasswordDemo> createState() => _PasswordDemoState();
}

class _PasswordDemoState extends State<PasswordDemo> {
  String _password = '';
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final errors = _demoRules.check(_password);
    final valid = errors.isEmpty;

    return DemoFrame(
      title: 'Password field',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          MREPasswordFormField(
            labelText: 'Create password',
            hintText: 'Upper, lower, digit & symbol',
            isNewPassword: true,
            rules: _demoRules,
            showChecklist: true,
            required: false,
            showClearButton: true,
            onChanged: (value) => setState(() => _password = value),
            onVisibilityChanged: (obscured) =>
                setState(() => _obscured = obscured),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color:
                  (valid ? scheme.primaryContainer : scheme.secondaryContainer)
                      .withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  valid
                      ? 'Strong password ready'
                      : _password.isEmpty
                      ? 'Waiting for password'
                      : '${errors.length} rule(s) remaining',
                  style: text.labelLarge,
                ),
                Text(
                  _obscured ? 'Obscured (•)' : 'Visible',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
