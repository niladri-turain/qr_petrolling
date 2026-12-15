// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get tagline => 'স্মার্ট টহল। যাচাই করা রাউন্ড।';

  @override
  String version(String number) {
    return 'সংস্করণ $number';
  }

  @override
  String get chooseLanguageTitle => 'আপনার ভাষা বেছে নিন';

  @override
  String get chooseLanguageSubtitle =>
      'পুরো অ্যাপ এই ভাষায় চলবে। পরে প্রোফাইল থেকে বদলাতে পারবেন।';

  @override
  String get continueLabel => 'এগিয়ে যান';

  @override
  String get selectLanguage => 'ভাষা নির্বাচন করুন';

  @override
  String get languageSelected => 'বাংলা ভাষা নির্বাচন করা হয়েছে';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get back => 'ফিরে যান';

  @override
  String get retry => 'আবার চেষ্টা';

  @override
  String get tryAgain => 'আবার চেষ্টা করুন';

  @override
  String get refresh => 'রিফ্রেশ করুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get onTime => 'সময়মতো';

  @override
  String get late => 'দেরিতে';

  @override
  String get missed => 'বাদ পড়েছে';

  @override
  String get all => 'সব';

  @override
  String get today => 'আজ';

  @override
  String get yesterday => 'গতকাল';

  @override
  String get earlier => 'আগের';

  @override
  String get checkpoint => 'চেকপয়েন্ট';

  @override
  String get checkpoints => 'চেকপয়েন্ট';

  @override
  String get scanNow => 'স্ক্যান করুন';

  @override
  String get mobileNumber => 'মোবাইল নম্বর';

  @override
  String get sessionExpired => 'সেশনের মেয়াদ শেষ। আবার সাইন ইন করুন।';

  @override
  String get navHome => 'হোম';

  @override
  String get navHistory => 'ইতিহাস';

  @override
  String get navReport => 'রিপোর্ট';

  @override
  String get navProfile => 'প্রোফাইল';

  @override
  String get welcomeGuard => 'স্বাগতম, গার্ড';

  @override
  String get loginSubtitle =>
      'আজকের টহলের কাজ দেখতে আপনার নিবন্ধিত মোবাইল নম্বর দিয়ে সাইন ইন করুন।';

  @override
  String get sendOtp => 'OTP পাঠান';

  @override
  String get accessManaged => 'অ্যাক্সেস আপনার অ্যাডমিন নিয়ন্ত্রণ করেন';

  @override
  String get verified => 'যাচাই হয়েছে';

  @override
  String get validNumberHint => 'নম্বর সঠিক। এগোতে \"OTP পাঠান\" চাপুন।';

  @override
  String get smsHint => 'আমরা SMS-এ 4 সংখ্যার যাচাই কোড পাঠাব।';

  @override
  String get enterMobile => 'আপনার মোবাইল নম্বর লিখুন';

  @override
  String get invalidMobile => 'সঠিক 10 সংখ্যার মোবাইল নম্বর লিখুন';

  @override
  String get otpSendFailed => 'OTP পাঠানো যায়নি। আবার চেষ্টা করুন।';

  @override
  String get verifyNumber => 'আপনার নম্বর যাচাই করুন';

  @override
  String otpSentTo(String mobile) {
    return '$mobile নম্বরে পাঠানো 4 সংখ্যার কোডটি লিখুন';
  }

  @override
  String get otpResent => 'নতুন কোড পাঠানো হয়েছে';

  @override
  String get otpResendFailed => 'কোড আবার পাঠানো যায়নি';

  @override
  String get enterOtp => '4 সংখ্যার কোডটি লিখুন';

  @override
  String get otpIncorrect => 'কোডটি ভুল। আবার চেষ্টা করুন।';

  @override
  String get verifyContinue => 'যাচাই করে এগিয়ে যান';

  @override
  String resendIn(String time) {
    return '$time পরে আবার কোড পাঠানো যাবে';
  }

  @override
  String get noCodeReceived => 'কোড পাননি?';

  @override
  String get resendOtp => 'আবার OTP পাঠান';

  @override
  String get goodMorning => 'সুপ্রভাত,';

  @override
  String get goodAfternoon => 'শুভ অপরাহ্ন,';

  @override
  String get goodEvening => 'শুভ সন্ধ্যা,';

  @override
  String get openProfile => 'প্রোফাইল খুলুন';

  @override
  String get todaysDuty => 'আজকের ডিউটি';

  @override
  String get nextDuty => 'পরবর্তী ডিউটি';

  @override
  String get duty => 'ডিউটি';

  @override
  String get onDuty => 'ডিউটিতে আছেন';

  @override
  String get upcoming => 'আসন্ন';

  @override
  String get noDutyToday => 'আজ আপনার কোনো ডিউটি নেই।';

  @override
  String get dutyNotStarted => 'আপনার ডিউটি এখনও শুরু হয়নি';

  @override
  String get noMoreCheckpoints => 'আজ আর কোনো চেকপয়েন্ট নেই';

  @override
  String get noCheckpointOpen => 'এখন কোনো চেকপয়েন্ট খোলা নেই';

  @override
  String nextUnlocksAt(String time) {
    return 'পরের চেকপয়েন্ট $time-এ খুলবে';
  }

  @override
  String get lastCheckpoint => 'এটিই শেষ চেকপয়েন্ট';

  @override
  String scannedTime(String time) {
    return 'স্ক্যান হয়েছে · $time';
  }

  @override
  String get graceTime => 'অতিরিক্ত সময়';

  @override
  String get graceTimeCaps => 'অতিরিক্ত সময়';

  @override
  String scanBefore(String time) {
    return '$time-এর আগে স্ক্যান করুন';
  }

  @override
  String endsAt(String time) {
    return 'শেষ হবে $time';
  }

  @override
  String opensAt(String time) {
    return 'খুলবে $time';
  }

  @override
  String get lockedCheckpoint => 'লক করা চেকপয়েন্ট';

  @override
  String unlocksIn(String time) {
    return '$time পরে খুলবে';
  }

  @override
  String windowToast(String name, String time) {
    return 'এখনই $name স্ক্যান করুন! বন্ধ হতে বাকি $time';
  }

  @override
  String graceToast(String name, String time) {
    return 'সময় শেষ। $time-এর মধ্যে $name স্ক্যান করুন, না হলে বাদ পড়বে।';
  }

  @override
  String get scanCheckpoint => 'চেকপয়েন্ট স্ক্যান';

  @override
  String get flashlight => 'ফ্ল্যাশলাইট';

  @override
  String get verifying => 'যাচাই হচ্ছে…';

  @override
  String get scanHint =>
      'দেওয়ালের QR কোডটি ফ্রেমের ভেতরে রাখুন।\nনিজে থেকেই স্ক্যান হবে।';

  @override
  String get cameraDenied =>
      'ক্যামেরার অনুমতি বন্ধ আছে।\nস্ক্যান করতে সেটিংসে অনুমতি দিন।';

  @override
  String get cameraUnavailable => 'ক্যামেরা পাওয়া যাচ্ছে না';

  @override
  String get checkpointVerified => 'চেকপয়েন্ট যাচাই হয়েছে';

  @override
  String verifiedMessage(String name) {
    return '$name স্ক্যান করা হয়েছে এবং আপনার টহল রিপোর্টে যোগ হয়েছে।';
  }

  @override
  String get location => 'অবস্থান';

  @override
  String get scannedAt => 'স্ক্যানের সময়';

  @override
  String get status => 'অবস্থা';

  @override
  String get returningHome => 'হোমে ফিরে যাচ্ছে…  এখনই যেতে চাপুন';

  @override
  String get historyTitle => 'স্ক্যানের ইতিহাস';

  @override
  String get historySubtitle => 'আপনার স্ক্যান করা সব চেকপয়েন্ট';

  @override
  String acceptedCount(int count) {
    return '$countটি গৃহীত';
  }

  @override
  String missedCount(int count) {
    return '$countটি বাদ';
  }

  @override
  String scanCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি স্ক্যান',
    );
    return '$_temp0';
  }

  @override
  String get noOnTimeScans => 'সময়মতো কোনো স্ক্যান নেই';

  @override
  String get noLateScans => 'দেরিতে কোনো স্ক্যান নেই';

  @override
  String get noMissedScans => 'কোনো স্ক্যান বাদ পড়েনি';

  @override
  String get loadMore => 'আরও দেখুন';

  @override
  String get allCaughtUp => 'সব দেখা হয়ে গেছে';

  @override
  String get noHistory => 'কোনো স্ক্যানের ইতিহাস নেই';

  @override
  String get historyLoadFailed => 'ইতিহাস লোড করা যায়নি';

  @override
  String get historyEmptyHint =>
      'আপনার স্ক্যান করা চেকপয়েন্ট এখানে দেখা যাবে।';

  @override
  String get comingSoon => 'শীঘ্রই আসছে';

  @override
  String get reportComingSoon => 'টহল রিপোর্ট শীঘ্রই এখানে পাওয়া যাবে।';

  @override
  String get myProfile => 'আমার প্রোফাইল';

  @override
  String securityGuardCode(String code) {
    return 'নিরাপত্তা রক্ষী · $code';
  }

  @override
  String get personalDetails => 'ব্যক্তিগত তথ্য';

  @override
  String get preferences => 'পছন্দ';

  @override
  String get email => 'ইমেল';

  @override
  String get employeeCode => 'কর্মী কোড';

  @override
  String get address => 'ঠিকানা';

  @override
  String get logOut => 'লগ আউট';

  @override
  String get logOutQuestion => 'লগ আউট করবেন?';

  @override
  String get logOutMessage =>
      'টহল চালিয়ে যেতে আবার OTP দিয়ে সাইন ইন করতে হবে।';

  @override
  String get errorTimeout => 'সংযোগের সময় শেষ। আবার চেষ্টা করুন।';

  @override
  String get errorNoInternet => 'ইন্টারনেট সংযোগ নেই।';

  @override
  String get errorCancelled => 'অনুরোধ বাতিল হয়েছে।';

  @override
  String get errorGeneric => 'কিছু একটা সমস্যা হয়েছে।';

  @override
  String get errorOtpExpired => 'OTP-র মেয়াদ শেষ। নতুন কোড নিন।';

  @override
  String get errorOtpCooldown => 'নতুন কোড নেওয়ার আগে একটু অপেক্ষা করুন।';

  @override
  String get errorWrongQr => 'এই QR কোডটি এই চেকপয়েন্টের নয়।';

  @override
  String get errorWindowClosed => 'এই চেকপয়েন্টের সময় শেষ হয়ে গেছে।';

  @override
  String get months =>
      'জানু,ফেব,মার্চ,এপ্রিল,মে,জুন,জুলাই,আগস্ট,সেপ্টে,অক্টো,নভে,ডিসে';
}
