// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SudaCare Technician';

  @override
  String get signupTitle => 'Technician Signup';

  @override
  String get signupSubtitle => 'Apply to join as a home-visit technician.';

  @override
  String get fullName => 'Full name';

  @override
  String get phoneHint => 'Phone number';

  @override
  String get emailHint => 'Email';

  @override
  String get licenseNumber => 'License number';

  @override
  String get hasPortableScanner => 'I own a portable ultrasound scanner';

  @override
  String get signupSubmit => 'Sign Up';

  @override
  String get alreadyHaveAccount => 'Already have an account? Log in';

  @override
  String get loginTitle => 'Log In';

  @override
  String get loginSubtitle =>
      'Enter your registered phone number to receive a code.';

  @override
  String get sendCode => 'Send code';

  @override
  String get invalidPhone => 'Please enter a valid phone number';

  @override
  String get needAccount => 'Don\'t have an account? Sign up';

  @override
  String get otpTitle => 'Enter verification code';

  @override
  String get otpSentTo =>
      'If this number is registered, a 6-digit code was sent to the email on the account.';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String get invalidOtp => 'Invalid or expired code';

  @override
  String get notRegisteredSignup => 'Not registered? Sign up';

  @override
  String get changeNumber => 'Change number';

  @override
  String get otpCheckNumberHint =>
      'Still not working? Check the number you entered, or sign up if you have no account.';

  @override
  String get tooManyAttempts => 'Too many attempts. Please try again later.';

  @override
  String get networkError =>
      'Can\'t reach the server. Check your connection and try again.';

  @override
  String get documentsTitle => 'Verification Documents';

  @override
  String get documentsSubtitle =>
      'All three documents must be approved before you become active and eligible for jobs.';

  @override
  String get documentTypeLicense => 'License';

  @override
  String get documentTypeDiploma => 'Diploma';

  @override
  String get documentTypeExperienceCertificate => 'Experience Certificate';

  @override
  String get documentStatusMissing => 'Not uploaded yet';

  @override
  String get documentStatusPending => 'Under review';

  @override
  String get documentStatusApproved => 'Approved';

  @override
  String get documentStatusRejected => 'Rejected';

  @override
  String get uploadDocument => 'Upload';

  @override
  String get chooseFromCamera => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get homeTitle => 'Home';

  @override
  String get availableToggle => 'Available for jobs';

  @override
  String get statusPendingVerification => 'Awaiting document approval';

  @override
  String get statusPendingVerificationSubtitle =>
      'You won\'t receive job offers until all three documents are approved.';

  @override
  String get pendingOffersTitle => 'Offers awaiting your response';

  @override
  String get noPendingOffers => 'No offers right now';

  @override
  String get activeVisitsTitle => 'Active visits';

  @override
  String get noActiveVisits => 'No active visits';

  @override
  String offerExpiresIn(Object seconds) {
    return 'Expires in ${seconds}s';
  }

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String distanceKm(Object distance) {
    return '$distance km';
  }

  @override
  String get serviceTypeUltrasound => 'Ultrasound';

  @override
  String get serviceTypeCatheterPlacement => 'Catheter placement';

  @override
  String get urgencyRoutine => 'Routine';

  @override
  String get urgencyEmergency => 'Emergency';

  @override
  String get visitDetailTitle => 'Visit Details';

  @override
  String get visitStatusMatched => 'Matched to you';

  @override
  String get visitStatusEnRoute => 'En route';

  @override
  String get visitStatusInProgress => 'Visit in progress';

  @override
  String get visitStatusCompleted => 'Completed';

  @override
  String get startEnRoute => 'Start Heading There';

  @override
  String get startVisit => 'Start Visit';

  @override
  String get completeVisit => 'Complete Visit';

  @override
  String get uploadResults => 'Upload Scan Results';

  @override
  String get resultsUploaded => 'Results uploaded';

  @override
  String get cancelVisit => 'Cancel Visit';

  @override
  String get cancelVisitConfirm => 'Cancel this visit?';

  @override
  String get profileTitle => 'Profile';

  @override
  String get rating => 'Rating';

  @override
  String get logout => 'Log Out';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading...';

  @override
  String get genericError => 'Something went wrong';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get visitStatusCancelled => 'Cancelled';

  @override
  String get visitHistoryTitle => 'Visit history';

  @override
  String get noPastVisits => 'No past visits yet';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get couldNotOpenMaps => 'Couldn\'t open Maps';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String greetingHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get youAreAvailable => 'You\'re available for jobs';

  @override
  String get youAreOffline => 'You\'re offline';

  @override
  String get offersEmptyHint =>
      'New offers appear here the moment they\'re sent.';

  @override
  String get activeEmptyHint => 'Accepted visits show up here.';
}
