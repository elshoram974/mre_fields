import 'dart:ui' show Locale;

import 'mre_fields_strings.dart';
import 'mre_validation_strings.dart';

/// The texts that come with the package, one set per language.
///
/// A field picks the set of the app's current locale (from `Localizations`)
/// when `MREFieldsTheme.strings` is not set. Built in: `en` and `ar`. An
/// unsupported language falls back to English.
///
/// To change a few texts and keep the rest of the language:
///
/// ```dart
/// MREFieldsTheme(
///   strings: MREFieldsTranslations.forLocale(const Locale('ar'))
///       .copyWith(clearTooltip: 'إزالة'),
/// )
/// ```
///
/// {@category Theme}
abstract final class MREFieldsTranslations {
  /// The language codes that have a built-in text set.
  static const List<String> supportedLanguageCodes = ['en', 'ar'];

  /// The built-in texts for [locale], or English.
  static MREFieldsStrings forLocale(Locale? locale) =>
      switch (locale?.languageCode) {
        'ar' => arabic,
        _ => english,
      };

  /// English texts, the default of every field.
  static const MREFieldsStrings english = MREFieldsStrings();

  /// Arabic texts, in clear standard Arabic.
  static const MREFieldsStrings arabic = MREFieldsStrings(
    clearTooltip: 'مسح',
    countryPickerTitle: 'اختر الدولة',
    countrySearchHint: 'ابحث عن دولة أو رمز',
    noCountriesFound: 'لا توجد دول',
    removeImageTooltip: 'إزالة الصورة',
    replaceImageTooltip: 'استبدال الصورة',
    closeViewerTooltip: 'إغلاق',
    pasteImageLabel: 'لصق صورة',
    attachedImageLabel: 'صورة مرفقة',
    phoneTooShort: 'رقم الهاتف أقصر من المطلوب',
    phoneTooLong: 'رقم الهاتف أطول من المطلوب',
    phoneInvalid: 'رقم الهاتف غير صحيح',
    phoneUnknownCountry: 'رمز الدولة غير معروف',
    phoneCountryNotAllowed: 'أرقام هذه الدولة غير مقبولة',
    phoneMissingCountry: 'اختر الدولة',
    phoneTypeNotAllowed: 'نوع رقم الهاتف غير مقبول',
    amountInvalid: 'أدخل مبلغاً صحيحاً',
    amountNegativeNotAllowed: 'لا يُسمح بالمبالغ السالبة',
    amountZeroNotAllowed: 'يجب أن يكون المبلغ أكبر من صفر',
    amountBelowMinimum: 'المبلغ أقل من الحد الأدنى',
    amountAboveMaximum: 'المبلغ أكبر من الحد الأقصى',
    amountTooManyDecimals: 'عدد الخانات العشرية أكبر من المسموح',
    otpIncomplete: 'أدخل رمز التحقق كاملاً',
    otpInvalid: 'يحتوي الرمز على أحرف غير مقبولة',
    showPasswordTooltip: 'إظهار كلمة المرور',
    hidePasswordTooltip: 'إخفاء كلمة المرور',
    capsLockActive: 'مفتاح الأحرف الكبيرة مفعّل',
    passwordTooShort: 'كلمة المرور قصيرة جداً',
    validation: MREValidationStrings(
      requiredField: 'هذا الحقل مطلوب',
      emailInvalid: 'أدخل بريداً إلكترونياً صحيحاً',
      urlInvalid: 'أدخل عنوان ويب صحيحاً',
      tooShort: 'أدخل {min} أحرف على الأقل',
      tooLong: 'أدخل {max} أحرف على الأكثر',
      mismatch: 'القيمتان غير متطابقتين',
      passwordTooLong: 'يجب ألا تزيد كلمة المرور على {max} حرفاً',
      passwordNeedsUppercase: 'أضف حرفاً كبيراً',
      passwordNeedsLowercase: 'أضف حرفاً صغيراً',
      passwordNeedsDigit: 'أضف رقماً',
      passwordNeedsSymbol: 'أضف رمزاً مثل ! أو #',
      passwordNoSpaces: 'لا يُسمح بالمسافات',
      passwordTooCommon: 'كلمة المرور هذه شائعة جداً',
      passwordContainsIdentity: 'لا تستخدم اسمك أو بريدك في كلمة المرور',
      passwordMismatch: 'كلمتا المرور غير متطابقتين',
    ),
  );
}
