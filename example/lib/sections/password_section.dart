import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

import 'section_card.dart';

/// Interactive demo section for `MREPasswordFormField` with strength rules and
/// confirmation matching.
class PasswordSection extends StatefulWidget {
  /// Creates the section.
  const PasswordSection({super.key});

  @override
  State<PasswordSection> createState() => _PasswordSectionState();
}

class _PasswordSectionState extends State<PasswordSection> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Password field',
      subtitle:
          'Live strength checklist (MREPasswordRules.strong), confirmation matching, '
          'visibility toggle alongside clear, LTR lock in RTL, and Caps Lock warning.',
      child: MREAutofillScope(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            MREPasswordFormField(
              controller: _password,
              labelText: 'Create password',
              hintText: '8+ chars, upper, lower, digit, symbol',
              isNewPassword: true,
              rules: MREPasswordRules.strong,
              showChecklist: true,
              showClearButton: true,
            ),
            MREPasswordFormField(
              labelText: 'Confirm password',
              isNewPassword: true,
              confirmOf: () => _password.text,
              showClearButton: true,
            ),
          ],
        ),
      ),
    );
  }
}
