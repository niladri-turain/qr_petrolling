// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get tagline => 'स्मार्ट गश्त। सत्यापित राउंड।';

  @override
  String version(String number) {
    return 'संस्करण $number';
  }

  @override
  String get chooseLanguageTitle => 'अपनी भाषा चुनें';

  @override
  String get chooseLanguageSubtitle =>
      'पूरा ऐप इसी भाषा में चलेगा। बाद में प्रोफ़ाइल से बदल सकते हैं।';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get selectLanguage => 'भाषा चुनें';

  @override
  String get languageSelected => 'हिन्दी भाषा चुनी गई है';

  @override
  String get close => 'बंद करें';

  @override
  String get back => 'वापस';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get refresh => 'रीफ़्रेश करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get onTime => 'समय पर';

  @override
  String get late => 'देर से';

  @override
  String get missed => 'छूट गया';

  @override
  String get all => 'सभी';

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'कल';

  @override
  String get earlier => 'पहले के';

  @override
  String get checkpoint => 'चेकपॉइंट';

  @override
  String get checkpoints => 'चेकपॉइंट';

  @override
  String get scanNow => 'स्कैन करें';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get sessionExpired => 'सत्र समाप्त हो गया। फिर से साइन इन करें।';

  @override
  String get navHome => 'होम';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navReport => 'रिपोर्ट';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get welcomeGuard => 'स्वागत है, गार्ड';

  @override
  String get loginSubtitle =>
      'आज के गश्त के काम देखने के लिए अपने पंजीकृत मोबाइल नंबर से साइन इन करें।';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get accessManaged => 'एक्सेस आपके एडमिन द्वारा नियंत्रित है';

  @override
  String get verified => 'सत्यापित';

  @override
  String get validNumberHint =>
      'नंबर सही है। आगे बढ़ने के लिए \"OTP भेजें\" दबाएँ।';

  @override
  String get smsHint => 'हम SMS से 4 अंकों का सत्यापन कोड भेजेंगे।';

  @override
  String get enterMobile => 'कृपया अपना मोबाइल नंबर लिखें';

  @override
  String get invalidMobile => 'सही 10 अंकों का मोबाइल नंबर लिखें';

  @override
  String get otpSendFailed => 'OTP नहीं भेजा जा सका। फिर से कोशिश करें।';

  @override
  String get verifyNumber => 'अपना नंबर सत्यापित करें';

  @override
  String otpSentTo(String mobile) {
    return '$mobile पर भेजा गया 4 अंकों का कोड लिखें';
  }

  @override
  String get otpResent => 'नया कोड भेज दिया गया है';

  @override
  String get otpResendFailed => 'कोड दोबारा नहीं भेजा जा सका';

  @override
  String get enterOtp => '4 अंकों का कोड लिखें';

  @override
  String get otpIncorrect => 'कोड गलत है। फिर से कोशिश करें।';

  @override
  String get verifyContinue => 'सत्यापित करें और आगे बढ़ें';

  @override
  String resendIn(String time) {
    return '$time बाद कोड दोबारा भेज सकते हैं';
  }

  @override
  String get noCodeReceived => 'कोड नहीं मिला?';

  @override
  String get resendOtp => 'OTP दोबारा भेजें';

  @override
  String get goodMorning => 'सुप्रभात,';

  @override
  String get goodAfternoon => 'शुभ दोपहर,';

  @override
  String get goodEvening => 'शुभ संध्या,';

  @override
  String get openProfile => 'प्रोफ़ाइल खोलें';

  @override
  String get todaysDuty => 'आज की ड्यूटी';

  @override
  String get nextDuty => 'अगली ड्यूटी';

  @override
  String get duty => 'ड्यूटी';

  @override
  String get onDuty => 'ड्यूटी पर';

  @override
  String get upcoming => 'आगामी';

  @override
  String get noDutyToday => 'आज आपकी कोई ड्यूटी नहीं है।';

  @override
  String get dutyNotStarted => 'आपकी ड्यूटी अभी शुरू नहीं हुई है';

  @override
  String get noMoreCheckpoints => 'आज और कोई चेकपॉइंट नहीं है';

  @override
  String get noCheckpointOpen => 'अभी कोई चेकपॉइंट खुला नहीं है';

  @override
  String nextUnlocksAt(String time) {
    return 'अगला चेकपॉइंट $time पर खुलेगा';
  }

  @override
  String get lastCheckpoint => 'यह आखिरी चेकपॉइंट है';

  @override
  String scannedTime(String time) {
    return 'स्कैन हुआ · $time';
  }

  @override
  String get graceTime => 'अतिरिक्त समय';

  @override
  String get graceTimeCaps => 'अतिरिक्त समय';

  @override
  String scanBefore(String time) {
    return '$time से पहले स्कैन करें';
  }

  @override
  String endsAt(String time) {
    return '$time पर खत्म';
  }

  @override
  String opensAt(String time) {
    return '$time पर खुलेगा';
  }

  @override
  String get lockedCheckpoint => 'लॉक चेकपॉइंट';

  @override
  String unlocksIn(String time) {
    return '$time में खुलेगा';
  }

  @override
  String windowToast(String name, String time) {
    return 'अभी $name स्कैन करें! बंद होने में $time बाकी';
  }

  @override
  String graceToast(String name, String time) {
    return 'समय खत्म। $time के अंदर $name स्कैन करें, वरना छूट जाएगा।';
  }

  @override
  String get scanCheckpoint => 'चेकपॉइंट स्कैन';

  @override
  String get flashlight => 'फ़्लैशलाइट';

  @override
  String get verifying => 'सत्यापित हो रहा है…';

  @override
  String get scanHint =>
      'दीवार पर लगे QR कोड को फ़्रेम के अंदर रखें।\nस्कैन अपने आप होगा।';

  @override
  String get cameraDenied =>
      'कैमरे की अनुमति बंद है।\nस्कैन करने के लिए सेटिंग्स में अनुमति दें।';

  @override
  String get cameraUnavailable => 'कैमरा उपलब्ध नहीं है';

  @override
  String get checkpointVerified => 'चेकपॉइंट सत्यापित';

  @override
  String verifiedMessage(String name) {
    return '$name स्कैन हो गया है और आपकी गश्त रिपोर्ट में जोड़ दिया गया है।';
  }

  @override
  String get location => 'स्थान';

  @override
  String get scannedAt => 'स्कैन का समय';

  @override
  String get status => 'स्थिति';

  @override
  String get returningHome => 'होम पर लौट रहे हैं…  अभी जाने के लिए दबाएँ';

  @override
  String get historyTitle => 'स्कैन इतिहास';

  @override
  String get historySubtitle => 'आपके स्कैन किए सभी चेकपॉइंट';

  @override
  String acceptedCount(int count) {
    return '$count स्वीकृत';
  }

  @override
  String missedCount(int count) {
    return '$count छूटे';
  }

  @override
  String scanCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्कैन',
    );
    return '$_temp0';
  }

  @override
  String get noOnTimeScans => 'समय पर कोई स्कैन नहीं';

  @override
  String get noLateScans => 'देर से कोई स्कैन नहीं';

  @override
  String get noMissedScans => 'कोई स्कैन नहीं छूटा';

  @override
  String get loadMore => 'और देखें';

  @override
  String get allCaughtUp => 'आपने सब देख लिया है';

  @override
  String get noHistory => 'कोई स्कैन इतिहास नहीं मिला';

  @override
  String get historyLoadFailed => 'इतिहास लोड नहीं हो सका';

  @override
  String get historyEmptyHint => 'आपके स्कैन किए चेकपॉइंट यहाँ दिखेंगे।';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get reportComingSoon => 'गश्त रिपोर्ट जल्द ही यहाँ उपलब्ध होंगी।';

  @override
  String get myProfile => 'मेरी प्रोफ़ाइल';

  @override
  String securityGuardCode(String code) {
    return 'सुरक्षा गार्ड · $code';
  }

  @override
  String get personalDetails => 'व्यक्तिगत जानकारी';

  @override
  String get preferences => 'प्राथमिकताएँ';

  @override
  String get email => 'ईमेल';

  @override
  String get employeeCode => 'कर्मचारी कोड';

  @override
  String get address => 'पता';

  @override
  String get logOut => 'लॉग आउट';

  @override
  String get logOutQuestion => 'लॉग आउट करें?';

  @override
  String get logOutMessage =>
      'गश्त जारी रखने के लिए आपको OTP से फिर साइन इन करना होगा।';

  @override
  String get errorTimeout => 'कनेक्शन का समय खत्म हो गया। फिर से कोशिश करें।';

  @override
  String get errorNoInternet => 'इंटरनेट कनेक्शन नहीं है।';

  @override
  String get errorCancelled => 'अनुरोध रद्द हो गया।';

  @override
  String get errorGeneric => 'कुछ गड़बड़ हो गई।';

  @override
  String get errorOtpExpired => 'OTP की अवधि खत्म हो गई। नया कोड मँगाएँ।';

  @override
  String get errorOtpCooldown => 'नया कोड मँगाने से पहले थोड़ा इंतज़ार करें।';

  @override
  String get errorWrongQr => 'यह QR कोड इस चेकपॉइंट का नहीं है।';

  @override
  String get errorWindowClosed => 'इस चेकपॉइंट का समय खत्म हो गया है।';

  @override
  String get months =>
      'जन॰,फ़र॰,मार्च,अप्रैल,मई,जून,जुल॰,अग॰,सित॰,अक्टू॰,नव॰,दिस॰';
}
