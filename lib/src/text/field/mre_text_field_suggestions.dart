import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import 'mre_suggestion_bar.dart';
import 'mre_suggestion_keyboard.dart';

/// Space between the field and its suggestions.
const double _suggestionGap = 6;

/// The suggestions under a text field.
///
/// Shows the matches for the text while [focusNode] has focus, and nothing
/// otherwise. It rebuilds on text, focus and keyboard highlight changes only.
@internal
class MRETextFieldSuggestions extends StatelessWidget {
  /// Creates the suggestions for [controller].
  const MRETextFieldSuggestions({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.suggestions,
    required this.limit,
    required this.onSelected,
    this.keyController,
  });

  /// The text to match.
  final TextEditingController controller;

  /// The focus of the field. Suggestions show only while it has focus.
  final FocusNode focusNode;

  /// Every suggestion.
  final List<String> suggestions;

  /// The most matches to show.
  final int limit;

  /// Called with the suggestion the user picks.
  final ValueChanged<String> onSelected;

  /// Optional keyboard highlight/dismiss controller.
  final MRESuggestionKeyController? keyController;

  /// Wraps [field] with keyboard suggestion navigation and the suggestion bar
  /// when [suggestions] is non-null and editable.
  static Widget wrap({
    required Widget field,
    required List<String>? suggestions,
    required bool editable,
    required bool multiline,
    required int limit,
    required TextEditingController controller,
    required FocusNode focusNode,
    required MRESuggestionKeyController keyController,
    required ValueChanged<String> onSelected,
  }) {
    if (suggestions == null || !editable) {
      return field;
    }
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, event) => keyController.handleKeyEvent(
        event,
        suggestions: suggestions,
        limit: limit,
        multiline: multiline,
        onSelected: onSelected,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          MRETextFieldSuggestions(
            controller: controller,
            focusNode: focusNode,
            suggestions: suggestions,
            limit: limit,
            keyController: keyController,
            onSelected: onSelected,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, focusNode, ?keyController]),
      builder: (context, _) {
        if (!focusNode.hasFocus || (keyController?.dismissed ?? false)) {
          return const SizedBox.shrink();
        }
        final matches = mreFilterSuggestions(
          suggestions,
          controller.text,
          limit: limit,
        );
        if (matches.isEmpty) {
          return const SizedBox.shrink();
        }
        final highlight = keyController?.highlightedIndex ?? -1;
        // A tap on a suggestion is a tap inside the field. Without the tap
        // region it would count as a tap outside, unfocus the field, and hide
        // the suggestion before the tap ends.
        return TextFieldTapRegion(
          child: Padding(
            padding: const EdgeInsets.only(top: _suggestionGap),
            child: MRESuggestionBar(
              suggestions: matches,
              highlightedIndex: highlight >= 0 ? highlight : null,
              onSelected: onSelected,
            ),
          ),
        );
      },
    );
  }
}
