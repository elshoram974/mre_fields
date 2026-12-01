import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mre_fields/mre_fields.dart';

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  group('MREDebouncer and onChangedDebounced', () {
    testWidgets('coalesces rapid edits and cancels on dispose', (tester) async {
      final immediate = <String>[];
      final debounced = <String>[];

      await _pump(
        tester,
        MRETextField(
          debounceDuration: const Duration(milliseconds: 200),
          onChanged: immediate.add,
          onChangedDebounced: debounced.add,
        ),
      );

      await tester.enterText(find.byType(TextField), 'c');
      await tester.pump(const Duration(milliseconds: 80));
      await tester.enterText(find.byType(TextField), 'ca');
      await tester.pump(const Duration(milliseconds: 80));
      await tester.enterText(find.byType(TextField), 'cai');
      expect(immediate, ['c', 'ca', 'cai']);
      expect(debounced, isEmpty);

      await tester.pump(const Duration(milliseconds: 200));
      expect(debounced, ['cai']);

      // Unmount while another debounced callback is pending -> must not fire.
      await tester.enterText(find.byType(TextField), 'cairo');
      await _pump(tester, const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 300));
      expect(debounced, ['cai']);
    });
  });

  group('Suggestion keyboard navigation', () {
    testWidgets('ArrowDown, ArrowUp, Enter selects and Escape dismisses', (
      tester,
    ) async {
      final picked = <String>[];
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await _pump(
        tester,
        MRETextField(
          controller: controller,
          autofocus: true,
          suggestions: const ['Cairo', 'Alexandria', 'Giza'],
          onSuggestionSelected: picked.add,
        ),
      );
      await tester.pump();

      expect(find.byType(ActionChip), findsNWidgets(3));

      // ArrowDown highlights 'Cairo' (index 0), ArrowDown again highlights 'Alexandria' (index 1)
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      // Enter picks 'Alexandria'
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(controller.text, 'Alexandria');
      expect(picked, ['Alexandria']);

      // Clear text so suggestions reappear, then press Escape to dismiss
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      expect(find.byType(ActionChip), findsNWidgets(3));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.byType(ActionChip), findsNothing);
    });
  });
}
