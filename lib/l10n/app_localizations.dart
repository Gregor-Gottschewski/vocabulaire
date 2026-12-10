// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
    Locale('de'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @tabVokabeln.
  ///
  /// In de, this message translates to:
  /// **'Vokabeln'**
  String get tabVokabeln;

  /// No description provided for @tabGroups.
  ///
  /// In de, this message translates to:
  /// **'Gruppen'**
  String get tabGroups;

  /// No description provided for @tabEinstellungen.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get tabEinstellungen;

  /// No description provided for @homeEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Boxen vorhanden.'**
  String get homeEmpty;

  /// No description provided for @addBox.
  ///
  /// In de, this message translates to:
  /// **'Neue Box'**
  String get addBox;

  /// No description provided for @groupsEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Gruppen vorhanden.'**
  String get groupsEmpty;

  /// No description provided for @addGroup.
  ///
  /// In de, this message translates to:
  /// **'Neue Gruppe'**
  String get addGroup;

  /// No description provided for @lockedGroupTitle.
  ///
  /// In de, this message translates to:
  /// **'Diese Gruppe ist online gespeichert'**
  String get lockedGroupTitle;

  /// No description provided for @lockedGroupMessage.
  ///
  /// In de, this message translates to:
  /// **'Du bist kein Premium-Nutzer und hast daher aktuell keinen Zugriff auf diese Gruppe. Wähle eine der folgenden Optionen, um trotzdem auf deine Daten zuzugreifen.'**
  String get lockedGroupMessage;

  /// No description provided for @lockedGroupUpgrade.
  ///
  /// In de, this message translates to:
  /// **'Zu Premium wechseln'**
  String get lockedGroupUpgrade;

  /// No description provided for @lockedGroupDownload.
  ///
  /// In de, this message translates to:
  /// **'Herunterladen'**
  String get lockedGroupDownload;

  /// No description provided for @lockedGroupDownloadConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Gruppe herunterladen'**
  String get lockedGroupDownloadConfirmTitle;

  /// No description provided for @lockedGroupDownloadConfirmMessage.
  ///
  /// In de, this message translates to:
  /// **'Die Gruppe wird auf diesem Gerät gespeichert und vom Server entfernt. Alle anderen mit deinem Konto verbundenen Geräte verlieren dadurch den Zugriff auf diese Gruppe.'**
  String get lockedGroupDownloadConfirmMessage;

  /// No description provided for @back.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get back;

  /// No description provided for @overdueCardsCounter.
  ///
  /// In de, this message translates to:
  /// **'{num} fällig'**
  String overdueCardsCounter(int num);

  /// No description provided for @groupTileBoxCount.
  ///
  /// In de, this message translates to:
  /// **'{count} Boxen'**
  String groupTileBoxCount(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settingsTitle;

  /// No description provided for @settingsSectionUserExperience.
  ///
  /// In de, this message translates to:
  /// **'Nutzererlebnis'**
  String get settingsSectionUserExperience;

  /// No description provided for @settingsSectionPremiumFeatures.
  ///
  /// In de, this message translates to:
  /// **'Premiumfunktionen'**
  String get settingsSectionPremiumFeatures;

  /// No description provided for @settingsSectionYourContent.
  ///
  /// In de, this message translates to:
  /// **'Deine Inhalte'**
  String get settingsSectionYourContent;

  /// No description provided for @settingsChangeEmail.
  ///
  /// In de, this message translates to:
  /// **'E-Mail-Adresse ändern'**
  String get settingsChangeEmail;

  /// No description provided for @settingsChangePassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort ändern'**
  String get settingsChangePassword;

  /// No description provided for @settingsAccountDeletion.
  ///
  /// In de, this message translates to:
  /// **'Konto löschen'**
  String get settingsAccountDeletion;

  /// No description provided for @settingsCardAnimations.
  ///
  /// In de, this message translates to:
  /// **'Kartenanimationen'**
  String get settingsCardAnimations;

  /// No description provided for @settingsListeningInReview.
  ///
  /// In de, this message translates to:
  /// **'Hören im Lernmodus'**
  String get settingsListeningInReview;

  /// No description provided for @settingsListeningAlways.
  ///
  /// In de, this message translates to:
  /// **'Immer'**
  String get settingsListeningAlways;

  /// No description provided for @settingsListeningSometimes.
  ///
  /// In de, this message translates to:
  /// **'Manchmal'**
  String get settingsListeningSometimes;

  /// No description provided for @settingsListeningNever.
  ///
  /// In de, this message translates to:
  /// **'Nie'**
  String get settingsListeningNever;

  /// No description provided for @settingsSyncStatus.
  ///
  /// In de, this message translates to:
  /// **'Synchronisierungsstatus'**
  String get settingsSyncStatus;

  /// No description provided for @settingsSyncStatusSynced.
  ///
  /// In de, this message translates to:
  /// **'Aktuell'**
  String get settingsSyncStatusSynced;

  /// No description provided for @settingsSyncStatusSyncing.
  ///
  /// In de, this message translates to:
  /// **'Wird synchronisiert…'**
  String get settingsSyncStatusSyncing;

  /// No description provided for @settingsSyncStatusOffline.
  ///
  /// In de, this message translates to:
  /// **'Offline'**
  String get settingsSyncStatusOffline;

  /// No description provided for @settingsLicenses.
  ///
  /// In de, this message translates to:
  /// **'Lizenzen'**
  String get settingsLicenses;

  /// No description provided for @licensesOpenSource.
  ///
  /// In de, this message translates to:
  /// **'Open-Source-Lizenzen'**
  String get licensesOpenSource;

  /// No description provided for @tatoebaDescription.
  ///
  /// In de, this message translates to:
  /// **'Vocabulaire nutzt Tatoeba, eine von der Community gepflegte Sammlung von Sätzen und Übersetzungen, um Beispielsätze für deine Vokabeln vorzuschlagen. Die Sätze und Audioaufnahmen stammen von den Mitwirkenden bei Tatoeba und unterliegen deren jeweiligen Lizenzen.'**
  String get tatoebaDescription;

  /// No description provided for @tatoebaTermsOfUse.
  ///
  /// In de, this message translates to:
  /// **'Nutzungsbedingungen von Tatoeba'**
  String get tatoebaTermsOfUse;

  /// No description provided for @settingsVersion.
  ///
  /// In de, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsGithub.
  ///
  /// In de, this message translates to:
  /// **'Vocabulaire auf GitHub'**
  String get settingsGithub;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In de, this message translates to:
  /// **'Datenschutzerklärung'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsManageSubscription.
  ///
  /// In de, this message translates to:
  /// **'Abo verwalten'**
  String get settingsManageSubscription;

  /// No description provided for @settingsExportAll.
  ///
  /// In de, this message translates to:
  /// **'Backup erstellen'**
  String get settingsExportAll;

  /// No description provided for @settingsVocabularyUsage.
  ///
  /// In de, this message translates to:
  /// **'Vokabeln online'**
  String get settingsVocabularyUsage;

  /// No description provided for @settingsVocabularyUsageValue.
  ///
  /// In de, this message translates to:
  /// **'{count}/{limit}'**
  String settingsVocabularyUsageValue(int count, int limit);

  /// No description provided for @settingsAudioUsage.
  ///
  /// In de, this message translates to:
  /// **'Audiospeicher online'**
  String get settingsAudioUsage;

  /// No description provided for @settingsAudioUsageValue.
  ///
  /// In de, this message translates to:
  /// **'{percent} %'**
  String settingsAudioUsageValue(int percent);

  /// No description provided for @editVocabNew.
  ///
  /// In de, this message translates to:
  /// **'Neue Vokabel'**
  String get editVocabNew;

  /// No description provided for @editVocabEdit.
  ///
  /// In de, this message translates to:
  /// **'Vokabel bearbeiten'**
  String get editVocabEdit;

  /// No description provided for @editVocabFront.
  ///
  /// In de, this message translates to:
  /// **'Front'**
  String get editVocabFront;

  /// No description provided for @editVocabFrontHint.
  ///
  /// In de, this message translates to:
  /// **'Wort / Vorderseite'**
  String get editVocabFrontHint;

  /// No description provided for @editVocabBack.
  ///
  /// In de, this message translates to:
  /// **'Back'**
  String get editVocabBack;

  /// No description provided for @editVocabBackHint.
  ///
  /// In de, this message translates to:
  /// **'Bedeutung / Rückseite'**
  String get editVocabBackHint;

  /// No description provided for @editVocabDescriptionLabel.
  ///
  /// In de, this message translates to:
  /// **'Beschreibung / Beispiel'**
  String get editVocabDescriptionLabel;

  /// No description provided for @editVocabDescriptionHint.
  ///
  /// In de, this message translates to:
  /// **'Optionales Beispiel oder Beschreibung'**
  String get editVocabDescriptionHint;

  /// No description provided for @editVocabAudio.
  ///
  /// In de, this message translates to:
  /// **'Audioaufnahme'**
  String get editVocabAudio;

  /// No description provided for @editVocabNoPermission.
  ///
  /// In de, this message translates to:
  /// **'Keine Berechtigung'**
  String get editVocabNoPermission;

  /// No description provided for @editVocabMicPermission.
  ///
  /// In de, this message translates to:
  /// **'Die App benötigt Zugriff auf das Mikrofon, um Audioaufnahmen zu ermöglichen. Bitte erteilen Sie die Berechtigung in den Einstellungen.'**
  String get editVocabMicPermission;

  /// No description provided for @editVocabMissingInput.
  ///
  /// In de, this message translates to:
  /// **'Fehlende Eingabe'**
  String get editVocabMissingInput;

  /// No description provided for @editVocabMissingInputMessage.
  ///
  /// In de, this message translates to:
  /// **'Bitte Vorder- und Rückseite ausfüllen.'**
  String get editVocabMissingInputMessage;

  /// No description provided for @editVocabExists.
  ///
  /// In de, this message translates to:
  /// **'Vokabel existiert bereits'**
  String get editVocabExists;

  /// No description provided for @editVocabExistsMessage.
  ///
  /// In de, this message translates to:
  /// **'Diese Vokabel existiert bereits in diesem Box. Soll die Vokabel trotzdem hinzugefügt werden?'**
  String get editVocabExistsMessage;

  /// No description provided for @editVocabAddAnyway.
  ///
  /// In de, this message translates to:
  /// **'Trotzdem hinzufügen'**
  String get editVocabAddAnyway;

  /// No description provided for @editVocabSave.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get editVocabSave;

  /// No description provided for @editVocabStats.
  ///
  /// In de, this message translates to:
  /// **'Statistiken'**
  String get editVocabStats;

  /// No description provided for @editVocabActionsSheetTitle.
  ///
  /// In de, this message translates to:
  /// **'Weitere Bearbeitungsoptionen'**
  String get editVocabActionsSheetTitle;

  /// No description provided for @editVocabForgot.
  ///
  /// In de, this message translates to:
  /// **'Ich habe das vergessen'**
  String get editVocabForgot;

  /// No description provided for @editVocabForgotMessage.
  ///
  /// In de, this message translates to:
  /// **'Hiermit wird die Bewertung \'Nochmal\' angewertet. Das verändert die Stabilität und Schwierigkeit.'**
  String get editVocabForgotMessage;

  /// No description provided for @editVocabResetRating.
  ///
  /// In de, this message translates to:
  /// **'Bewertung zurücksetzen'**
  String get editVocabResetRating;

  /// No description provided for @editVocabResetRatingMessage.
  ///
  /// In de, this message translates to:
  /// **'Du bist im Begriff die Statistiken zurückzusetzen. Damit werden die Werte Stabilität und Schwierigkeit auf Standardwerte gesetzt. Die nächste Abfrage findet umgehend statt.'**
  String get editVocabResetRatingMessage;

  /// No description provided for @editVocabDue.
  ///
  /// In de, this message translates to:
  /// **'Nächste Abfrage: {dueDate}'**
  String editVocabDue(String dueDate);

  /// No description provided for @editVocabOverdue.
  ///
  /// In de, this message translates to:
  /// **'überfällig'**
  String get editVocabOverdue;

  /// No description provided for @editVocabDifficulty.
  ///
  /// In de, this message translates to:
  /// **'Komplexität: {difficulty} von 10'**
  String editVocabDifficulty(String difficulty);

  /// No description provided for @editVocabStability.
  ///
  /// In de, this message translates to:
  /// **'Stabilität: {stability}'**
  String editVocabStability(String stability);

  /// No description provided for @editVocabConjugationSection.
  ///
  /// In de, this message translates to:
  /// **'Konjugation'**
  String get editVocabConjugationSection;

  /// No description provided for @editVocabConjugationTempsHint.
  ///
  /// In de, this message translates to:
  /// **'Tempus'**
  String get editVocabConjugationTempsHint;

  /// No description provided for @editVocabConjugationFormsHint.
  ///
  /// In de, this message translates to:
  /// **'Formen'**
  String get editVocabConjugationFormsHint;

  /// No description provided for @editVocabConjugationAdd.
  ///
  /// In de, this message translates to:
  /// **'+ Konjugation hinzufügen'**
  String get editVocabConjugationAdd;

  /// No description provided for @reviewCard.
  ///
  /// In de, this message translates to:
  /// **'{index} von {total}'**
  String reviewCard(int index, int total);

  /// No description provided for @reviewPlay.
  ///
  /// In de, this message translates to:
  /// **'Anhören'**
  String get reviewPlay;

  /// No description provided for @reviewPlayToListen.
  ///
  /// In de, this message translates to:
  /// **'Zum Anhören abspielen'**
  String get reviewPlayToListen;

  /// No description provided for @reviewShowTranslation.
  ///
  /// In de, this message translates to:
  /// **'Übersetzung anzeigen'**
  String get reviewShowTranslation;

  /// No description provided for @reviewShowBack.
  ///
  /// In de, this message translates to:
  /// **'Rückseite anzeigen'**
  String get reviewShowBack;

  /// No description provided for @reviewAgain.
  ///
  /// In de, this message translates to:
  /// **'Nochmal'**
  String get reviewAgain;

  /// No description provided for @reviewHard.
  ///
  /// In de, this message translates to:
  /// **'Schwer'**
  String get reviewHard;

  /// No description provided for @reviewGood.
  ///
  /// In de, this message translates to:
  /// **'Gut'**
  String get reviewGood;

  /// No description provided for @reviewEasy.
  ///
  /// In de, this message translates to:
  /// **'Einfach'**
  String get reviewEasy;

  /// No description provided for @reviewSkip.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get reviewSkip;

  /// No description provided for @reviewRevert.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get reviewRevert;

  /// No description provided for @reviewExample.
  ///
  /// In de, this message translates to:
  /// **'Beispiel: {example}'**
  String reviewExample(String example);

  /// No description provided for @reviewSummaryTitle.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Vokabel bewertet} other{{count} Vokabeln bewertet}}'**
  String reviewSummaryTitle(int count);

  /// No description provided for @reviewSummaryNext.
  ///
  /// In de, this message translates to:
  /// **'Nächste Sitzung?'**
  String get reviewSummaryNext;

  /// No description provided for @reviewCancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get reviewCancel;

  /// No description provided for @reviewContinue.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get reviewContinue;

  /// No description provided for @reviewNothingLeft.
  ///
  /// In de, this message translates to:
  /// **'Im Moment gibt es nichts mehr zu lernen.'**
  String get reviewNothingLeft;

  /// No description provided for @boxDetailDescription.
  ///
  /// In de, this message translates to:
  /// **'Beschreibung'**
  String get boxDetailDescription;

  /// No description provided for @boxTileNoDescription.
  ///
  /// In de, this message translates to:
  /// **'Keine Beschreibung vorhanden'**
  String get boxTileNoDescription;

  /// No description provided for @boxDetailFlipLanguages.
  ///
  /// In de, this message translates to:
  /// **'Sprachen tauschen'**
  String get boxDetailFlipLanguages;

  /// No description provided for @boxDetailDueVocabs.
  ///
  /// In de, this message translates to:
  /// **'Fällige Vokabeln abfragen'**
  String get boxDetailDueVocabs;

  /// No description provided for @boxDetailMethod.
  ///
  /// In de, this message translates to:
  /// **'Lernmethode'**
  String get boxDetailMethod;

  /// No description provided for @boxDetailDailyLimit.
  ///
  /// In de, this message translates to:
  /// **'Tageslimit neuer Karten'**
  String get boxDetailDailyLimit;

  /// No description provided for @boxDetailNewCardsPerDay.
  ///
  /// In de, this message translates to:
  /// **'Neue Karten / Tag'**
  String get boxDetailNewCardsPerDay;

  /// No description provided for @boxDetailEditVocabs.
  ///
  /// In de, this message translates to:
  /// **'Vokabeln bearbeiten'**
  String get boxDetailEditVocabs;

  /// No description provided for @boxDetailStart.
  ///
  /// In de, this message translates to:
  /// **'Starten'**
  String get boxDetailStart;

  /// No description provided for @boxDetailDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Box löschen'**
  String get boxDetailDeleteTitle;

  /// No description provided for @boxDetailDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du diese Box wirklich löschen?'**
  String get boxDetailDeleteMessage;

  /// No description provided for @boxDetailDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get boxDetailDelete;

  /// No description provided for @boxDetailNotFound.
  ///
  /// In de, this message translates to:
  /// **'Box nicht gefunden'**
  String get boxDetailNotFound;

  /// No description provided for @boxDetailSubline.
  ///
  /// In de, this message translates to:
  /// **'{total} Vokabeln — {due} jetzt fällig'**
  String boxDetailSubline(int total, int due);

  /// No description provided for @boxDetailDailyLimitValue.
  ///
  /// In de, this message translates to:
  /// **'{count} Karten'**
  String boxDetailDailyLimitValue(int count);

  /// No description provided for @boxDetailActionsSheetTitle.
  ///
  /// In de, this message translates to:
  /// **'Diese Box bearbeiten.'**
  String get boxDetailActionsSheetTitle;

  /// No description provided for @groupDetailActionsSheetTitle.
  ///
  /// In de, this message translates to:
  /// **'Diese Gruppe bearbeiten.'**
  String get groupDetailActionsSheetTitle;

  /// No description provided for @editAction.
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get editAction;

  /// No description provided for @export.
  ///
  /// In de, this message translates to:
  /// **'Exportieren'**
  String get export;

  /// No description provided for @exportBoxTitle.
  ///
  /// In de, this message translates to:
  /// **'{name} exportieren'**
  String exportBoxTitle(String name);

  /// No description provided for @exportProgressDialogTitle.
  ///
  /// In de, this message translates to:
  /// **'Lernfortschritt exportieren?'**
  String get exportProgressDialogTitle;

  /// No description provided for @exportProgressDialogMessage.
  ///
  /// In de, this message translates to:
  /// **'Soll auch dein Lernfortschritt gespeichert werden?'**
  String get exportProgressDialogMessage;

  /// No description provided for @groupDetailImportAction.
  ///
  /// In de, this message translates to:
  /// **'Importieren'**
  String get groupDetailImportAction;

  /// No description provided for @settingsImportBox.
  ///
  /// In de, this message translates to:
  /// **'Box importieren'**
  String get settingsImportBox;

  /// No description provided for @boxDetailDailyLimitOff.
  ///
  /// In de, this message translates to:
  /// **'Aus'**
  String get boxDetailDailyLimitOff;

  /// No description provided for @boxDetailDailyLimitEnable.
  ///
  /// In de, this message translates to:
  /// **'Tageslimit aktivieren'**
  String get boxDetailDailyLimitEnable;

  /// No description provided for @vocabListTitle.
  ///
  /// In de, this message translates to:
  /// **'Vokabeln'**
  String get vocabListTitle;

  /// No description provided for @vocabListEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Vokabeln vorhanden.'**
  String get vocabListEmpty;

  /// No description provided for @vocabListSearchPlaceholder.
  ///
  /// In de, this message translates to:
  /// **'Suchen'**
  String get vocabListSearchPlaceholder;

  /// No description provided for @vocabListNoResults.
  ///
  /// In de, this message translates to:
  /// **'Keine Vokabel gefunden.'**
  String get vocabListNoResults;

  /// No description provided for @vocabListClearSearch.
  ///
  /// In de, this message translates to:
  /// **'Leeren'**
  String get vocabListClearSearch;

  /// No description provided for @learningMethodAll.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get learningMethodAll;

  /// No description provided for @learningMethodHard.
  ///
  /// In de, this message translates to:
  /// **'Nur schwierige'**
  String get learningMethodHard;

  /// No description provided for @learningMethodNew.
  ///
  /// In de, this message translates to:
  /// **'Nur neue'**
  String get learningMethodNew;

  /// No description provided for @learningMethodUnstable.
  ///
  /// In de, this message translates to:
  /// **'Nur Instabile'**
  String get learningMethodUnstable;

  /// No description provided for @commonOk.
  ///
  /// In de, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonCancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get commonCancel;

  /// No description provided for @commonYes.
  ///
  /// In de, this message translates to:
  /// **'Ja'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In de, this message translates to:
  /// **'Nein'**
  String get commonNo;

  /// No description provided for @commonError.
  ///
  /// In de, this message translates to:
  /// **'Fehler'**
  String get commonError;

  /// No description provided for @commonNext.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get commonNext;

  /// No description provided for @errorExportDirectoryFailed.
  ///
  /// In de, this message translates to:
  /// **'Exportverzeichnis konnte nicht erstellt werden'**
  String get errorExportDirectoryFailed;

  /// No description provided for @errorExportWriteFailed.
  ///
  /// In de, this message translates to:
  /// **'Vokabeldaten konnten nicht gespeichert werden'**
  String get errorExportWriteFailed;

  /// No description provided for @errorExportAudioFailed.
  ///
  /// In de, this message translates to:
  /// **'Audiodateien konnten nicht kopiert werden'**
  String get errorExportAudioFailed;

  /// No description provided for @errorExportArchiveFailed.
  ///
  /// In de, this message translates to:
  /// **'Archiv konnte nicht erstellt werden'**
  String get errorExportArchiveFailed;

  /// No description provided for @errorExportCacheFailed.
  ///
  /// In de, this message translates to:
  /// **'Export-Cache konnte nicht geleert werden'**
  String get errorExportCacheFailed;

  /// No description provided for @errorExportBulkDirectoryFailed.
  ///
  /// In de, this message translates to:
  /// **'Export konnte nicht vorbereitet werden'**
  String get errorExportBulkDirectoryFailed;

  /// No description provided for @errorExportBulkArchiveFailed.
  ///
  /// In de, this message translates to:
  /// **'Boxen konnten nicht für den Export verpackt werden'**
  String get errorExportBulkArchiveFailed;

  /// No description provided for @errorImportMissingStoreFile.
  ///
  /// In de, this message translates to:
  /// **'Ungültiges Dateiformat: store.json fehlt im Archiv'**
  String get errorImportMissingStoreFile;

  /// No description provided for @errorImportInvalidFormat.
  ///
  /// In de, this message translates to:
  /// **'Ungültiges Dateiformat: JSON-Objekt erwartet'**
  String get errorImportInvalidFormat;

  /// No description provided for @errorImportGroupMismatch.
  ///
  /// In de, this message translates to:
  /// **'Diese Box passt nicht zur Gruppe: Typ oder Sprache stimmen nicht überein'**
  String get errorImportGroupMismatch;

  /// No description provided for @errorImportFailed.
  ///
  /// In de, this message translates to:
  /// **'Die Box konnte nicht importiert werden.'**
  String get errorImportFailed;

  /// No description provided for @errorDuplicateBoxName.
  ///
  /// In de, this message translates to:
  /// **'Eine Box mit dem Namen \"{name}\" existiert bereits'**
  String errorDuplicateBoxName(String name);

  /// No description provided for @errorDuplicateGroupName.
  ///
  /// In de, this message translates to:
  /// **'Eine Gruppe mit dem Namen \"{name}\" existiert bereits. Bitte wähle einen anderen Namen.'**
  String errorDuplicateGroupName(String name);

  /// No description provided for @errorNetworkUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Keine Internetverbindung. Bitte prüfe deine Verbindung und versuche es erneut.'**
  String get errorNetworkUnavailable;

  /// No description provided for @errorMoveGroupOfflineFailed.
  ///
  /// In de, this message translates to:
  /// **'Gruppe konnte nicht ausgelagert werden'**
  String get errorMoveGroupOfflineFailed;

  /// No description provided for @errorMoveGroupOnlineFailed.
  ///
  /// In de, this message translates to:
  /// **'Gruppe konnte nicht online gestellt werden'**
  String get errorMoveGroupOnlineFailed;

  /// No description provided for @errorAddVocabularyFailed.
  ///
  /// In de, this message translates to:
  /// **'Vokabel konnte nicht gespeichert werden'**
  String get errorAddVocabularyFailed;

  /// No description provided for @errorVocabularyLimitReached.
  ///
  /// In de, this message translates to:
  /// **'Vokabel-Limit für Online-Boxen erreicht. Lagere eine Box aus, um Platz für neue Online-Vokabeln zu schaffen.'**
  String get errorVocabularyLimitReached;

  /// No description provided for @errorGroupLimitReached.
  ///
  /// In de, this message translates to:
  /// **'Limit von 1000 Gruppen erreicht.'**
  String get errorGroupLimitReached;

  /// No description provided for @errorBoxLimitPerGroupReached.
  ///
  /// In de, this message translates to:
  /// **'Limit von 800 Boxen pro Gruppe erreicht.'**
  String get errorBoxLimitPerGroupReached;

  /// No description provided for @errorAudioDownloadFailed.
  ///
  /// In de, this message translates to:
  /// **'Eine Audioaufnahme konnte nicht heruntergeladen werden. Es wurde nichts verschoben. Bitte prüfe deine Verbindung und versuche es erneut.'**
  String get errorAudioDownloadFailed;

  /// No description provided for @errorAudioStorageLimitReached.
  ///
  /// In de, this message translates to:
  /// **'Audio-Speicherlimit erreicht. Lagere eine Box aus, um Speicherplatz freizugeben.'**
  String get errorAudioStorageLimitReached;

  /// No description provided for @editVocabGenerateAudio.
  ///
  /// In de, this message translates to:
  /// **'Generieren'**
  String get editVocabGenerateAudio;

  /// No description provided for @editVocabOverwriteAudioTitle.
  ///
  /// In de, this message translates to:
  /// **'Aufnahme überschreiben?'**
  String get editVocabOverwriteAudioTitle;

  /// No description provided for @editVocabOverwriteAudioMessage.
  ///
  /// In de, this message translates to:
  /// **'Für diese Karte existiert bereits eine Audioaufnahme. Soll sie durch eine neue Audio ersetzt werden?'**
  String get editVocabOverwriteAudioMessage;

  /// No description provided for @editVocabOverwriteAudioConfirm.
  ///
  /// In de, this message translates to:
  /// **'Überschreiben'**
  String get editVocabOverwriteAudioConfirm;

  /// No description provided for @editVocabTtsTooLongHint.
  ///
  /// In de, this message translates to:
  /// **'Sprachausgabe ist nur bis 65 Zeichen verfügbar. Deine Eingabe hat {len} Zeichen.'**
  String editVocabTtsTooLongHint(Object len);

  /// No description provided for @editVocabUnsavedChangesTitle.
  ///
  /// In de, this message translates to:
  /// **'Sollen deine Änderungen gespeichert werden?'**
  String get editVocabUnsavedChangesTitle;

  /// No description provided for @editVocabUnsavedChangesSaveAndLeave.
  ///
  /// In de, this message translates to:
  /// **'Speichern und verlassen'**
  String get editVocabUnsavedChangesSaveAndLeave;

  /// No description provided for @editVocabUnsavedChangesDiscard.
  ///
  /// In de, this message translates to:
  /// **'Eingaben verwerfen'**
  String get editVocabUnsavedChangesDiscard;

  /// No description provided for @editVocabDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Vokabel löschen'**
  String get editVocabDeleteTitle;

  /// No description provided for @editVocabDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du diese Vokabel wirklich löschen?'**
  String get editVocabDeleteMessage;

  /// No description provided for @editVocabDeleteConfirm.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get editVocabDeleteConfirm;

  /// No description provided for @errorTtsEmptyText.
  ///
  /// In de, this message translates to:
  /// **'Die Rückseite darf nicht leer sein, um eine Aussprache zu generieren.'**
  String get errorTtsEmptyText;

  /// No description provided for @errorTtsTextTooLong.
  ///
  /// In de, this message translates to:
  /// **'Der Text für die Sprachausgabe darf maximal 65 Zeichen lang sein.'**
  String get errorTtsTextTooLong;

  /// No description provided for @errorTtsRateLimitExceeded.
  ///
  /// In de, this message translates to:
  /// **'Tageslimit für Sprachausgabe-Generierungen erreicht.'**
  String get errorTtsRateLimitExceeded;

  /// No description provided for @errorTtsNotAuthenticated.
  ///
  /// In de, this message translates to:
  /// **'Anmeldung fehlgeschlagen. Bitte erneut versuchen.'**
  String get errorTtsNotAuthenticated;

  /// No description provided for @errorTtsUnknownError.
  ///
  /// In de, this message translates to:
  /// **'Die Sprachausgabe konnte nicht generiert werden. Bitte überprüfe deine Internetverbindung.'**
  String get errorTtsUnknownError;

  /// No description provided for @loginTitle.
  ///
  /// In de, this message translates to:
  /// **'Anmelden'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Deine Eintrittskarte in die Welt der Vokabeln. Melde dich an oder erstelle ein neues Konto.'**
  String get loginSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In de, this message translates to:
  /// **'Neu hier?'**
  String get registerTitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In de, this message translates to:
  /// **'E-Mail'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get loginPasswordLabel;

  /// No description provided for @loginRepeatPasswordLabel.
  ///
  /// In de, this message translates to:
  /// **'Passwort wiederholen'**
  String get loginRepeatPasswordLabel;

  /// No description provided for @loginSubmitButton.
  ///
  /// In de, this message translates to:
  /// **'Anmelden'**
  String get loginSubmitButton;

  /// No description provided for @registerSubmitButton.
  ///
  /// In de, this message translates to:
  /// **'Konto erstellen'**
  String get registerSubmitButton;

  /// No description provided for @loginSwitchToRegister.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Konto? Registrieren'**
  String get loginSwitchToRegister;

  /// No description provided for @loginSwitchToLogin.
  ///
  /// In de, this message translates to:
  /// **'Schon registriert? Anmelden'**
  String get loginSwitchToLogin;

  /// No description provided for @loginForgotPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort vergessen?'**
  String get loginForgotPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In de, this message translates to:
  /// **'Passwort zurücksetzen'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Du erhältst einen Link, um ein neues Passwort setzen zu können.'**
  String get resetPasswordSubtitle;

  /// No description provided for @resetPasswordEmailLabel.
  ///
  /// In de, this message translates to:
  /// **'E-Mail'**
  String get resetPasswordEmailLabel;

  /// No description provided for @resetPasswordSubmitButton.
  ///
  /// In de, this message translates to:
  /// **'Zurücksetzen'**
  String get resetPasswordSubmitButton;

  /// No description provided for @resetPasswordSuccessMessage.
  ///
  /// In de, this message translates to:
  /// **'Falls ein Konto mit dieser E-Mail-Adresse existiert, wurde eine Mail zum Zurücksetzen des Passworts verschickt.'**
  String get resetPasswordSuccessMessage;

  /// No description provided for @settingsSignOut.
  ///
  /// In de, this message translates to:
  /// **'Abmelden'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Möchtest Du Dich wirklich abmelden?'**
  String get settingsSignOutConfirmTitle;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In de, this message translates to:
  /// **'E-Mail bestätigen'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Wir haben eine Bestätigungsmail an {email} gesendet. Bitte bestätige deine E-Mail-Adresse, um Vocabulaire nutzen zu können. Prüfe auch deinen Spam-Ordner.'**
  String verifyEmailSubtitle(String email);

  /// No description provided for @verifyEmailResend.
  ///
  /// In de, this message translates to:
  /// **'E-Mail erneut senden'**
  String get verifyEmailResend;

  /// No description provided for @verifyEmailResendCountdown.
  ///
  /// In de, this message translates to:
  /// **'E-Mail erneut senden ({seconds})'**
  String verifyEmailResendCountdown(int seconds);

  /// No description provided for @verifyEmailResendSuccessTitle.
  ///
  /// In de, this message translates to:
  /// **'E-Mail gesendet'**
  String get verifyEmailResendSuccessTitle;

  /// No description provided for @verifyEmailResendSuccessMessage.
  ///
  /// In de, this message translates to:
  /// **'Wir haben dir eine neue Bestätigungsmail geschickt.'**
  String get verifyEmailResendSuccessMessage;

  /// No description provided for @changeEmailTitle.
  ///
  /// In de, this message translates to:
  /// **'E-Mail-Adresse ändern'**
  String get changeEmailTitle;

  /// No description provided for @changeEmailSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Deine aktuelle E-Mail-Adresse lautet {email}. Gib deine neue E-Mail-Adresse und dein aktuelles Passwort ein, um die Änderung zu bestätigen.'**
  String changeEmailSubtitle(String email);

  /// No description provided for @changeEmailNewEmailLabel.
  ///
  /// In de, this message translates to:
  /// **'Neue E-Mail-Adresse'**
  String get changeEmailNewEmailLabel;

  /// No description provided for @changeEmailPasswordLabel.
  ///
  /// In de, this message translates to:
  /// **'Aktuelles Passwort'**
  String get changeEmailPasswordLabel;

  /// No description provided for @changeEmailSubmitButton.
  ///
  /// In de, this message translates to:
  /// **'E-Mail-Adresse ändern'**
  String get changeEmailSubmitButton;

  /// No description provided for @changeEmailSuccessTitle.
  ///
  /// In de, this message translates to:
  /// **'Bestätigungsmail gesendet'**
  String get changeEmailSuccessTitle;

  /// No description provided for @changeEmailSuccessMessage.
  ///
  /// In de, this message translates to:
  /// **'Wir haben einen Bestätigungslink an deine neue E-Mail-Adresse gesendet. Deine E-Mail-Adresse ändert sich erst, wenn du darauf klickst.'**
  String get changeEmailSuccessMessage;

  /// No description provided for @changePasswordTitle.
  ///
  /// In de, this message translates to:
  /// **'Passwort ändern'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Gib dein aktuelles Passwort und ein neues Passwort ein, um die Änderung zu bestätigen.'**
  String get changePasswordSubtitle;

  /// No description provided for @changePasswordCurrentPasswordLabel.
  ///
  /// In de, this message translates to:
  /// **'Aktuelles Passwort'**
  String get changePasswordCurrentPasswordLabel;

  /// No description provided for @changePasswordNewPasswordLabel.
  ///
  /// In de, this message translates to:
  /// **'Neues Passwort'**
  String get changePasswordNewPasswordLabel;

  /// No description provided for @changePasswordConfirmPasswordLabel.
  ///
  /// In de, this message translates to:
  /// **'Neues Passwort bestätigen'**
  String get changePasswordConfirmPasswordLabel;

  /// No description provided for @changePasswordSubmitButton.
  ///
  /// In de, this message translates to:
  /// **'Passwort ändern'**
  String get changePasswordSubmitButton;

  /// No description provided for @changePasswordSuccessTitle.
  ///
  /// In de, this message translates to:
  /// **'Passwort geändert'**
  String get changePasswordSuccessTitle;

  /// No description provided for @changePasswordSuccessMessage.
  ///
  /// In de, this message translates to:
  /// **'Dein Passwort wurde erfolgreich geändert.'**
  String get changePasswordSuccessMessage;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In de, this message translates to:
  /// **'Konto löschen'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Gib dein aktuelles Passwort ein, um die endgültige Löschung deines Kontos zu bestätigen. Alle Vokabeln, Boxen, Gruppen und Audioaufnahmen werden unwiderruflich gelöscht.'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountPasswordLabel.
  ///
  /// In de, this message translates to:
  /// **'Aktuelles Passwort'**
  String get deleteAccountPasswordLabel;

  /// No description provided for @deleteAccountSubmitButton.
  ///
  /// In de, this message translates to:
  /// **'Konto löschen'**
  String get deleteAccountSubmitButton;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Konto endgültig löschen?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In de, this message translates to:
  /// **'Diese Aktion kann nicht rückgängig gemacht werden. Alle deine Daten werden unwiderruflich gelöscht.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @deleteAccountConfirmButton.
  ///
  /// In de, this message translates to:
  /// **'Endgültig löschen'**
  String get deleteAccountConfirmButton;

  /// No description provided for @errorAuthInvalidEmail.
  ///
  /// In de, this message translates to:
  /// **'Deine E-Mail-Adresse scheint nicht korrekt zu sein.'**
  String get errorAuthInvalidEmail;

  /// No description provided for @errorAuthUserDisabled.
  ///
  /// In de, this message translates to:
  /// **'Dein Konto wurde deaktiviert. Bitte kontaktiere unseren Support.'**
  String get errorAuthUserDisabled;

  /// No description provided for @errorAuthUserNotFound.
  ///
  /// In de, this message translates to:
  /// **'Die eingegebene E-Mail-Adresse oder das Passwort ist falsch.'**
  String get errorAuthUserNotFound;

  /// No description provided for @errorAuthWrongPassword.
  ///
  /// In de, this message translates to:
  /// **'Die eingegebene E-Mail-Adresse oder das Passwort ist falsch.'**
  String get errorAuthWrongPassword;

  /// No description provided for @errorAuthEmailAlreadyInUse.
  ///
  /// In de, this message translates to:
  /// **'Du hast bereits ein Konto mit dieser E-Mail-Adresse. Du wirst auf die Anmeldeseite weitergeleitet.'**
  String get errorAuthEmailAlreadyInUse;

  /// No description provided for @errorAuthWeakPassword.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort muss mindestens 8 Zeichen lang sein und mindestens einen Großbuchstaben, einen Kleinbuchstaben, eine Zahl und ein Sonderzeichen enthalten.'**
  String get errorAuthWeakPassword;

  /// No description provided for @errorAuthWeakPasswordDetailed.
  ///
  /// In de, this message translates to:
  /// **'Dein Passwort muss noch folgende Anforderungen erfüllen: {requirements}.'**
  String errorAuthWeakPasswordDetailed(String requirements);

  /// No description provided for @errorAuthPasswordsDoNotMatch.
  ///
  /// In de, this message translates to:
  /// **'Die Passwörter stimmen nicht überein.'**
  String get errorAuthPasswordsDoNotMatch;

  /// No description provided for @passwordRequirementMinLength.
  ///
  /// In de, this message translates to:
  /// **'mindestens {length} Zeichen'**
  String passwordRequirementMinLength(int length);

  /// No description provided for @passwordRequirementMaxLength.
  ///
  /// In de, this message translates to:
  /// **'höchstens {length} Zeichen'**
  String passwordRequirementMaxLength(int length);

  /// No description provided for @passwordRequirementLowercase.
  ///
  /// In de, this message translates to:
  /// **'einen Kleinbuchstaben'**
  String get passwordRequirementLowercase;

  /// No description provided for @passwordRequirementUppercase.
  ///
  /// In de, this message translates to:
  /// **'einen Großbuchstaben'**
  String get passwordRequirementUppercase;

  /// No description provided for @passwordRequirementDigit.
  ///
  /// In de, this message translates to:
  /// **'eine Zahl'**
  String get passwordRequirementDigit;

  /// No description provided for @passwordRequirementSymbol.
  ///
  /// In de, this message translates to:
  /// **'ein Sonderzeichen'**
  String get passwordRequirementSymbol;

  /// No description provided for @errorAuthNetworkFailed.
  ///
  /// In de, this message translates to:
  /// **'Keine Internetverbindung. Bitte versuche es erneut.'**
  String get errorAuthNetworkFailed;

  /// No description provided for @errorAuthTooManyRequests.
  ///
  /// In de, this message translates to:
  /// **'Du hast es zu oft versucht. Bitte versuche es später erneut.'**
  String get errorAuthTooManyRequests;

  /// No description provided for @errorAuthUnknownError.
  ///
  /// In de, this message translates to:
  /// **'Anmeldung fehlgeschlagen. Bitte versuche es erneut.'**
  String get errorAuthUnknownError;

  /// No description provided for @language.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get language;

  /// No description provided for @languageGerman.
  ///
  /// In de, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @languageEnglish.
  ///
  /// In de, this message translates to:
  /// **'Englisch'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In de, this message translates to:
  /// **'Französisch'**
  String get languageFrench;

  /// No description provided for @languageSpanish.
  ///
  /// In de, this message translates to:
  /// **'Spanisch'**
  String get languageSpanish;

  /// No description provided for @languageItalian.
  ///
  /// In de, this message translates to:
  /// **'Italienisch'**
  String get languageItalian;

  /// No description provided for @languagePortuguese.
  ///
  /// In de, this message translates to:
  /// **'Portugiesisch'**
  String get languagePortuguese;

  /// No description provided for @languageDutch.
  ///
  /// In de, this message translates to:
  /// **'Niederländisch'**
  String get languageDutch;

  /// No description provided for @languageRussian.
  ///
  /// In de, this message translates to:
  /// **'Russisch'**
  String get languageRussian;

  /// No description provided for @languagePolish.
  ///
  /// In de, this message translates to:
  /// **'Polnisch'**
  String get languagePolish;

  /// No description provided for @languageTurkish.
  ///
  /// In de, this message translates to:
  /// **'Türkisch'**
  String get languageTurkish;

  /// No description provided for @languageChinese.
  ///
  /// In de, this message translates to:
  /// **'Chinesisch'**
  String get languageChinese;

  /// No description provided for @languageJapanese.
  ///
  /// In de, this message translates to:
  /// **'Japanisch'**
  String get languageJapanese;

  /// No description provided for @languageDanish.
  ///
  /// In de, this message translates to:
  /// **'Dänisch'**
  String get languageDanish;

  /// No description provided for @languageCzech.
  ///
  /// In de, this message translates to:
  /// **'Tschechisch'**
  String get languageCzech;

  /// No description provided for @languageHungarian.
  ///
  /// In de, this message translates to:
  /// **'Ungarisch'**
  String get languageHungarian;

  /// No description provided for @languageKorean.
  ///
  /// In de, this message translates to:
  /// **'Koreanisch'**
  String get languageKorean;

  /// No description provided for @createBoxNavTitle.
  ///
  /// In de, this message translates to:
  /// **'Neue Box'**
  String get createBoxNavTitle;

  /// No description provided for @createBoxTitleLabel.
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get createBoxTitleLabel;

  /// No description provided for @createBoxTitleHint.
  ///
  /// In de, this message translates to:
  /// **'Name der Box'**
  String get createBoxTitleHint;

  /// No description provided for @createBoxDescriptionLabel.
  ///
  /// In de, this message translates to:
  /// **'Beschreibung'**
  String get createBoxDescriptionLabel;

  /// No description provided for @createBoxDescriptionHint.
  ///
  /// In de, this message translates to:
  /// **'Kurze optionale Beschreibung'**
  String get createBoxDescriptionHint;

  /// No description provided for @createBoxNameEmpty.
  ///
  /// In de, this message translates to:
  /// **'Der Name darf nicht leer sein.'**
  String get createBoxNameEmpty;

  /// No description provided for @createBoxSourceLanguageLabel.
  ///
  /// In de, this message translates to:
  /// **'Ausgangssprache - das kennst du bereits'**
  String get createBoxSourceLanguageLabel;

  /// No description provided for @createBoxTargetLanguageLabel.
  ///
  /// In de, this message translates to:
  /// **'Zielsprache - das lernst du'**
  String get createBoxTargetLanguageLabel;

  /// No description provided for @createBoxSourceLanguagePickerTitle.
  ///
  /// In de, this message translates to:
  /// **'Ausgangssprache wählen'**
  String get createBoxSourceLanguagePickerTitle;

  /// No description provided for @createBoxTargetLanguagePickerTitle.
  ///
  /// In de, this message translates to:
  /// **'Zielsprache wählen'**
  String get createBoxTargetLanguagePickerTitle;

  /// No description provided for @createBoxOnlineSync.
  ///
  /// In de, this message translates to:
  /// **'Online speichern'**
  String get createBoxOnlineSync;

  /// No description provided for @finish.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get finish;

  /// No description provided for @createGroupNavTitle.
  ///
  /// In de, this message translates to:
  /// **'Neue Gruppe'**
  String get createGroupNavTitle;

  /// No description provided for @createGroupTypeTitle.
  ///
  /// In de, this message translates to:
  /// **'Was für eine Gruppe soll erstellt werden?'**
  String get createGroupTypeTitle;

  /// No description provided for @createGroupTypeSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Wähle einen Typ für die neue Gruppe. Der Typ kann später nicht mehr geändert werden.'**
  String get createGroupTypeSubtitle;

  /// No description provided for @createGroupTitleHint.
  ///
  /// In de, this message translates to:
  /// **'Name der Gruppe'**
  String get createGroupTitleHint;

  /// No description provided for @groupTypeVocabularyTitle.
  ///
  /// In de, this message translates to:
  /// **'Vokabelgruppe'**
  String get groupTypeVocabularyTitle;

  /// No description provided for @groupTypeVocabularySubtitle.
  ///
  /// In de, this message translates to:
  /// **'Für das Vokabellernen einer Sprache mit zusätzlichen Funktionalitäten.'**
  String get groupTypeVocabularySubtitle;

  /// No description provided for @groupTypeFlashcardTitle.
  ///
  /// In de, this message translates to:
  /// **'Karteikartengruppe'**
  String get groupTypeFlashcardTitle;

  /// No description provided for @groupTypeFlashcardSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Für beliebige Frage-Antwort-Karten. Alle Grundfunktionalitäten an Bord.'**
  String get groupTypeFlashcardSubtitle;

  /// No description provided for @groupDetailDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Gruppe löschen'**
  String get groupDetailDeleteTitle;

  /// No description provided for @groupDetailDeleteMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du diese Gruppe wirklich löschen? Alle enthaltenen Boxen werden ebenfalls gelöscht.'**
  String get groupDetailDeleteMessage;

  /// No description provided for @languageSearchPlaceholder.
  ///
  /// In de, this message translates to:
  /// **'Suchen'**
  String get languageSearchPlaceholder;

  /// No description provided for @languageCustomOption.
  ///
  /// In de, this message translates to:
  /// **'Eigene...'**
  String get languageCustomOption;

  /// No description provided for @languageCustomTitle.
  ///
  /// In de, this message translates to:
  /// **'Eigene Sprache'**
  String get languageCustomTitle;

  /// No description provided for @languageCustomPlaceholder.
  ///
  /// In de, this message translates to:
  /// **'Sprache eingeben'**
  String get languageCustomPlaceholder;

  /// No description provided for @settingsUpgradeToPremium.
  ///
  /// In de, this message translates to:
  /// **'Zu Premium wechseln'**
  String get settingsUpgradeToPremium;

  /// No description provided for @subscriptionHeadline.
  ///
  /// In de, this message translates to:
  /// **'Unbegrenzt lernen'**
  String get subscriptionHeadline;

  /// No description provided for @subscriptionSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Synchronisierung von Vokabeln über alle Geräte hinweg und Nutzung der Ausspracheunterstützung.'**
  String get subscriptionSubtitle;

  /// No description provided for @subscriptionPlanYearly.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get subscriptionPlanYearly;

  /// No description provided for @subscriptionPlanMonthly.
  ///
  /// In de, this message translates to:
  /// **'Monat'**
  String get subscriptionPlanMonthly;

  /// No description provided for @subscriptionCta.
  ///
  /// In de, this message translates to:
  /// **'7 Tage kostenlos testen'**
  String get subscriptionCta;

  /// No description provided for @subscriptionFinePrint.
  ///
  /// In de, this message translates to:
  /// **'Danach {price} / {period}'**
  String subscriptionFinePrint(String price, String period);

  /// No description provided for @subscriptionAutoRenewNotice.
  ///
  /// In de, this message translates to:
  /// **'Das Abo verlängert sich automatisch, sofern es nicht mindestens 24 Stunden vor Ablauf des aktuellen Zeitraums gekündigt wird.'**
  String get subscriptionAutoRenewNotice;

  /// No description provided for @subscriptionRestore.
  ///
  /// In de, this message translates to:
  /// **'Wiederherstellen'**
  String get subscriptionRestore;

  /// No description provided for @subscriptionSuccessTitle.
  ///
  /// In de, this message translates to:
  /// **'Du hast jetzt Vocabulaire Premium.'**
  String get subscriptionSuccessTitle;

  /// No description provided for @errorSubscriptionProductsUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Die Abo-Produkte konnten nicht geladen werden. Bitte überprüfe deine Internetverbindung.'**
  String get errorSubscriptionProductsUnavailable;

  /// No description provided for @errorSubscriptionPurchaseFailed.
  ///
  /// In de, this message translates to:
  /// **'Der Kauf konnte nicht abgeschlossen werden. Bitte versuche es erneut.'**
  String get errorSubscriptionPurchaseFailed;

  /// No description provided for @errorSubscriptionVerificationFailed.
  ///
  /// In de, this message translates to:
  /// **'Der Kauf konnte nicht bestätigt werden. Bitte versuche es erneut oder wende dich an den Support.'**
  String get errorSubscriptionVerificationFailed;

  /// No description provided for @errorSubscriptionRestoreFailed.
  ///
  /// In de, this message translates to:
  /// **'Käufe konnten nicht wiederhergestellt werden. Bitte versuche es erneut.'**
  String get errorSubscriptionRestoreFailed;

  /// No description provided for @errorSubscriptionAlreadyLinked.
  ///
  /// In de, this message translates to:
  /// **'Dieses Abo ist bereits mit einem anderen Konto verknüpft ({email}). Lösche zunächst dieses Konto und stelle den Kauf danach erneut wieder her.'**
  String errorSubscriptionAlreadyLinked(String email);

  /// No description provided for @errorSubscriptionAlreadyLinkedUnknown.
  ///
  /// In de, this message translates to:
  /// **'Dieses Abo ist bereits mit einem anderen Konto verknüpft. Lösche zunächst dieses Konto und stelle den Kauf danach erneut wieder her.'**
  String get errorSubscriptionAlreadyLinkedUnknown;

  /// No description provided for @chooseBoxMoveTitle.
  ///
  /// In de, this message translates to:
  /// **'Vokabel „{word}“ verschieben'**
  String chooseBoxMoveTitle(String word);

  /// No description provided for @editVocabMove.
  ///
  /// In de, this message translates to:
  /// **'Vokabel verschieben'**
  String get editVocabMove;

  /// No description provided for @sentenceFinderDiscard.
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get sentenceFinderDiscard;

  /// No description provided for @sentenceFinderPlay.
  ///
  /// In de, this message translates to:
  /// **'Anhören'**
  String get sentenceFinderPlay;

  /// No description provided for @sentenceFinderEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Beispielsätze gefunden.'**
  String get sentenceFinderEmpty;

  /// No description provided for @sentenceFinderError.
  ///
  /// In de, this message translates to:
  /// **'Sätze konnten nicht geladen werden.'**
  String get sentenceFinderError;

  /// No description provided for @sentenceFinderRetry.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get sentenceFinderRetry;

  /// No description provided for @editVocabFindSentences.
  ///
  /// In de, this message translates to:
  /// **'Sätze generieren…'**
  String get editVocabFindSentences;

  /// No description provided for @sentenceSearchTitle.
  ///
  /// In de, this message translates to:
  /// **'Satzsuche'**
  String get sentenceSearchTitle;

  /// No description provided for @sentenceSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Gebe den Suchbegriff ein. Es wird empfohlen, Zusätze wie Artikel zu entfernen.'**
  String get sentenceSearchHint;

  /// No description provided for @sentenceSearchField.
  ///
  /// In de, this message translates to:
  /// **'Suchbegriff'**
  String get sentenceSearchField;

  /// No description provided for @sentenceSearchStart.
  ///
  /// In de, this message translates to:
  /// **'Sätze suchen'**
  String get sentenceSearchStart;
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
      <String>['de', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
