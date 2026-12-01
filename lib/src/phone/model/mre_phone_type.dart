/// The kind of line a phone number belongs to.
///
/// Pass a set to `MREPhoneField.allowedTypes`, `MREPhoneFormField.allowedTypes`,
/// `MREPhoneNumber.parse`, `MREPhoneNumber.national` or
/// `MREPhoneValidators.valid` to accept only certain number types, such as
/// `{MREPhoneType.mobile}`.
///
/// See also:
///
///  * `MREPhoneNumber.types`, the types a parsed number matches.
///  * `MRECountry.exampleNumber`, an example number of a given type.
///
/// {@category Phone}
enum MREPhoneType {
  /// A mobile line.
  mobile,

  /// A geographic landline.
  fixedLine,

  /// Voice over IP.
  voip,

  /// A toll-free number.
  tollFree,

  /// A premium-rate number.
  premiumRate,

  /// A shared-cost number.
  sharedCost,

  /// A personal number routed to another line.
  personalNumber,

  /// A universal access number.
  uan,

  /// A pager number.
  pager,

  /// A voicemail access number.
  voiceMail,
}
