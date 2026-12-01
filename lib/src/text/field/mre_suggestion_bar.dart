import 'package:material_ui/material_ui.dart';

/// Space between two suggestion chips.
const double _suggestionSpacing = 8;

/// Returns the suggestions in [all] that match [query], at most [limit].
///
/// A suggestion matches when it contains [query], ignoring case, and is not
/// equal to it. An empty [query] matches everything. The search stops as soon
/// as [limit] matches are found.
///
/// {@category Fields}
List<String> mreFilterSuggestions(
  List<String> all,
  String query, {
  int limit = 20,
}) {
  final needle = query.trim().toLowerCase();
  final matches = <String>[];

  for (final suggestion in all) {
    if (matches.length >= limit) {
      break;
    }
    final lower = suggestion.toLowerCase();
    if (needle.isEmpty || (lower.contains(needle) && lower != needle)) {
      matches.add(suggestion);
    }
  }
  return matches;
}

/// A row of tappable suggestions that scrolls sideways.
///
/// It sizes itself to the text, so it does not clip at large text scales.
/// [MRETextField] shows it under the field while the field has focus.
///
/// {@example /doc/snippets/text_field.dart#suggestion_bar}
///
/// {@category Fields}
class MRESuggestionBar extends StatelessWidget {
  /// Creates a suggestion bar.
  const MRESuggestionBar({
    super.key,
    required this.suggestions,
    required this.onSelected,
    this.highlightedIndex,
    this.itemBuilder,
  });

  /// The suggestions to show, in order.
  final List<String> suggestions;

  /// Called with the suggestion the user taps.
  final ValueChanged<String> onSelected;

  /// Optional index highlighted during keyboard arrow navigation.
  final int? highlightedIndex;

  /// Builds one suggestion. Defaults to an [ActionChip]. Call `select` when the
  /// user picks it.
  final Widget Function(
    BuildContext context,
    String suggestion,
    VoidCallback select,
  )?
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: _suggestionSpacing,
        children: [
          for (var i = 0; i < suggestions.length; i++)
            itemBuilder?.call(
                  context,
                  suggestions[i],
                  () => onSelected(suggestions[i]),
                ) ??
                ActionChip(
                  backgroundColor: highlightedIndex == i
                      ? scheme.secondaryContainer
                      : null,
                  side: highlightedIndex == i
                      ? BorderSide(color: scheme.primary)
                      : null,
                  label: Text(suggestions[i]),
                  onPressed: () => onSelected(suggestions[i]),
                ),
        ],
      ),
    );
  }
}
