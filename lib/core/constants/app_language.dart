/// Languages offered on the Profile screen. English is the default.
/// App texts live in lib/l10n/app_<code>.arb.
enum AppLanguage {
  english('en', 'English', 'English', 'A'),
  bengali('bn', 'Bengali', 'বাংলা', 'অ'),
  hindi('hi', 'Hindi', 'हिन्दी', 'अ');

  final String code;
  final String label;

  /// The language's name written in the language itself.
  final String nativeName;

  /// Letter shown in the option's round badge.
  final String letter;

  const AppLanguage(this.code, this.label, this.nativeName, this.letter);

  static AppLanguage fromCode(String? code) =>
      values.firstWhere((l) => l.code == code, orElse: () => english);
}
