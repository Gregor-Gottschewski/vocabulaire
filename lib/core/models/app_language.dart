import 'package:vocabulaire/l10n/app_localizations.dart';

/// [Language] represents a language that can be chosen
/// as vocabulary language.
enum Language {
  german('de', 'deu'),
  english('en', 'eng'),
  french('fr', 'fra'),
  spanish('es', 'spa'),
  italian('it', 'ita'),
  portuguese('pt', 'por'),
  dutch('nl', 'nld'),
  russian('ru', 'rus'),
  polish('pl', 'pol'),
  turkish('tr', 'tur'),
  chinese('zh', 'cmn'),
  japanese('ja', 'jpn'),
  danish('da', 'dan'),
  czech('cs', 'ces'),
  hungarian('hu', 'hun'),
  korean('ko', 'kor');

  final String iso639_1;
  final String iso639_3;

  const Language(this.iso639_1, this.iso639_3);

  static Language? fromCode(String? code) {
    if (code == null) return null;
    for (final language in Language.values) {
      if (language.iso639_1 == code) return language;
    }
    return null;
  }

  /// Display name of a language code — falls back to the raw text for custom
  /// (non-[Language]) entries.
  static String labelFor(String? code, AppLocalizations l10n) {
    if (code == null) return '';
    return fromCode(code)?.displayName(l10n) ?? code;
  }

  String displayName(AppLocalizations l10n) {
    switch (this) {
      case Language.german:
        return l10n.languageGerman;
      case Language.english:
        return l10n.languageEnglish;
      case Language.french:
        return l10n.languageFrench;
      case Language.spanish:
        return l10n.languageSpanish;
      case Language.italian:
        return l10n.languageItalian;
      case Language.portuguese:
        return l10n.languagePortuguese;
      case Language.dutch:
        return l10n.languageDutch;
      case Language.russian:
        return l10n.languageRussian;
      case Language.polish:
        return l10n.languagePolish;
      case Language.turkish:
        return l10n.languageTurkish;
      case Language.chinese:
        return l10n.languageChinese;
      case Language.japanese:
        return l10n.languageJapanese;
      case Language.danish:
        return l10n.languageDanish;
      case Language.czech:
        return l10n.languageCzech;
      case Language.hungarian:
        return l10n.languageHungarian;
      case Language.korean:
        return l10n.languageKorean;
    }
  }
}
