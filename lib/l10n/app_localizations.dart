import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Smart patrol. Verified rounds.'**
  String get tagline;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {number}'**
  String version(String number);

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The whole app will use this language. You can change it later from Profile.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @languageSelected.
  ///
  /// In en, this message translates to:
  /// **'English language selected'**
  String get languageSelected;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @onTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get onTime;

  /// No description provided for @late.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get late;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @checkpoint.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint'**
  String get checkpoint;

  /// No description provided for @checkpoints.
  ///
  /// In en, this message translates to:
  /// **'Checkpoints'**
  String get checkpoints;

  /// No description provided for @scanNow.
  ///
  /// In en, this message translates to:
  /// **'Scan now'**
  String get scanNow;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in again.'**
  String get sessionExpired;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get navReport;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @welcomeGuard.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Guard'**
  String get welcomeGuard;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your registered mobile number to see today\'s patrol tasks.'**
  String get loginSubtitle;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @accessManaged.
  ///
  /// In en, this message translates to:
  /// **'Access is managed by your admin'**
  String get accessManaged;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @validNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Valid number. Tap Send OTP to continue.'**
  String get validNumberHint;

  /// No description provided for @smsHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 4-digit verification code by SMS.'**
  String get smsHint;

  /// No description provided for @enterMobile.
  ///
  /// In en, this message translates to:
  /// **'Please enter your mobile number'**
  String get enterMobile;

  /// No description provided for @invalidMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get invalidMobile;

  /// No description provided for @otpSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send OTP. Please try again.'**
  String get otpSendFailed;

  /// No description provided for @verifyNumber.
  ///
  /// In en, this message translates to:
  /// **'Verify your number'**
  String get verifyNumber;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4-digit code sent to {mobile}'**
  String otpSentTo(String mobile);

  /// No description provided for @otpResent.
  ///
  /// In en, this message translates to:
  /// **'A new code has been sent'**
  String get otpResent;

  /// No description provided for @otpResendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not resend the code'**
  String get otpResendFailed;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4-digit code'**
  String get enterOtp;

  /// No description provided for @otpIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect code. Please try again.'**
  String get otpIncorrect;

  /// No description provided for @verifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyContinue;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String resendIn(String time);

  /// No description provided for @noCodeReceived.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get the code?'**
  String get noCodeReceived;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get goodEvening;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @todaysDuty.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S DUTY'**
  String get todaysDuty;

  /// No description provided for @nextDuty.
  ///
  /// In en, this message translates to:
  /// **'NEXT DUTY'**
  String get nextDuty;

  /// No description provided for @duty.
  ///
  /// In en, this message translates to:
  /// **'Duty'**
  String get duty;

  /// No description provided for @onDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get onDuty;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @noDutyToday.
  ///
  /// In en, this message translates to:
  /// **'No duty for you today.'**
  String get noDutyToday;

  /// No description provided for @dutyNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Your duty has not started yet'**
  String get dutyNotStarted;

  /// No description provided for @noMoreCheckpoints.
  ///
  /// In en, this message translates to:
  /// **'No more checkpoints today'**
  String get noMoreCheckpoints;

  /// No description provided for @noCheckpointOpen.
  ///
  /// In en, this message translates to:
  /// **'No checkpoint is open right now'**
  String get noCheckpointOpen;

  /// No description provided for @nextUnlocksAt.
  ///
  /// In en, this message translates to:
  /// **'Next checkpoint unlocks at {time}'**
  String nextUnlocksAt(String time);

  /// No description provided for @lastCheckpoint.
  ///
  /// In en, this message translates to:
  /// **'This is the last checkpoint'**
  String get lastCheckpoint;

  /// No description provided for @scannedTime.
  ///
  /// In en, this message translates to:
  /// **'Scanned · {time}'**
  String scannedTime(String time);

  /// No description provided for @graceTime.
  ///
  /// In en, this message translates to:
  /// **'Grace time'**
  String get graceTime;

  /// No description provided for @graceTimeCaps.
  ///
  /// In en, this message translates to:
  /// **'GRACE TIME'**
  String get graceTimeCaps;

  /// No description provided for @scanBefore.
  ///
  /// In en, this message translates to:
  /// **'Scan before {time}'**
  String scanBefore(String time);

  /// No description provided for @endsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends {time}'**
  String endsAt(String time);

  /// No description provided for @opensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens {time}'**
  String opensAt(String time);

  /// No description provided for @lockedCheckpoint.
  ///
  /// In en, this message translates to:
  /// **'Locked checkpoint'**
  String get lockedCheckpoint;

  /// No description provided for @unlocksIn.
  ///
  /// In en, this message translates to:
  /// **'Unlocks in {time}'**
  String unlocksIn(String time);

  /// No description provided for @windowToast.
  ///
  /// In en, this message translates to:
  /// **'Scan {name} now! Closes in {time}'**
  String windowToast(String name, String time);

  /// No description provided for @graceToast.
  ///
  /// In en, this message translates to:
  /// **'Window is over. Scan {name} in {time} or it will be missed.'**
  String graceToast(String name, String time);

  /// No description provided for @scanCheckpoint.
  ///
  /// In en, this message translates to:
  /// **'Scan Checkpoint'**
  String get scanCheckpoint;

  /// No description provided for @flashlight.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get flashlight;

  /// No description provided for @verifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get verifying;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Align the QR code on the wall inside the frame.\nIt scans automatically.'**
  String get scanHint;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is off.\nAllow it in Settings to scan.'**
  String get cameraDenied;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera not available'**
  String get cameraUnavailable;

  /// No description provided for @checkpointVerified.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint verified'**
  String get checkpointVerified;

  /// No description provided for @verifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} has been marked as scanned and added to your patrol report.'**
  String verifiedMessage(String name);

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @scannedAt.
  ///
  /// In en, this message translates to:
  /// **'Scanned at'**
  String get scannedAt;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @returningHome.
  ///
  /// In en, this message translates to:
  /// **'Returning to Home…  Tap to go now'**
  String get returningHome;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan History'**
  String get historyTitle;

  /// No description provided for @historySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every checkpoint you have scanned'**
  String get historySubtitle;

  /// No description provided for @acceptedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} accepted'**
  String acceptedCount(int count);

  /// No description provided for @missedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} missed'**
  String missedCount(int count);

  /// No description provided for @scanCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 scan} other{{count} scans}}'**
  String scanCount(int count);

  /// No description provided for @noOnTimeScans.
  ///
  /// In en, this message translates to:
  /// **'No on time scans'**
  String get noOnTimeScans;

  /// No description provided for @noLateScans.
  ///
  /// In en, this message translates to:
  /// **'No late scans'**
  String get noLateScans;

  /// No description provided for @noMissedScans.
  ///
  /// In en, this message translates to:
  /// **'No missed scans'**
  String get noMissedScans;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get allCaughtUp;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No scan history found'**
  String get noHistory;

  /// No description provided for @historyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load history'**
  String get historyLoadFailed;

  /// No description provided for @historyEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Checkpoints you scan will show up here.'**
  String get historyEmptyHint;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @reportComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Patrol reports will be available here soon.'**
  String get reportComingSoon;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @securityGuardCode.
  ///
  /// In en, this message translates to:
  /// **'Security Guard · {code}'**
  String securityGuardCode(String code);

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @employeeCode.
  ///
  /// In en, this message translates to:
  /// **'Employee code'**
  String get employeeCode;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutQuestion;

  /// No description provided for @logOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again with an OTP to continue your patrol.'**
  String get logOutMessage;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errorNoInternet;

  /// No description provided for @errorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get errorCancelled;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;

  /// No description provided for @errorOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'OTP session expired. Please request a new code.'**
  String get errorOtpExpired;

  /// No description provided for @errorOtpCooldown.
  ///
  /// In en, this message translates to:
  /// **'Please wait before asking for a new code.'**
  String get errorOtpCooldown;

  /// No description provided for @errorWrongQr.
  ///
  /// In en, this message translates to:
  /// **'This QR code is not for this checkpoint.'**
  String get errorWrongQr;

  /// No description provided for @errorWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'The time for this checkpoint is over.'**
  String get errorWindowClosed;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec'**
  String get months;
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
      <String>['bn', 'en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
