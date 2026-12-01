Every rule behind the widgets is also a plain function or class. Use them in a
view model, a report, a validator or a test, with no widget on screen.

## Everything you can call without a widget

| Name | Kind | Does |
|---|---|---|
| `detectTextDirection(text, fallback:)` | function | Direction of the first word with a letter, or the fallback |
| `detectStrongTextDirection(text)` | function | The same, but `null` when there is no letter |
| `String.textDirection`, `isRtl`, `directionOr`, `autoTextAlign` | extension | The same checks as getters |
| `safeDisplayText(text)` | function | Replaces unpaired surrogates that make Flutter throw |
| `mreFilterSuggestions(all, query, limit:)` | function | The suggestions that match a query, ignoring case |
| `mreFoldSearchText(text)` | function | Text folded for a forgiving search: case, accents, Arabic hamza and vowel marks, digits |
| `mreSniffImageMimeType(bytes)` | function | The image type from the first bytes, or `null` |
| `MREPastedImage` | class | An image as bytes, type and name |
| `MREAttachmentsController` | class | Holds, adds, removes and replaces images, and notifies |
| `MREImagePasteBehavior` and its three subclasses | classes | The rules for limits and callbacks |
| `MREClipboardImageReader` | interface | Reads the clipboard; fake it in tests |
| `MREValidators` (`isEmail`, `isUrl`, `check`, `checkAll`) | class | Composable & headless string validators with zero widget needed |
| `MREPasswordRules`, `MREPasswordValidators.evaluate` | classes | Headless password rule checking, localized checklist statuses, and `0..1` strength progress |
| `MREPhoneValidators.check`, `MREAmountValidators.check`, `MREOtpValidators.validate` | functions | Direct localized validation of phone numbers, amounts, and OTP codes outside fields |
| `mreExtractOtpFromSms(message, length:, mode:)` | function | Extracts an OTP token from a full SMS body (ASCII, Arabic-Indic, Persian digits) |
| `MREFieldsTheme`, `MREFieldsStrings`, `MREValidationStrings`, `MREWindowSize` | classes | Tokens, texts, global `errorBuilder`, and width classification |

## Text direction

<!-- snippet: direction_functions -->
```dart
final direction = detectTextDirection(name, fallback: TextDirection.ltr);
final strong = detectStrongTextDirection(name); // null when no letter
final side = name.autoTextAlign;
```

<!-- snippet: getters -->
```dart
final rtl = text.isRtl;
final fallback = text.directionOr(TextDirection.ltr);
```

## Clean text

<!-- snippet: sanitize -->
```dart
final clean = safeDisplayText(pasted); // lone surrogates become U+FFFD
```

## Filter suggestions

<!-- snippet: filter -->
```dart
const cities = ['Cairo', 'Alexandria', 'Giza', 'Luxor', 'Aswan'];
final matches = mreFilterSuggestions(cities, query, limit: 3);
```

## Search text

`mreFoldSearchText` makes two spellings of the same word equal: `Åland` and
`aland`, `Côte d’Ivoire` and `cote divoire`, `الإمارات` and `الامارات`, `مَصْر` and
`مصر`, `+٩٧١` and `971`. Fold the text and the query, then compare words.

<!-- snippet: fold_search -->
```dart
final words = mreFoldSearchText(query).split(' ');
final found = [
  for (final name in names)
    if (words.every(mreFoldSearchText(name).contains)) name,
];
```

## Check an image

<!-- snippet: sniff -->
```dart
final type = mreSniffImageMimeType(
  upload,
); // 'image/png', 'image/jpeg', ... or null
final isPng = type == 'image/png';
```

## Keep images without a widget

<!-- snippet: collect -->
```dart
final controller = MREAttachmentsController();
for (final image in pasted) {
  controller.add(image);
}
controller.addListener(() {
  // Runs on every add, remove and replace.
});
```
