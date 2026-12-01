import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

import 'mre_suggestion_bar.dart';

/// Tracks keyboard highlight and Escape dismissal for `MRETextFieldSuggestions`.
@internal
class MRESuggestionKeyController extends ChangeNotifier {
  MRESuggestionKeyController(TextEditingController controller)
    : _controller = controller,
      _lastText = controller.text {
    _controller.addListener(_onTextChanged);
  }

  TextEditingController _controller;
  String _lastText;
  int _highlightedIndex = -1;
  bool _dismissed = false;

  int get highlightedIndex => _highlightedIndex;
  bool get dismissed => _dismissed;

  void follow(TextEditingController next) {
    if (identical(_controller, next)) return;
    _controller.removeListener(_onTextChanged);
    _controller = next;
    _lastText = next.text;
    reset();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (_controller.text == _lastText) return;
    _lastText = _controller.text;
    if (_highlightedIndex != -1 || _dismissed) {
      _highlightedIndex = -1;
      _dismissed = false;
      notifyListeners();
    }
  }

  void reset() {
    if (_highlightedIndex == -1 && !_dismissed) return;
    _highlightedIndex = -1;
    _dismissed = false;
    notifyListeners();
  }

  KeyEventResult handleKeyEvent(
    KeyEvent event, {
    required List<String> suggestions,
    required int limit,
    required bool multiline,
    required ValueChanged<String> onSelected,
  }) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final matches = mreFilterSuggestions(
      suggestions,
      _controller.text,
      limit: limit,
    );
    if (matches.isEmpty) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      if (multiline &&
          _highlightedIndex == -1 &&
          !HardwareKeyboard.instance.isAltPressed) {
        return KeyEventResult.ignored;
      }
      _dismissed = false;
      _highlightedIndex = (_highlightedIndex + 1) % matches.length;
      notifyListeners();
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowUp) {
      if (multiline &&
          _highlightedIndex == -1 &&
          !HardwareKeyboard.instance.isAltPressed) {
        return KeyEventResult.ignored;
      }
      _dismissed = false;
      _highlightedIndex = _highlightedIndex <= 0
          ? matches.length - 1
          : _highlightedIndex - 1;
      notifyListeners();
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.escape) {
      if (!_dismissed) {
        _dismissed = true;
        _highlightedIndex = -1;
        notifyListeners();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if ((key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter) &&
        !_dismissed &&
        _highlightedIndex >= 0 &&
        _highlightedIndex < matches.length) {
      final picked = matches[_highlightedIndex];
      _highlightedIndex = -1;
      notifyListeners();
      onSelected(picked);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    super.dispose();
  }
}
