import 'package:flutter/widgets.dart';

/// Builds a custom validation error widget below an `mre_fields` input.
///
/// Called only when the field has a non-empty error message and
/// `showErrorText` is `true`. Set it on a single field (`errorBuilder`) or
/// globally for the whole app on `MREFieldsTheme.errorBuilder`:
///
/// {@example /doc/snippets/validation.dart#custom_error}
///
/// {@category Validation}
typedef MREFieldErrorBuilder = Widget Function(
  BuildContext context,
  String errorText,
);
