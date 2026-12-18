import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'SudaCare Technician'**
  String get appTitle;

  /// No description provided for @signupTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل فني جديد'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'قدّم للانضمام كفني زيارات منزلية.'**
  String get signupSubtitle;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @phoneHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneHint;

  /// No description provided for @emailHint.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailHint;

  /// No description provided for @licenseNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الترخيص'**
  String get licenseNumber;

  /// No description provided for @hasPortableScanner.
  ///
  /// In ar, this message translates to:
  /// **'أملك جهاز موجات صوتية محمول'**
  String get hasPortableScanner;

  /// No description provided for @signupSubmit.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل'**
  String get signupSubmit;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟ تسجيل الدخول'**
  String get alreadyHaveAccount;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتفك المسجل لتلقي رمز التحقق.'**
  String get loginSubtitle;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرمز'**
  String get sendCode;

  /// No description provided for @invalidPhone.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء إدخال رقم هاتف صحيح'**
  String get invalidPhone;

  /// No description provided for @needAccount.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟ سجّل الآن'**
  String get needAccount;

  /// No description provided for @otpTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز التحقق'**
  String get otpTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In ar, this message translates to:
  /// **'إذا كان هذا الرقم مسجلًا، فقد أُرسل رمز مكوّن من 6 أرقام إلى البريد الإلكتروني للحساب.'**
  String get otpSentTo;

  /// No description provided for @verify.
  ///
  /// In ar, this message translates to:
  /// **'تحقق'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز'**
  String get resendCode;

  /// No description provided for @invalidOtp.
  ///
  /// In ar, this message translates to:
  /// **'رمز غير صحيح أو منتهي الصلاحية'**
  String get invalidOtp;

  /// No description provided for @notRegisteredSignup.
  ///
  /// In ar, this message translates to:
  /// **'غير مسجل؟ سجّل الآن'**
  String get notRegisteredSignup;

  /// No description provided for @changeNumber.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الرقم'**
  String get changeNumber;

  /// No description provided for @otpCheckNumberHint.
  ///
  /// In ar, this message translates to:
  /// **'ما زال لا يعمل؟ تحقق من الرقم الذي أدخلته، أو سجّل إن لم يكن لديك حساب.'**
  String get otpCheckNumberHint;

  /// No description provided for @tooManyAttempts.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. الرجاء المحاولة لاحقًا.'**
  String get tooManyAttempts;

  /// No description provided for @networkError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الوصول إلى الخادم. تحقق من اتصالك وحاول مرة أخرى.'**
  String get networkError;

  /// No description provided for @documentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستندات التحقق'**
  String get documentsTitle;

  /// No description provided for @documentsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'يجب اعتماد المستندات الثلاثة لتصبح نشطًا ومؤهلاً لاستقبال الطلبات.'**
  String get documentsSubtitle;

  /// No description provided for @documentTypeLicense.
  ///
  /// In ar, this message translates to:
  /// **'الترخيص'**
  String get documentTypeLicense;

  /// No description provided for @documentTypeDiploma.
  ///
  /// In ar, this message translates to:
  /// **'الشهادة'**
  String get documentTypeDiploma;

  /// No description provided for @documentTypeExperienceCertificate.
  ///
  /// In ar, this message translates to:
  /// **'شهادة الخبرة'**
  String get documentTypeExperienceCertificate;

  /// No description provided for @documentStatusMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم يُرفع بعد'**
  String get documentStatusMissing;

  /// No description provided for @documentStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get documentStatusPending;

  /// No description provided for @documentStatusApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمد'**
  String get documentStatusApproved;

  /// No description provided for @documentStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get documentStatusRejected;

  /// No description provided for @uploadDocument.
  ///
  /// In ar, this message translates to:
  /// **'رفع'**
  String get uploadDocument;

  /// No description provided for @chooseFromCamera.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة'**
  String get chooseFromCamera;

  /// No description provided for @chooseFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من المعرض'**
  String get chooseFromGallery;

  /// No description provided for @homeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get homeTitle;

  /// No description provided for @availableToggle.
  ///
  /// In ar, this message translates to:
  /// **'متاح لاستقبال الطلبات'**
  String get availableToggle;

  /// No description provided for @statusPendingVerification.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار اعتماد مستنداتك'**
  String get statusPendingVerification;

  /// No description provided for @statusPendingVerificationSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'لن تتلقى طلبات حتى تُعتمد جميع المستندات الثلاثة.'**
  String get statusPendingVerificationSubtitle;

  /// No description provided for @pendingOffersTitle.
  ///
  /// In ar, this message translates to:
  /// **'عروض بانتظار الرد'**
  String get pendingOffersTitle;

  /// No description provided for @noPendingOffers.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عروض حاليًا'**
  String get noPendingOffers;

  /// No description provided for @activeVisitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الزيارات النشطة'**
  String get activeVisitsTitle;

  /// No description provided for @noActiveVisits.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد زيارات نشطة'**
  String get noActiveVisits;

  /// No description provided for @offerExpiresIn.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي خلال {seconds} ثانية'**
  String offerExpiresIn(Object seconds);

  /// No description provided for @accept.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get decline;

  /// No description provided for @distanceKm.
  ///
  /// In ar, this message translates to:
  /// **'{distance} كم'**
  String distanceKm(Object distance);

  /// No description provided for @serviceTypeUltrasound.
  ///
  /// In ar, this message translates to:
  /// **'موجات صوتية'**
  String get serviceTypeUltrasound;

  /// No description provided for @serviceTypeCatheterPlacement.
  ///
  /// In ar, this message translates to:
  /// **'تركيب قسطرة'**
  String get serviceTypeCatheterPlacement;

  /// No description provided for @urgencyRoutine.
  ///
  /// In ar, this message translates to:
  /// **'عادي'**
  String get urgencyRoutine;

  /// No description provided for @urgencyEmergency.
  ///
  /// In ar, this message translates to:
  /// **'طارئ'**
  String get urgencyEmergency;

  /// No description provided for @visitDetailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الزيارة'**
  String get visitDetailTitle;

  /// No description provided for @visitStatusMatched.
  ///
  /// In ar, this message translates to:
  /// **'تم الإسناد إليك'**
  String get visitStatusMatched;

  /// No description provided for @visitStatusEnRoute.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get visitStatusEnRoute;

  /// No description provided for @visitStatusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'الزيارة جارية'**
  String get visitStatusInProgress;

  /// No description provided for @visitStatusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get visitStatusCompleted;

  /// No description provided for @startEnRoute.
  ///
  /// In ar, this message translates to:
  /// **'بدء التوجه'**
  String get startEnRoute;

  /// No description provided for @startVisit.
  ///
  /// In ar, this message translates to:
  /// **'بدء الزيارة'**
  String get startVisit;

  /// No description provided for @completeVisit.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الزيارة'**
  String get completeVisit;

  /// No description provided for @uploadResults.
  ///
  /// In ar, this message translates to:
  /// **'رفع نتائج الفحص'**
  String get uploadResults;

  /// No description provided for @resultsUploaded.
  ///
  /// In ar, this message translates to:
  /// **'تم رفع النتائج'**
  String get resultsUploaded;

  /// No description provided for @cancelVisit.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الزيارة'**
  String get cancelVisit;

  /// No description provided for @cancelVisitConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إلغاء هذه الزيارة؟'**
  String get cancelVisitConfirm;

  /// No description provided for @profileTitle.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profileTitle;

  /// No description provided for @rating.
  ///
  /// In ar, this message translates to:
  /// **'التقييم'**
  String get rating;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جاري التحميل...'**
  String get loading;

  /// No description provided for @genericError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ ما'**
  String get genericError;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get ok;

  /// No description provided for @visitStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get visitStatusCancelled;

  /// No description provided for @visitHistoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل الزيارات'**
  String get visitHistoryTitle;

  /// No description provided for @noPastVisits.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد زيارات سابقة'**
  String get noPastVisits;

  /// No description provided for @openInMaps.
  ///
  /// In ar, this message translates to:
  /// **'فتح في الخرائط'**
  String get openInMaps;

  /// No description provided for @couldNotOpenMaps.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الخرائط'**
  String get couldNotOpenMaps;

  /// No description provided for @languageLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageLabel;

  /// No description provided for @languageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @greetingHello.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، {name}'**
  String greetingHello(String name);

  /// No description provided for @youAreAvailable.
  ///
  /// In ar, this message translates to:
  /// **'أنت متاح لاستقبال الطلبات'**
  String get youAreAvailable;

  /// No description provided for @youAreOffline.
  ///
  /// In ar, this message translates to:
  /// **'أنت غير متصل'**
  String get youAreOffline;

  /// No description provided for @offersEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'تظهر العروض الجديدة هنا فور إرسالها.'**
  String get offersEmptyHint;

  /// No description provided for @activeEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الزيارات المقبولة هنا.'**
  String get activeEmptyHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
