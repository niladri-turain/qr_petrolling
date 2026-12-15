// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tagline => 'Smart patrol. Verified rounds.';

  @override
  String version(String number) {
    return 'Version $number';
  }

  @override
  String get chooseLanguageTitle => 'Choose your language';

  @override
  String get chooseLanguageSubtitle =>
      'The whole app will use this language. You can change it later from Profile.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get selectLanguage => 'Select language';

  @override
  String get languageSelected => 'English language selected';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get retry => 'Retry';

  @override
  String get tryAgain => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get cancel => 'Cancel';

  @override
  String get onTime => 'On time';

  @override
  String get late => 'Late';

  @override
  String get missed => 'Missed';

  @override
  String get all => 'All';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get earlier => 'Earlier';

  @override
  String get checkpoint => 'Checkpoint';

  @override
  String get checkpoints => 'Checkpoints';

  @override
  String get scanNow => 'Scan now';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get sessionExpired => 'Session expired. Please sign in again.';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navReport => 'Report';

  @override
  String get navProfile => 'Profile';

  @override
  String get welcomeGuard => 'Welcome, Guard';

  @override
  String get loginSubtitle =>
      'Sign in with your registered mobile number to see today\'s patrol tasks.';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get accessManaged => 'Access is managed by your admin';

  @override
  String get verified => 'Verified';

  @override
  String get validNumberHint => 'Valid number. Tap Send OTP to continue.';

  @override
  String get smsHint => 'We\'ll send a 4-digit verification code by SMS.';

  @override
  String get enterMobile => 'Please enter your mobile number';

  @override
  String get invalidMobile => 'Enter a valid 10-digit mobile number';

  @override
  String get otpSendFailed => 'Could not send OTP. Please try again.';

  @override
  String get verifyNumber => 'Verify your number';

  @override
  String otpSentTo(String mobile) {
    return 'Enter the 4-digit code sent to $mobile';
  }

  @override
  String get otpResent => 'A new code has been sent';

  @override
  String get otpResendFailed => 'Could not resend the code';

  @override
  String get enterOtp => 'Enter the 4-digit code';

  @override
  String get otpIncorrect => 'Incorrect code. Please try again.';

  @override
  String get verifyContinue => 'Verify & Continue';

  @override
  String resendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get noCodeReceived => 'Didn\'t get the code?';

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get goodMorning => 'Good morning,';

  @override
  String get goodAfternoon => 'Good afternoon,';

  @override
  String get goodEvening => 'Good evening,';

  @override
  String get openProfile => 'Open profile';

  @override
  String get todaysDuty => 'TODAY\'S DUTY';

  @override
  String get nextDuty => 'NEXT DUTY';

  @override
  String get duty => 'Duty';

  @override
  String get onDuty => 'On duty';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get noDutyToday => 'No duty for you today.';

  @override
  String get dutyNotStarted => 'Your duty has not started yet';

  @override
  String get noMoreCheckpoints => 'No more checkpoints today';

  @override
  String get noCheckpointOpen => 'No checkpoint is open right now';

  @override
  String nextUnlocksAt(String time) {
    return 'Next checkpoint unlocks at $time';
  }

  @override
  String get lastCheckpoint => 'This is the last checkpoint';

  @override
  String scannedTime(String time) {
    return 'Scanned · $time';
  }

  @override
  String get graceTime => 'Grace time';

  @override
  String get graceTimeCaps => 'GRACE TIME';

  @override
  String scanBefore(String time) {
    return 'Scan before $time';
  }

  @override
  String endsAt(String time) {
    return 'Ends $time';
  }

  @override
  String opensAt(String time) {
    return 'Opens $time';
  }

  @override
  String get lockedCheckpoint => 'Locked checkpoint';

  @override
  String unlocksIn(String time) {
    return 'Unlocks in $time';
  }

  @override
  String windowToast(String name, String time) {
    return 'Scan $name now! Closes in $time';
  }

  @override
  String graceToast(String name, String time) {
    return 'Window is over. Scan $name in $time or it will be missed.';
  }

  @override
  String get scanCheckpoint => 'Scan Checkpoint';

  @override
  String get flashlight => 'Flashlight';

  @override
  String get verifying => 'Verifying…';

  @override
  String get scanHint =>
      'Align the QR code on the wall inside the frame.\nIt scans automatically.';

  @override
  String get cameraDenied =>
      'Camera permission is off.\nAllow it in Settings to scan.';

  @override
  String get cameraUnavailable => 'Camera not available';

  @override
  String get checkpointVerified => 'Checkpoint verified';

  @override
  String verifiedMessage(String name) {
    return '$name has been marked as scanned and added to your patrol report.';
  }

  @override
  String get location => 'Location';

  @override
  String get scannedAt => 'Scanned at';

  @override
  String get status => 'Status';

  @override
  String get returningHome => 'Returning to Home…  Tap to go now';

  @override
  String get historyTitle => 'Scan History';

  @override
  String get historySubtitle => 'Every checkpoint you have scanned';

  @override
  String acceptedCount(int count) {
    return '$count accepted';
  }

  @override
  String missedCount(int count) {
    return '$count missed';
  }

  @override
  String scanCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scans',
      one: '1 scan',
    );
    return '$_temp0';
  }

  @override
  String get noOnTimeScans => 'No on time scans';

  @override
  String get noLateScans => 'No late scans';

  @override
  String get noMissedScans => 'No missed scans';

  @override
  String get loadMore => 'Load more';

  @override
  String get allCaughtUp => 'You\'re all caught up';

  @override
  String get noHistory => 'No scan history found';

  @override
  String get historyLoadFailed => 'Couldn\'t load history';

  @override
  String get historyEmptyHint => 'Checkpoints you scan will show up here.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get reportComingSoon => 'Patrol reports will be available here soon.';

  @override
  String get myProfile => 'My Profile';

  @override
  String securityGuardCode(String code) {
    return 'Security Guard · $code';
  }

  @override
  String get personalDetails => 'Personal details';

  @override
  String get preferences => 'Preferences';

  @override
  String get email => 'Email';

  @override
  String get employeeCode => 'Employee code';

  @override
  String get address => 'Address';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutQuestion => 'Log out?';

  @override
  String get logOutMessage =>
      'You will need to sign in again with an OTP to continue your patrol.';

  @override
  String get errorTimeout => 'Connection timed out. Please try again.';

  @override
  String get errorNoInternet => 'No internet connection.';

  @override
  String get errorCancelled => 'Request cancelled.';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get errorOtpExpired =>
      'OTP session expired. Please request a new code.';

  @override
  String get errorOtpCooldown => 'Please wait before asking for a new code.';

  @override
  String get errorWrongQr => 'This QR code is not for this checkpoint.';

  @override
  String get errorWindowClosed => 'The time for this checkpoint is over.';

  @override
  String get months => 'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec';
}
