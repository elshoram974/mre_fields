import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Semantic autofill presets for `MRETextField` and `MRETextFormField`.
///
/// Setting `autofillKind` configures platform `autofillHints` together with
/// matching defaults for keyboard type, capitalization, autocorrect, and
/// left-to-right direction lock where appropriate (explicit widget parameters
/// still win):
///
/// {@example /doc/snippets/validation.dart#autofill}
///
/// {@category Fields}
enum MREAutofillKind {
  /// Email address (`AutofillHints.email`, LTR, email keyboard).
  email,

  /// Existing account username (`AutofillHints.username`).
  username,

  /// New account username (`AutofillHints.newUsername`).
  newUsername,

  /// Full person name (`AutofillHints.name`, word capitalization).
  name,

  /// First / given name (`AutofillHints.givenName`, word capitalization).
  givenName,

  /// Last / family name (`AutofillHints.familyName`, word capitalization).
  familyName,

  /// Company or organization (`AutofillHints.organizationName`).
  organization,

  /// Full street address (`AutofillHints.fullStreetAddress`).
  streetAddress,

  /// City / locality (`AutofillHints.addressCity`).
  city,

  /// Region / state / province (`AutofillHints.addressState`).
  region,

  /// Country name (`AutofillHints.countryName`).
  countryName,

  /// Postal or ZIP code (`AutofillHints.postalCode`, LTR).
  postalCode,

  /// Website URL (`AutofillHints.url`, LTR, URL keyboard).
  url,

  /// Payment card number (`AutofillHints.creditCardNumber`, LTR, number keyboard).
  creditCardNumber;

  /// Platform [AutofillHints] associated with this preset.
  List<String> get hints => switch (this) {
    MREAutofillKind.email => const [AutofillHints.email],
    MREAutofillKind.username => const [AutofillHints.username],
    MREAutofillKind.newUsername => const [AutofillHints.newUsername],
    MREAutofillKind.name => const [AutofillHints.name],
    MREAutofillKind.givenName => const [AutofillHints.givenName],
    MREAutofillKind.familyName => const [AutofillHints.familyName],
    MREAutofillKind.organization => const [AutofillHints.organizationName],
    MREAutofillKind.streetAddress => const [AutofillHints.fullStreetAddress],
    MREAutofillKind.city => const [AutofillHints.addressCity],
    MREAutofillKind.region => const [AutofillHints.addressState],
    MREAutofillKind.countryName => const [AutofillHints.countryName],
    MREAutofillKind.postalCode => const [AutofillHints.postalCode],
    MREAutofillKind.url => const [AutofillHints.url],
    MREAutofillKind.creditCardNumber => const [AutofillHints.creditCardNumber],
  };

  /// Default keyboard type for this preset.
  TextInputType get keyboardType => switch (this) {
    MREAutofillKind.email => TextInputType.emailAddress,
    MREAutofillKind.url => TextInputType.url,
    MREAutofillKind.name ||
    MREAutofillKind.givenName ||
    MREAutofillKind.familyName => TextInputType.name,
    MREAutofillKind.streetAddress => TextInputType.streetAddress,
    MREAutofillKind.creditCardNumber => TextInputType.number,
    MREAutofillKind.postalCode => TextInputType.visiblePassword,
    _ => TextInputType.text,
  };

  /// Forced text direction when the preset is always left-to-right, or null when
  /// live Unicode direction detection should apply.
  TextDirection? get defaultDirection => switch (this) {
    MREAutofillKind.email ||
    MREAutofillKind.url ||
    MREAutofillKind.postalCode ||
    MREAutofillKind.creditCardNumber => TextDirection.ltr,
    _ => null,
  };

  /// Default capitalization for this preset.
  TextCapitalization get capitalization => switch (this) {
    MREAutofillKind.name ||
    MREAutofillKind.givenName ||
    MREAutofillKind.familyName ||
    MREAutofillKind.city ||
    MREAutofillKind.countryName => TextCapitalization.words,
    _ => TextCapitalization.none,
  };

  /// Whether autocorrect stays enabled by default for this preset.
  bool get autocorrect => switch (this) {
    MREAutofillKind.email ||
    MREAutofillKind.username ||
    MREAutofillKind.newUsername ||
    MREAutofillKind.url ||
    MREAutofillKind.postalCode ||
    MREAutofillKind.creditCardNumber => false,
    _ => true,
  };

  /// Resolves capitalization against an explicit [value].
  TextCapitalization resolveCapitalization(TextCapitalization value) =>
      value == TextCapitalization.none ? capitalization : value;

  /// Resolves autofill hints when editable.
  Iterable<String>? resolveHints(
    Iterable<String>? explicit, {
    required bool editable,
  }) => editable ? (explicit ?? hints) : null;
}

/// Finishes the current platform autofill session so password managers and
/// address stores save (`save: true`) or discard (`save: false`) entered values.
///
/// {@category Fields}
void mreFinishAutofill({bool save = true}) {
  TextInput.finishAutofillContext(shouldSave: save);
}

/// Groups related autofillable fields (such as email + password, or address +
/// phone) so the OS autofill service fills and saves them together.
///
/// {@example /doc/snippets/validation.dart#autofill}
///
/// {@category Fields}
class MREAutofillScope extends StatelessWidget {
  /// Creates an autofill scope around [child].
  const MREAutofillScope({
    super.key,
    required this.child,
    this.onDisposeAction = AutofillContextAction.commit,
  });

  /// Descendant form or fields participating in the same autofill transaction.
  final Widget child;

  /// Action taken if the scope unmounts before [mreFinishAutofill] is called.
  final AutofillContextAction onDisposeAction;

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(onDisposeAction: onDisposeAction, child: child);
  }
}
