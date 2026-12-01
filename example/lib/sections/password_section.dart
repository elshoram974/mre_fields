import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

import 'section_card.dart';

/// Interactive demo section for `MREPasswordFormField`.
class PasswordSection extends StatelessWidget {
  /// Creates the section.
  const PasswordSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Password field',
      subtitle:
          'Visibility toggle alongside clear, left-to-right direction lock in RTL, '
          'and hardware Caps Lock warning.',
      child: MREPasswordFormField(
        labelText: 'Password',
        hintText: 'Minimum 8 characters',
        minLength: 8,
        showClearButton: true,
      ),
    );
  }
}
