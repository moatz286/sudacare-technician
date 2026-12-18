// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'SudaCare Technician';

  @override
  String get signupTitle => 'تسجيل فني جديد';

  @override
  String get signupSubtitle => 'قدّم للانضمام كفني زيارات منزلية.';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneHint => 'رقم الهاتف';

  @override
  String get emailHint => 'البريد الإلكتروني';

  @override
  String get licenseNumber => 'رقم الترخيص';

  @override
  String get hasPortableScanner => 'أملك جهاز موجات صوتية محمول';

  @override
  String get signupSubmit => 'تسجيل';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'أدخل رقم هاتفك المسجل لتلقي رمز التحقق.';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get invalidPhone => 'الرجاء إدخال رقم هاتف صحيح';

  @override
  String get needAccount => 'ليس لديك حساب؟ سجّل الآن';

  @override
  String get otpTitle => 'أدخل رمز التحقق';

  @override
  String get otpSentTo =>
      'إذا كان هذا الرقم مسجلًا، فقد أُرسل رمز مكوّن من 6 أرقام إلى البريد الإلكتروني للحساب.';

  @override
  String get verify => 'تحقق';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String get invalidOtp => 'رمز غير صحيح أو منتهي الصلاحية';

  @override
  String get notRegisteredSignup => 'غير مسجل؟ سجّل الآن';

  @override
  String get changeNumber => 'تغيير الرقم';

  @override
  String get otpCheckNumberHint =>
      'ما زال لا يعمل؟ تحقق من الرقم الذي أدخلته، أو سجّل إن لم يكن لديك حساب.';

  @override
  String get tooManyAttempts => 'محاولات كثيرة. الرجاء المحاولة لاحقًا.';

  @override
  String get networkError =>
      'تعذّر الوصول إلى الخادم. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get documentsTitle => 'مستندات التحقق';

  @override
  String get documentsSubtitle =>
      'يجب اعتماد المستندات الثلاثة لتصبح نشطًا ومؤهلاً لاستقبال الطلبات.';

  @override
  String get documentTypeLicense => 'الترخيص';

  @override
  String get documentTypeDiploma => 'الشهادة';

  @override
  String get documentTypeExperienceCertificate => 'شهادة الخبرة';

  @override
  String get documentStatusMissing => 'لم يُرفع بعد';

  @override
  String get documentStatusPending => 'قيد المراجعة';

  @override
  String get documentStatusApproved => 'معتمد';

  @override
  String get documentStatusRejected => 'مرفوض';

  @override
  String get uploadDocument => 'رفع';

  @override
  String get chooseFromCamera => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get availableToggle => 'متاح لاستقبال الطلبات';

  @override
  String get statusPendingVerification => 'بانتظار اعتماد مستنداتك';

  @override
  String get statusPendingVerificationSubtitle =>
      'لن تتلقى طلبات حتى تُعتمد جميع المستندات الثلاثة.';

  @override
  String get pendingOffersTitle => 'عروض بانتظار الرد';

  @override
  String get noPendingOffers => 'لا توجد عروض حاليًا';

  @override
  String get activeVisitsTitle => 'الزيارات النشطة';

  @override
  String get noActiveVisits => 'لا توجد زيارات نشطة';

  @override
  String offerExpiresIn(Object seconds) {
    return 'ينتهي خلال $seconds ثانية';
  }

  @override
  String get accept => 'قبول';

  @override
  String get decline => 'رفض';

  @override
  String distanceKm(Object distance) {
    return '$distance كم';
  }

  @override
  String get serviceTypeUltrasound => 'موجات صوتية';

  @override
  String get serviceTypeCatheterPlacement => 'تركيب قسطرة';

  @override
  String get urgencyRoutine => 'عادي';

  @override
  String get urgencyEmergency => 'طارئ';

  @override
  String get visitDetailTitle => 'تفاصيل الزيارة';

  @override
  String get visitStatusMatched => 'تم الإسناد إليك';

  @override
  String get visitStatusEnRoute => 'في الطريق';

  @override
  String get visitStatusInProgress => 'الزيارة جارية';

  @override
  String get visitStatusCompleted => 'مكتملة';

  @override
  String get startEnRoute => 'بدء التوجه';

  @override
  String get startVisit => 'بدء الزيارة';

  @override
  String get completeVisit => 'إنهاء الزيارة';

  @override
  String get uploadResults => 'رفع نتائج الفحص';

  @override
  String get resultsUploaded => 'تم رفع النتائج';

  @override
  String get cancelVisit => 'إلغاء الزيارة';

  @override
  String get cancelVisitConfirm => 'هل تريد إلغاء هذه الزيارة؟';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get rating => 'التقييم';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get genericError => 'حدث خطأ ما';

  @override
  String get cancel => 'إلغاء';

  @override
  String get ok => 'حسنًا';

  @override
  String get visitStatusCancelled => 'ملغاة';

  @override
  String get visitHistoryTitle => 'سجل الزيارات';

  @override
  String get noPastVisits => 'لا توجد زيارات سابقة';

  @override
  String get openInMaps => 'فتح في الخرائط';

  @override
  String get couldNotOpenMaps => 'تعذّر فتح الخرائط';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String greetingHello(String name) {
    return 'مرحباً، $name';
  }

  @override
  String get youAreAvailable => 'أنت متاح لاستقبال الطلبات';

  @override
  String get youAreOffline => 'أنت غير متصل';

  @override
  String get offersEmptyHint => 'تظهر العروض الجديدة هنا فور إرسالها.';

  @override
  String get activeEmptyHint => 'تظهر الزيارات المقبولة هنا.';
}
