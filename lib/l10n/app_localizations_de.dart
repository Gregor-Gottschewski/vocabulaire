// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get tabVokabeln => 'Vokabeln';

  @override
  String get tabGroups => 'Gruppen';

  @override
  String get tabEinstellungen => 'Einstellungen';

  @override
  String get homeEmpty => 'Keine Boxen vorhanden.';

  @override
  String get addBox => 'Neue Box';

  @override
  String get groupsEmpty => 'Keine Gruppen vorhanden.';

  @override
  String get addGroup => 'Neue Gruppe';

  @override
  String get lockedGroupTitle => 'Diese Gruppe ist online gespeichert';

  @override
  String get lockedGroupMessage =>
      'Du bist kein Premium-Nutzer und hast daher aktuell keinen Zugriff auf diese Gruppe. Wähle eine der folgenden Optionen, um trotzdem auf deine Daten zuzugreifen.';

  @override
  String get lockedGroupUpgrade => 'Zu Premium wechseln';

  @override
  String get lockedGroupDownload => 'Herunterladen';

  @override
  String get lockedGroupDownloadConfirmTitle => 'Gruppe herunterladen';

  @override
  String get lockedGroupDownloadConfirmMessage =>
      'Die Gruppe wird auf diesem Gerät gespeichert und vom Server entfernt. Alle anderen mit deinem Konto verbundenen Geräte verlieren dadurch den Zugriff auf diese Gruppe.';

  @override
  String get back => 'Zurück';

  @override
  String overdueCardsCounter(int num) {
    return '$num fällig';
  }

  @override
  String groupTileBoxCount(int count) {
    return '$count Boxen';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsSectionUserExperience => 'Nutzererlebnis';

  @override
  String get settingsSectionPremiumFeatures => 'Premiumfunktionen';

  @override
  String get settingsSectionYourContent => 'Deine Inhalte';

  @override
  String get settingsChangeEmail => 'E-Mail-Adresse ändern';

  @override
  String get settingsChangePassword => 'Passwort ändern';

  @override
  String get settingsAccountDeletion => 'Konto löschen';

  @override
  String get settingsCardAnimations => 'Kartenanimationen';

  @override
  String get settingsListeningInReview => 'Hören im Lernmodus';

  @override
  String get settingsListeningAlways => 'Immer';

  @override
  String get settingsListeningSometimes => 'Manchmal';

  @override
  String get settingsListeningNever => 'Nie';

  @override
  String get settingsSyncStatus => 'Synchronisierungsstatus';

  @override
  String get settingsSyncStatusSynced => 'Aktuell';

  @override
  String get settingsSyncStatusSyncing => 'Wird synchronisiert…';

  @override
  String get settingsSyncStatusOffline => 'Offline';

  @override
  String get settingsLicenses => 'Lizenzen';

  @override
  String get licensesOpenSource => 'Open-Source-Lizenzen';

  @override
  String get tatoebaDescription =>
      'Vocabulaire nutzt Tatoeba, eine von der Community gepflegte Sammlung von Sätzen und Übersetzungen, um Beispielsätze für deine Vokabeln vorzuschlagen. Die Sätze und Audioaufnahmen stammen von den Mitwirkenden bei Tatoeba und unterliegen deren jeweiligen Lizenzen.';

  @override
  String get tatoebaTermsOfUse => 'Nutzungsbedingungen von Tatoeba';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsGithub => 'Vocabulaire auf GitHub';

  @override
  String get settingsPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get settingsManageSubscription => 'Abo verwalten';

  @override
  String get settingsExportAll => 'Backup erstellen';

  @override
  String get settingsVocabularyUsage => 'Vokabeln online';

  @override
  String settingsVocabularyUsageValue(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String get settingsAudioUsage => 'Audiospeicher online';

  @override
  String settingsAudioUsageValue(int percent) {
    return '$percent %';
  }

  @override
  String get editVocabNew => 'Neue Vokabel';

  @override
  String get editVocabEdit => 'Vokabel bearbeiten';

  @override
  String get editVocabFront => 'Front';

  @override
  String get editVocabFrontHint => 'Wort / Vorderseite';

  @override
  String get editVocabBack => 'Back';

  @override
  String get editVocabBackHint => 'Bedeutung / Rückseite';

  @override
  String get editVocabDescriptionLabel => 'Beschreibung / Beispiel';

  @override
  String get editVocabDescriptionHint =>
      'Optionales Beispiel oder Beschreibung';

  @override
  String get editVocabAudio => 'Audioaufnahme';

  @override
  String get editVocabNoPermission => 'Keine Berechtigung';

  @override
  String get editVocabMicPermission =>
      'Die App benötigt Zugriff auf das Mikrofon, um Audioaufnahmen zu ermöglichen. Bitte erteilen Sie die Berechtigung in den Einstellungen.';

  @override
  String get editVocabMissingInput => 'Fehlende Eingabe';

  @override
  String get editVocabMissingInputMessage =>
      'Bitte Vorder- und Rückseite ausfüllen.';

  @override
  String get editVocabExists => 'Vokabel existiert bereits';

  @override
  String get editVocabExistsMessage =>
      'Diese Vokabel existiert bereits in diesem Box. Soll die Vokabel trotzdem hinzugefügt werden?';

  @override
  String get editVocabAddAnyway => 'Trotzdem hinzufügen';

  @override
  String get editVocabSave => 'Speichern';

  @override
  String get editVocabStats => 'Statistiken';

  @override
  String get editVocabActionsSheetTitle => 'Weitere Bearbeitungsoptionen';

  @override
  String get editVocabForgot => 'Ich habe das vergessen';

  @override
  String get editVocabForgotMessage =>
      'Hiermit wird die Bewertung \'Nochmal\' angewertet. Das verändert die Stabilität und Schwierigkeit.';

  @override
  String get editVocabResetRating => 'Bewertung zurücksetzen';

  @override
  String get editVocabResetRatingMessage =>
      'Du bist im Begriff die Statistiken zurückzusetzen. Damit werden die Werte Stabilität und Schwierigkeit auf Standardwerte gesetzt. Die nächste Abfrage findet umgehend statt.';

  @override
  String editVocabDue(String dueDate) {
    return 'Nächste Abfrage: $dueDate';
  }

  @override
  String get editVocabOverdue => 'überfällig';

  @override
  String editVocabDifficulty(String difficulty) {
    return 'Komplexität: $difficulty von 10';
  }

  @override
  String editVocabStability(String stability) {
    return 'Stabilität: $stability';
  }

  @override
  String get editVocabConjugationSection => 'Konjugation';

  @override
  String get editVocabConjugationTempsHint => 'Tempus';

  @override
  String get editVocabConjugationFormsHint => 'Formen';

  @override
  String get editVocabConjugationAdd => '+ Konjugation hinzufügen';

  @override
  String reviewCard(int index, int total) {
    return '$index von $total';
  }

  @override
  String get reviewPlay => 'Anhören';

  @override
  String get reviewPlayToListen => 'Zum Anhören abspielen';

  @override
  String get reviewShowTranslation => 'Übersetzung anzeigen';

  @override
  String get reviewShowBack => 'Rückseite anzeigen';

  @override
  String get reviewAgain => 'Nochmal';

  @override
  String get reviewHard => 'Schwer';

  @override
  String get reviewGood => 'Gut';

  @override
  String get reviewEasy => 'Einfach';

  @override
  String get reviewSkip => 'Überspringen';

  @override
  String get reviewRevert => 'Rückgängig';

  @override
  String reviewExample(String example) {
    return 'Beispiel: $example';
  }

  @override
  String reviewSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vokabeln bewertet',
      one: '1 Vokabel bewertet',
    );
    return '$_temp0';
  }

  @override
  String get reviewSummaryNext => 'Nächste Sitzung?';

  @override
  String get reviewCancel => 'Abbrechen';

  @override
  String get reviewContinue => 'Weiter';

  @override
  String get reviewNothingLeft => 'Im Moment gibt es nichts mehr zu lernen.';

  @override
  String get boxDetailDescription => 'Beschreibung';

  @override
  String get boxTileNoDescription => 'Keine Beschreibung vorhanden';

  @override
  String get boxDetailFlipLanguages => 'Sprachen tauschen';

  @override
  String get boxDetailDueVocabs => 'Fällige Vokabeln abfragen';

  @override
  String get boxDetailMethod => 'Lernmethode';

  @override
  String get boxDetailDailyLimit => 'Tageslimit neuer Karten';

  @override
  String get boxDetailNewCardsPerDay => 'Neue Karten / Tag';

  @override
  String get boxDetailEditVocabs => 'Vokabeln bearbeiten';

  @override
  String get boxDetailStart => 'Starten';

  @override
  String get boxDetailDeleteTitle => 'Box löschen';

  @override
  String get boxDetailDeleteMessage =>
      'Möchtest du diese Box wirklich löschen?';

  @override
  String get boxDetailDelete => 'Löschen';

  @override
  String get boxDetailNotFound => 'Box nicht gefunden';

  @override
  String boxDetailSubline(int total, int due) {
    return '$total Vokabeln — $due jetzt fällig';
  }

  @override
  String boxDetailDailyLimitValue(int count) {
    return '$count Karten';
  }

  @override
  String get boxDetailActionsSheetTitle => 'Diese Box bearbeiten.';

  @override
  String get groupDetailActionsSheetTitle => 'Diese Gruppe bearbeiten.';

  @override
  String get editAction => 'Bearbeiten';

  @override
  String get export => 'Exportieren';

  @override
  String exportBoxTitle(String name) {
    return '$name exportieren';
  }

  @override
  String get exportProgressDialogTitle => 'Lernfortschritt exportieren?';

  @override
  String get exportProgressDialogMessage =>
      'Soll auch dein Lernfortschritt gespeichert werden?';

  @override
  String get groupDetailImportAction => 'Importieren';

  @override
  String get settingsImportBox => 'Box importieren';

  @override
  String get boxDetailDailyLimitOff => 'Aus';

  @override
  String get boxDetailDailyLimitEnable => 'Tageslimit aktivieren';

  @override
  String get vocabListTitle => 'Vokabeln';

  @override
  String get vocabListEmpty => 'Keine Vokabeln vorhanden.';

  @override
  String get vocabListSearchPlaceholder => 'Suchen';

  @override
  String get vocabListNoResults => 'Keine Vokabel gefunden.';

  @override
  String get vocabListClearSearch => 'Leeren';

  @override
  String get learningMethodAll => 'Alle';

  @override
  String get learningMethodHard => 'Nur schwierige';

  @override
  String get learningMethodNew => 'Nur neue';

  @override
  String get learningMethodUnstable => 'Nur Instabile';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonYes => 'Ja';

  @override
  String get commonNo => 'Nein';

  @override
  String get commonError => 'Fehler';

  @override
  String get commonNext => 'Weiter';

  @override
  String get errorExportDirectoryFailed =>
      'Exportverzeichnis konnte nicht erstellt werden';

  @override
  String get errorExportWriteFailed =>
      'Vokabeldaten konnten nicht gespeichert werden';

  @override
  String get errorExportAudioFailed =>
      'Audiodateien konnten nicht kopiert werden';

  @override
  String get errorExportArchiveFailed => 'Archiv konnte nicht erstellt werden';

  @override
  String get errorExportCacheFailed =>
      'Export-Cache konnte nicht geleert werden';

  @override
  String get errorExportBulkDirectoryFailed =>
      'Export konnte nicht vorbereitet werden';

  @override
  String get errorExportBulkArchiveFailed =>
      'Boxen konnten nicht für den Export verpackt werden';

  @override
  String get errorImportMissingStoreFile =>
      'Ungültiges Dateiformat: store.json fehlt im Archiv';

  @override
  String get errorImportInvalidFormat =>
      'Ungültiges Dateiformat: JSON-Objekt erwartet';

  @override
  String get errorImportGroupMismatch =>
      'Diese Box passt nicht zur Gruppe: Typ oder Sprache stimmen nicht überein';

  @override
  String get errorImportFailed => 'Die Box konnte nicht importiert werden.';

  @override
  String errorDuplicateBoxName(String name) {
    return 'Eine Box mit dem Namen \"$name\" existiert bereits';
  }

  @override
  String errorDuplicateGroupName(String name) {
    return 'Eine Gruppe mit dem Namen \"$name\" existiert bereits. Bitte wähle einen anderen Namen.';
  }

  @override
  String get errorNetworkUnavailable =>
      'Keine Internetverbindung. Bitte prüfe deine Verbindung und versuche es erneut.';

  @override
  String get errorMoveGroupOfflineFailed =>
      'Gruppe konnte nicht ausgelagert werden';

  @override
  String get errorMoveGroupOnlineFailed =>
      'Gruppe konnte nicht online gestellt werden';

  @override
  String get errorAddVocabularyFailed =>
      'Vokabel konnte nicht gespeichert werden';

  @override
  String get errorVocabularyLimitReached =>
      'Vokabel-Limit für Online-Boxen erreicht. Lagere eine Box aus, um Platz für neue Online-Vokabeln zu schaffen.';

  @override
  String get errorGroupLimitReached => 'Limit von 1000 Gruppen erreicht.';

  @override
  String get errorBoxLimitPerGroupReached =>
      'Limit von 800 Boxen pro Gruppe erreicht.';

  @override
  String get errorAudioDownloadFailed =>
      'Eine Audioaufnahme konnte nicht heruntergeladen werden. Es wurde nichts verschoben. Bitte prüfe deine Verbindung und versuche es erneut.';

  @override
  String get errorAudioStorageLimitReached =>
      'Audio-Speicherlimit erreicht. Lagere eine Box aus, um Speicherplatz freizugeben.';

  @override
  String get editVocabGenerateAudio => 'Generieren';

  @override
  String get editVocabOverwriteAudioTitle => 'Aufnahme überschreiben?';

  @override
  String get editVocabOverwriteAudioMessage =>
      'Für diese Karte existiert bereits eine Audioaufnahme. Soll sie durch eine neue Audio ersetzt werden?';

  @override
  String get editVocabOverwriteAudioConfirm => 'Überschreiben';

  @override
  String editVocabTtsTooLongHint(Object len) {
    return 'Sprachausgabe ist nur bis 65 Zeichen verfügbar. Deine Eingabe hat $len Zeichen.';
  }

  @override
  String get editVocabUnsavedChangesTitle =>
      'Sollen deine Änderungen gespeichert werden?';

  @override
  String get editVocabUnsavedChangesSaveAndLeave => 'Speichern und verlassen';

  @override
  String get editVocabUnsavedChangesDiscard => 'Eingaben verwerfen';

  @override
  String get editVocabDeleteTitle => 'Vokabel löschen';

  @override
  String get editVocabDeleteMessage =>
      'Möchtest du diese Vokabel wirklich löschen?';

  @override
  String get editVocabDeleteConfirm => 'Löschen';

  @override
  String get errorTtsEmptyText =>
      'Die Rückseite darf nicht leer sein, um eine Aussprache zu generieren.';

  @override
  String get errorTtsTextTooLong =>
      'Der Text für die Sprachausgabe darf maximal 65 Zeichen lang sein.';

  @override
  String get errorTtsRateLimitExceeded =>
      'Tageslimit für Sprachausgabe-Generierungen erreicht.';

  @override
  String get errorTtsNotAuthenticated =>
      'Anmeldung fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get errorTtsUnknownError =>
      'Die Sprachausgabe konnte nicht generiert werden. Bitte überprüfe deine Internetverbindung.';

  @override
  String get loginTitle => 'Anmelden';

  @override
  String get loginSubtitle =>
      'Deine Eintrittskarte in die Welt der Vokabeln. Melde dich an oder erstelle ein neues Konto.';

  @override
  String get registerTitle => 'Neu hier?';

  @override
  String get loginEmailLabel => 'E-Mail';

  @override
  String get loginPasswordLabel => 'Passwort';

  @override
  String get loginRepeatPasswordLabel => 'Passwort wiederholen';

  @override
  String get loginSubmitButton => 'Anmelden';

  @override
  String get registerSubmitButton => 'Konto erstellen';

  @override
  String get loginSwitchToRegister => 'Noch kein Konto? Registrieren';

  @override
  String get loginSwitchToLogin => 'Schon registriert? Anmelden';

  @override
  String get loginForgotPassword => 'Passwort vergessen?';

  @override
  String get resetPasswordTitle => 'Passwort zurücksetzen';

  @override
  String get resetPasswordSubtitle =>
      'Du erhältst einen Link, um ein neues Passwort setzen zu können.';

  @override
  String get resetPasswordEmailLabel => 'E-Mail';

  @override
  String get resetPasswordSubmitButton => 'Zurücksetzen';

  @override
  String get resetPasswordSuccessMessage =>
      'Falls ein Konto mit dieser E-Mail-Adresse existiert, wurde eine Mail zum Zurücksetzen des Passworts verschickt.';

  @override
  String get settingsSignOut => 'Abmelden';

  @override
  String get settingsSignOutConfirmTitle =>
      'Möchtest Du Dich wirklich abmelden?';

  @override
  String get verifyEmailTitle => 'E-Mail bestätigen';

  @override
  String verifyEmailSubtitle(String email) {
    return 'Wir haben eine Bestätigungsmail an $email gesendet. Bitte bestätige deine E-Mail-Adresse, um Vocabulaire nutzen zu können. Prüfe auch deinen Spam-Ordner.';
  }

  @override
  String get verifyEmailResend => 'E-Mail erneut senden';

  @override
  String verifyEmailResendCountdown(int seconds) {
    return 'E-Mail erneut senden ($seconds)';
  }

  @override
  String get verifyEmailResendSuccessTitle => 'E-Mail gesendet';

  @override
  String get verifyEmailResendSuccessMessage =>
      'Wir haben dir eine neue Bestätigungsmail geschickt.';

  @override
  String get changeEmailTitle => 'E-Mail-Adresse ändern';

  @override
  String changeEmailSubtitle(String email) {
    return 'Deine aktuelle E-Mail-Adresse lautet $email. Gib deine neue E-Mail-Adresse und dein aktuelles Passwort ein, um die Änderung zu bestätigen.';
  }

  @override
  String get changeEmailNewEmailLabel => 'Neue E-Mail-Adresse';

  @override
  String get changeEmailPasswordLabel => 'Aktuelles Passwort';

  @override
  String get changeEmailSubmitButton => 'E-Mail-Adresse ändern';

  @override
  String get changeEmailSuccessTitle => 'Bestätigungsmail gesendet';

  @override
  String get changeEmailSuccessMessage =>
      'Wir haben einen Bestätigungslink an deine neue E-Mail-Adresse gesendet. Deine E-Mail-Adresse ändert sich erst, wenn du darauf klickst.';

  @override
  String get changePasswordTitle => 'Passwort ändern';

  @override
  String get changePasswordSubtitle =>
      'Gib dein aktuelles Passwort und ein neues Passwort ein, um die Änderung zu bestätigen.';

  @override
  String get changePasswordCurrentPasswordLabel => 'Aktuelles Passwort';

  @override
  String get changePasswordNewPasswordLabel => 'Neues Passwort';

  @override
  String get changePasswordConfirmPasswordLabel => 'Neues Passwort bestätigen';

  @override
  String get changePasswordSubmitButton => 'Passwort ändern';

  @override
  String get changePasswordSuccessTitle => 'Passwort geändert';

  @override
  String get changePasswordSuccessMessage =>
      'Dein Passwort wurde erfolgreich geändert.';

  @override
  String get deleteAccountTitle => 'Konto löschen';

  @override
  String get deleteAccountSubtitle =>
      'Gib dein aktuelles Passwort ein, um die endgültige Löschung deines Kontos zu bestätigen. Alle Vokabeln, Boxen, Gruppen und Audioaufnahmen werden unwiderruflich gelöscht.';

  @override
  String get deleteAccountPasswordLabel => 'Aktuelles Passwort';

  @override
  String get deleteAccountSubmitButton => 'Konto löschen';

  @override
  String get deleteAccountConfirmTitle => 'Konto endgültig löschen?';

  @override
  String get deleteAccountConfirmMessage =>
      'Diese Aktion kann nicht rückgängig gemacht werden. Alle deine Daten werden unwiderruflich gelöscht.';

  @override
  String get deleteAccountConfirmButton => 'Endgültig löschen';

  @override
  String get errorAuthInvalidEmail =>
      'Deine E-Mail-Adresse scheint nicht korrekt zu sein.';

  @override
  String get errorAuthUserDisabled =>
      'Dein Konto wurde deaktiviert. Bitte kontaktiere unseren Support.';

  @override
  String get errorAuthUserNotFound =>
      'Die eingegebene E-Mail-Adresse oder das Passwort ist falsch.';

  @override
  String get errorAuthWrongPassword =>
      'Die eingegebene E-Mail-Adresse oder das Passwort ist falsch.';

  @override
  String get errorAuthEmailAlreadyInUse =>
      'Du hast bereits ein Konto mit dieser E-Mail-Adresse. Du wirst auf die Anmeldeseite weitergeleitet.';

  @override
  String get errorAuthWeakPassword =>
      'Das Passwort muss mindestens 8 Zeichen lang sein und mindestens einen Großbuchstaben, einen Kleinbuchstaben, eine Zahl und ein Sonderzeichen enthalten.';

  @override
  String errorAuthWeakPasswordDetailed(String requirements) {
    return 'Dein Passwort muss noch folgende Anforderungen erfüllen: $requirements.';
  }

  @override
  String get errorAuthPasswordsDoNotMatch =>
      'Die Passwörter stimmen nicht überein.';

  @override
  String passwordRequirementMinLength(int length) {
    return 'mindestens $length Zeichen';
  }

  @override
  String passwordRequirementMaxLength(int length) {
    return 'höchstens $length Zeichen';
  }

  @override
  String get passwordRequirementLowercase => 'einen Kleinbuchstaben';

  @override
  String get passwordRequirementUppercase => 'einen Großbuchstaben';

  @override
  String get passwordRequirementDigit => 'eine Zahl';

  @override
  String get passwordRequirementSymbol => 'ein Sonderzeichen';

  @override
  String get errorAuthNetworkFailed =>
      'Keine Internetverbindung. Bitte versuche es erneut.';

  @override
  String get errorAuthTooManyRequests =>
      'Du hast es zu oft versucht. Bitte versuche es später erneut.';

  @override
  String get errorAuthUnknownError =>
      'Anmeldung fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get language => 'Sprache';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageEnglish => 'Englisch';

  @override
  String get languageFrench => 'Französisch';

  @override
  String get languageSpanish => 'Spanisch';

  @override
  String get languageItalian => 'Italienisch';

  @override
  String get languagePortuguese => 'Portugiesisch';

  @override
  String get languageDutch => 'Niederländisch';

  @override
  String get languageRussian => 'Russisch';

  @override
  String get languagePolish => 'Polnisch';

  @override
  String get languageTurkish => 'Türkisch';

  @override
  String get languageChinese => 'Chinesisch';

  @override
  String get languageJapanese => 'Japanisch';

  @override
  String get languageDanish => 'Dänisch';

  @override
  String get languageCzech => 'Tschechisch';

  @override
  String get languageHungarian => 'Ungarisch';

  @override
  String get languageKorean => 'Koreanisch';

  @override
  String get createBoxNavTitle => 'Neue Box';

  @override
  String get createBoxTitleLabel => 'Titel';

  @override
  String get createBoxTitleHint => 'Name der Box';

  @override
  String get createBoxDescriptionLabel => 'Beschreibung';

  @override
  String get createBoxDescriptionHint => 'Kurze optionale Beschreibung';

  @override
  String get createBoxNameEmpty => 'Der Name darf nicht leer sein.';

  @override
  String get createBoxSourceLanguageLabel =>
      'Ausgangssprache - das kennst du bereits';

  @override
  String get createBoxTargetLanguageLabel => 'Zielsprache - das lernst du';

  @override
  String get createBoxSourceLanguagePickerTitle => 'Ausgangssprache wählen';

  @override
  String get createBoxTargetLanguagePickerTitle => 'Zielsprache wählen';

  @override
  String get createBoxOnlineSync => 'Online speichern';

  @override
  String get finish => 'Fertig';

  @override
  String get createGroupNavTitle => 'Neue Gruppe';

  @override
  String get createGroupTypeTitle =>
      'Was für eine Gruppe soll erstellt werden?';

  @override
  String get createGroupTypeSubtitle =>
      'Wähle einen Typ für die neue Gruppe. Der Typ kann später nicht mehr geändert werden.';

  @override
  String get createGroupTitleHint => 'Name der Gruppe';

  @override
  String get groupTypeVocabularyTitle => 'Vokabelgruppe';

  @override
  String get groupTypeVocabularySubtitle =>
      'Für das Vokabellernen einer Sprache mit zusätzlichen Funktionalitäten.';

  @override
  String get groupTypeFlashcardTitle => 'Karteikartengruppe';

  @override
  String get groupTypeFlashcardSubtitle =>
      'Für beliebige Frage-Antwort-Karten. Alle Grundfunktionalitäten an Bord.';

  @override
  String get groupDetailDeleteTitle => 'Gruppe löschen';

  @override
  String get groupDetailDeleteMessage =>
      'Möchtest du diese Gruppe wirklich löschen? Alle enthaltenen Boxen werden ebenfalls gelöscht.';

  @override
  String get languageSearchPlaceholder => 'Suchen';

  @override
  String get languageCustomOption => 'Eigene...';

  @override
  String get languageCustomTitle => 'Eigene Sprache';

  @override
  String get languageCustomPlaceholder => 'Sprache eingeben';

  @override
  String get settingsUpgradeToPremium => 'Zu Premium wechseln';

  @override
  String get subscriptionHeadline => 'Unbegrenzt lernen';

  @override
  String get subscriptionSubtitle =>
      'Synchronisierung von Vokabeln über alle Geräte hinweg und Nutzung der Ausspracheunterstützung.';

  @override
  String get subscriptionPlanYearly => 'Jahr';

  @override
  String get subscriptionPlanMonthly => 'Monat';

  @override
  String get subscriptionCta => '7 Tage kostenlos testen';

  @override
  String subscriptionFinePrint(String price, String period) {
    return 'Danach $price / $period';
  }

  @override
  String get subscriptionAutoRenewNotice =>
      'Das Abo verlängert sich automatisch, sofern es nicht mindestens 24 Stunden vor Ablauf des aktuellen Zeitraums gekündigt wird.';

  @override
  String get subscriptionRestore => 'Wiederherstellen';

  @override
  String get subscriptionSuccessTitle => 'Du hast jetzt Vocabulaire Premium.';

  @override
  String get errorSubscriptionProductsUnavailable =>
      'Die Abo-Produkte konnten nicht geladen werden. Bitte überprüfe deine Internetverbindung.';

  @override
  String get errorSubscriptionPurchaseFailed =>
      'Der Kauf konnte nicht abgeschlossen werden. Bitte versuche es erneut.';

  @override
  String get errorSubscriptionVerificationFailed =>
      'Der Kauf konnte nicht bestätigt werden. Bitte versuche es erneut oder wende dich an den Support.';

  @override
  String get errorSubscriptionRestoreFailed =>
      'Käufe konnten nicht wiederhergestellt werden. Bitte versuche es erneut.';

  @override
  String errorSubscriptionAlreadyLinked(String email) {
    return 'Dieses Abo ist bereits mit einem anderen Konto verknüpft ($email). Lösche zunächst dieses Konto und stelle den Kauf danach erneut wieder her.';
  }

  @override
  String get errorSubscriptionAlreadyLinkedUnknown =>
      'Dieses Abo ist bereits mit einem anderen Konto verknüpft. Lösche zunächst dieses Konto und stelle den Kauf danach erneut wieder her.';

  @override
  String chooseBoxMoveTitle(String word) {
    return 'Vokabel „$word“ verschieben';
  }

  @override
  String get editVocabMove => 'Vokabel verschieben';

  @override
  String get sentenceFinderDiscard => 'Verwerfen';

  @override
  String get sentenceFinderPlay => 'Anhören';

  @override
  String get sentenceFinderEmpty => 'Keine Beispielsätze gefunden.';

  @override
  String get sentenceFinderError => 'Sätze konnten nicht geladen werden.';

  @override
  String get sentenceFinderRetry => 'Erneut versuchen';

  @override
  String get editVocabFindSentences => 'Sätze generieren…';

  @override
  String get sentenceSearchTitle => 'Satzsuche';

  @override
  String get sentenceSearchHint =>
      'Gebe den Suchbegriff ein. Es wird empfohlen, Zusätze wie Artikel zu entfernen.';

  @override
  String get sentenceSearchField => 'Suchbegriff';

  @override
  String get sentenceSearchStart => 'Sätze suchen';
}
