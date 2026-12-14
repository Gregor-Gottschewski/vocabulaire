// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabVokabeln => 'Vocabulary';

  @override
  String get tabGroups => 'Groups';

  @override
  String get tabEinstellungen => 'Settings';

  @override
  String get homeEmpty => 'No boxes yet.';

  @override
  String get addBox => 'Add Box';

  @override
  String get groupsEmpty => 'No groups yet.';

  @override
  String get addGroup => 'Add Group';

  @override
  String get lockedGroupTitle => 'This group is stored online';

  @override
  String get lockedGroupMessage =>
      'You are not a premium user, so you cannot access this group right now. Choose one of the following options to still gain access to your data.';

  @override
  String get lockedGroupUpgrade => 'Upgrade to premium';

  @override
  String get lockedGroupDownload => 'Download';

  @override
  String get lockedGroupDownloadConfirmTitle => 'Download group';

  @override
  String get lockedGroupDownloadConfirmMessage =>
      'The group will be saved on this device and removed from the server. All other devices connected to your account will lose access to it.';

  @override
  String get back => 'Back';

  @override
  String overdueCardsCounter(int num) {
    return '$num overdue';
  }

  @override
  String groupTileBoxCount(int count) {
    return '$count boxes';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionUserExperience => 'User experience';

  @override
  String get settingsSectionPremiumFeatures => 'Premium features';

  @override
  String get settingsSectionYourContent => 'Your content';

  @override
  String get settingsChangeEmail => 'Change email';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsAccountDeletion => 'Delete account';

  @override
  String get settingsCardAnimations => 'Card animations';

  @override
  String get settingsListeningInReview => 'Listening in review';

  @override
  String get settingsListeningAlways => 'Always';

  @override
  String get settingsListeningSometimes => 'Sometimes';

  @override
  String get settingsListeningNever => 'Never';

  @override
  String get settingsSyncStatus => 'Synchronization Status';

  @override
  String get settingsSyncStatusSynced => 'Up to date';

  @override
  String get settingsSyncStatusSyncing => 'Syncing…';

  @override
  String get settingsSyncStatusOffline => 'Offline';

  @override
  String get settingsLicenses => 'Licenses';

  @override
  String get licensesOpenSource => 'Open Source licenses';

  @override
  String get tatoebaDescription =>
      'Vocabulaire uses Tatoeba, a community-maintained collection of sentences and translations, to suggest example sentences for your vocabulary. The sentences and audio recordings are provided by Tatoeba contributors and are subject to their respective licenses.';

  @override
  String get tatoebaTermsOfUse => 'Tatoeba Terms of Use';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsGithub => 'Vocabulaire on GitHub';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsManageSubscription => 'Manage subscription';

  @override
  String get settingsExportAll => 'Create backup';

  @override
  String get settingsVocabularyUsage => 'Online vocabulary';

  @override
  String settingsVocabularyUsageValue(int count, int limit) {
    return '$count/$limit';
  }

  @override
  String get settingsAudioUsage => 'Online audio storage';

  @override
  String settingsAudioUsageValue(int percent) {
    return '$percent%';
  }

  @override
  String get editVocabNew => 'New vocabulary';

  @override
  String get editVocabEdit => 'Edit vocabulary';

  @override
  String get editVocabFront => 'Front';

  @override
  String get editVocabFrontHint => 'Word / Front side';

  @override
  String get editVocabBack => 'Back';

  @override
  String get editVocabBackHint => 'Meaning / Back side';

  @override
  String get editVocabDescriptionLabel => 'Description / Example';

  @override
  String get editVocabDescriptionHint => 'Optional example or description';

  @override
  String get editVocabAudio => 'Audio recording';

  @override
  String get editVocabNoPermission => 'No permission';

  @override
  String get editVocabMicPermission =>
      'The app needs access to the microphone to enable audio recordings. Please grant permission in Settings.';

  @override
  String get editVocabMissingInput => 'Missing input';

  @override
  String get editVocabMissingInputMessage =>
      'Please fill in front and back side.';

  @override
  String get editVocabExists => 'Vocabulary already exists';

  @override
  String get editVocabExistsMessage =>
      'This vocabulary already exists in this box. Add it anyway?';

  @override
  String get editVocabAddAnyway => 'Add anyway';

  @override
  String get editVocabSave => 'Save';

  @override
  String get editVocabStats => 'Statistics';

  @override
  String get editVocabActionsSheetTitle => 'More editing options';

  @override
  String get editVocabForgot => 'I forgot this';

  @override
  String get editVocabForgotMessage =>
      'This applies the \'Again\' rating. This changes the stability and difficulty.';

  @override
  String get editVocabResetRating => 'Reset rating';

  @override
  String get editVocabResetRatingMessage =>
      'You are about to reset the statistics. This will reset the stability and difficulty values to their defaults. The next review will happen immediately.';

  @override
  String editVocabDue(String dueDate) {
    return 'Next review: $dueDate';
  }

  @override
  String get editVocabOverdue => 'overdue';

  @override
  String editVocabDifficulty(String difficulty) {
    return 'Difficulty: $difficulty of 10';
  }

  @override
  String editVocabStability(String stability) {
    return 'Stability: $stability';
  }

  @override
  String get editVocabConjugationSection => 'Conjugation';

  @override
  String get editVocabConjugationTempsHint => 'Tense';

  @override
  String get editVocabConjugationFormsHint => 'Forms';

  @override
  String get editVocabConjugationAdd => '+ Add conjugation';

  @override
  String reviewCard(int index, int total) {
    return '$index of $total';
  }

  @override
  String get reviewPlay => 'Listen';

  @override
  String get reviewPlayToListen => 'Play to listen';

  @override
  String get reviewShowTranslation => 'Show translation';

  @override
  String get reviewShowBack => 'Show back';

  @override
  String get reviewAgain => 'Again';

  @override
  String get reviewHard => 'Hard';

  @override
  String get reviewGood => 'Good';

  @override
  String get reviewEasy => 'Easy';

  @override
  String get reviewSkip => 'Skip';

  @override
  String get reviewRevert => 'Revert';

  @override
  String reviewExample(String example) {
    return 'Example: $example';
  }

  @override
  String reviewSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vocabularies rated',
      one: '1 vocabulary rated',
    );
    return '$_temp0';
  }

  @override
  String get reviewSummaryNext => 'Next session?';

  @override
  String get reviewCancel => 'Cancel';

  @override
  String get reviewContinue => 'Continue';

  @override
  String get reviewNothingLeft => 'There is nothing left to learn for now.';

  @override
  String get boxDetailDescription => 'Description';

  @override
  String get boxTileNoDescription => 'No description available';

  @override
  String get boxDetailFlipLanguages => 'Flip languages';

  @override
  String get boxDetailDueVocabs => 'Query due vocabulary';

  @override
  String get boxDetailMethod => 'Learning method';

  @override
  String get boxDetailDailyLimit => 'New cards daily limit';

  @override
  String get boxDetailNewCardsPerDay => 'New cards / day';

  @override
  String get boxDetailEditVocabs => 'View vocabulary list';

  @override
  String get boxDetailStart => 'Start';

  @override
  String get boxDetailDeleteTitle => 'Delete box';

  @override
  String get boxDetailDeleteMessage =>
      'Are you sure you want to delete this box?';

  @override
  String get boxDetailDelete => 'Delete';

  @override
  String get boxDetailNotFound => 'Box not found';

  @override
  String boxDetailSubline(int total, int due) {
    return '$total words — $due due now';
  }

  @override
  String boxDetailDailyLimitValue(int count) {
    return '$count cards';
  }

  @override
  String get boxDetailActionsSheetTitle => 'Edit this box.';

  @override
  String get groupDetailActionsSheetTitle => 'Edit this group.';

  @override
  String get editAction => 'Edit';

  @override
  String get export => 'Export';

  @override
  String exportBoxTitle(String name) {
    return 'Export $name';
  }

  @override
  String get exportProgressDialogTitle => 'Export learning progress?';

  @override
  String get exportProgressDialogMessage =>
      'Do you also want to save your learning progress?';

  @override
  String get groupDetailImportAction => 'Import';

  @override
  String get settingsImportBox => 'Import box';

  @override
  String get boxDetailDailyLimitOff => 'Off';

  @override
  String get boxDetailDailyLimitEnable => 'Enable daily limit';

  @override
  String get vocabListTitle => 'Vocabulary';

  @override
  String get vocabListEmpty => 'No vocabulary yet.';

  @override
  String get vocabListSearchPlaceholder => 'Search';

  @override
  String get vocabListNoResults => 'No matching vocabulary found.';

  @override
  String get vocabListClearSearch => 'Clear';

  @override
  String get learningMethodAll => 'All';

  @override
  String get learningMethodHard => 'Difficult only';

  @override
  String get learningMethodNew => 'New only';

  @override
  String get learningMethodUnstable => 'Unstable only';

  @override
  String get commonOk => 'OK';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonError => 'Error';

  @override
  String get commonNext => 'Next';

  @override
  String get errorExportDirectoryFailed =>
      'Export directory could not be created';

  @override
  String get errorExportWriteFailed => 'Vocabulary data could not be saved';

  @override
  String get errorExportAudioFailed => 'Audio files could not be copied';

  @override
  String get errorExportArchiveFailed => 'Archive could not be created';

  @override
  String get errorExportCacheFailed => 'Export cache could not be cleared';

  @override
  String get errorExportBulkDirectoryFailed => 'Export could not be prepared';

  @override
  String get errorExportBulkArchiveFailed =>
      'Boxes could not be packaged for export';

  @override
  String get errorImportMissingStoreFile =>
      'Invalid file format: store.json not found in archive';

  @override
  String get errorImportInvalidFormat =>
      'Invalid file format: expected a JSON object';

  @override
  String get errorImportGroupMismatch =>
      'This box doesn\'t match the group: type or language differ';

  @override
  String get errorImportFailed => 'The box could not be imported.';

  @override
  String errorDuplicateBoxName(String name) {
    return 'A box named \"$name\" already exists';
  }

  @override
  String errorDuplicateGroupName(String name) {
    return 'A group named \"$name\" already exists. Please choose a different name.';
  }

  @override
  String get errorNetworkUnavailable =>
      'No internet connection. Please check your connection and try again.';

  @override
  String get errorMoveGroupOfflineFailed => 'Group could not be moved offline';

  @override
  String get errorMoveGroupOnlineFailed => 'Group could not be moved online';

  @override
  String get errorAddVocabularyFailed => 'Vocabulary could not be saved';

  @override
  String get errorVocabularyLimitReached =>
      'Online-vocabulary limit reached. Move a box offline to make room for new online vocabulary.';

  @override
  String get errorGroupLimitReached => 'Limit of 1000 groups reached.';

  @override
  String get errorBoxLimitPerGroupReached =>
      'Limit of 800 boxes per group reached.';

  @override
  String get errorAudioDownloadFailed =>
      'An audio recording could not be downloaded. Nothing was moved. Please check your connection and try again.';

  @override
  String get errorAudioStorageLimitReached =>
      'Audio storage limit reached. Move a box offline to free up storage space.';

  @override
  String get editVocabGenerateAudio => 'Generate';

  @override
  String get editVocabOverwriteAudioTitle => 'Overwrite recording?';

  @override
  String get editVocabOverwriteAudioMessage =>
      'This card already has an audio recording. Replace it with a new audio recording?';

  @override
  String get editVocabOverwriteAudioConfirm => 'Overwrite';

  @override
  String editVocabTtsTooLongHint(Object len) {
    return 'Pronunciation is only available up to 65 characters. Your input has $len characters.';
  }

  @override
  String get editVocabUnsavedChangesTitle =>
      'Do you want to save your changes?';

  @override
  String get editVocabUnsavedChangesSaveAndLeave => 'Save and leave';

  @override
  String get editVocabUnsavedChangesDiscard => 'Discard changes';

  @override
  String get editVocabDeleteTitle => 'Delete vocabulary';

  @override
  String get editVocabDeleteMessage =>
      'Are you sure you want to delete this vocabulary?';

  @override
  String get editVocabDeleteConfirm => 'Delete';

  @override
  String get errorTtsEmptyText =>
      'The back side must not be empty to generate a pronunciation.';

  @override
  String get errorTtsTextTooLong =>
      'The text must not be longer than 65 characters.';

  @override
  String get errorTtsRateLimitExceeded =>
      'Daily limit for speech generations reached.';

  @override
  String get errorTtsNotAuthenticated => 'Sign-in failed. Please try again.';

  @override
  String get errorTtsUnknownError =>
      'The pronunciation could not be generated. Please check your internet connection.';

  @override
  String get loginTitle => 'Welcome';

  @override
  String get loginSubtitle =>
      'Your gateway to the world of vocabulary. Sign in or create a new account.';

  @override
  String get registerTitle => 'You\'re new here?';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginRepeatPasswordLabel => 'Repeat password';

  @override
  String get loginSubmitButton => 'Sign in';

  @override
  String get registerSubmitButton => 'Create account';

  @override
  String get loginSwitchToRegister => 'No account yet? Sign up';

  @override
  String get loginSwitchToLogin => 'Already have an account? Sign in';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get resetPasswordSubtitle =>
      'You\'ll receive a link to set a new password.';

  @override
  String get resetPasswordEmailLabel => 'Email';

  @override
  String get resetPasswordSubmitButton => 'Reset';

  @override
  String get resetPasswordSuccessMessage =>
      'If an account exists for this email address, a password reset link has been sent.';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutConfirmTitle =>
      'Are you sure you want to sign out?';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String verifyEmailSubtitle(String email) {
    return 'We\'ve sent a verification email to $email. Please verify your email address to use Vocabulaire. Also check your junk folder.';
  }

  @override
  String get verifyEmailResend => 'Resend email';

  @override
  String verifyEmailResendCountdown(int seconds) {
    return 'Resend email ($seconds)';
  }

  @override
  String get verifyEmailResendSuccessTitle => 'Email sent';

  @override
  String get verifyEmailResendSuccessMessage =>
      'We\'ve sent you a new verification email.';

  @override
  String get changeEmailTitle => 'Change email';

  @override
  String changeEmailSubtitle(String email) {
    return 'Your current email address is $email. Enter your new email address and current password to confirm the change.';
  }

  @override
  String get changeEmailNewEmailLabel => 'New email';

  @override
  String get changeEmailPasswordLabel => 'Current password';

  @override
  String get changeEmailSubmitButton => 'Change email';

  @override
  String get changeEmailSuccessTitle => 'Verification email sent';

  @override
  String get changeEmailSuccessMessage =>
      'We\'ve sent a confirmation link to your new email address. Your email won\'t change until you click it.';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordSubtitle =>
      'Enter your current password and a new password to confirm the change.';

  @override
  String get changePasswordCurrentPasswordLabel => 'Current password';

  @override
  String get changePasswordNewPasswordLabel => 'New password';

  @override
  String get changePasswordConfirmPasswordLabel => 'Confirm new password';

  @override
  String get changePasswordSubmitButton => 'Change password';

  @override
  String get changePasswordSuccessTitle => 'Password changed';

  @override
  String get changePasswordSuccessMessage =>
      'Your password has been changed successfully.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountSubtitle =>
      'Enter your current password to confirm the permanent deletion of your account. All vocabulary, boxes, groups, and audio recordings will be irrevocably deleted.';

  @override
  String get deleteAccountPasswordLabel => 'Current password';

  @override
  String get deleteAccountSubmitButton => 'Delete account';

  @override
  String get deleteAccountConfirmTitle => 'Permanently delete account?';

  @override
  String get deleteAccountConfirmMessage =>
      'This action cannot be undone. All of your data will be irrevocably deleted.';

  @override
  String get deleteAccountConfirmButton => 'Delete permanently';

  @override
  String get errorAuthInvalidEmail =>
      'Your email address seems to be incorrect.';

  @override
  String get errorAuthUserDisabled =>
      'Your account has been disabled. Please contact our support.';

  @override
  String get errorAuthUserNotFound =>
      'The entered email or password is incorrect.';

  @override
  String get errorAuthWrongPassword =>
      'The entered email or password is incorrect.';

  @override
  String get errorAuthEmailAlreadyInUse =>
      'You already have an account with this email address. You will be redirected to the login page.';

  @override
  String get errorAuthWeakPassword =>
      'The password must be at least 8 characters long and must contain at least one capital letter, lowercase letter, number and special character.';

  @override
  String errorAuthWeakPasswordDetailed(String requirements) {
    return 'Your password still needs to meet these requirements: $requirements.';
  }

  @override
  String get errorAuthPasswordsDoNotMatch => 'The passwords do not match.';

  @override
  String passwordRequirementMinLength(int length) {
    return 'at least $length characters';
  }

  @override
  String passwordRequirementMaxLength(int length) {
    return 'at most $length characters';
  }

  @override
  String get passwordRequirementLowercase => 'a lowercase letter';

  @override
  String get passwordRequirementUppercase => 'an uppercase letter';

  @override
  String get passwordRequirementDigit => 'a number';

  @override
  String get passwordRequirementSymbol => 'a special character';

  @override
  String get errorAuthNetworkFailed =>
      'No internet connection. Please try again.';

  @override
  String get errorAuthTooManyRequests =>
      'You\'ve tried it too much. Please try again later.';

  @override
  String get errorAuthUnknownError => 'Sign-in failed. Please try again.';

  @override
  String get language => 'Language';

  @override
  String get languageGerman => 'German';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'French';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get languageItalian => 'Italian';

  @override
  String get languagePortuguese => 'Portuguese';

  @override
  String get languageDutch => 'Dutch';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languagePolish => 'Polish';

  @override
  String get languageTurkish => 'Turkish';

  @override
  String get languageChinese => 'Chinese';

  @override
  String get languageJapanese => 'Japanese';

  @override
  String get languageDanish => 'Danish';

  @override
  String get languageCzech => 'Czech';

  @override
  String get languageHungarian => 'Hungarian';

  @override
  String get languageKorean => 'Korean';

  @override
  String get createBoxNavTitle => 'New box';

  @override
  String get createBoxTitleLabel => 'Title';

  @override
  String get createBoxTitleHint => 'Box name';

  @override
  String get createBoxDescriptionLabel => 'Description';

  @override
  String get createBoxDescriptionHint => 'Short optional description';

  @override
  String get createBoxNameEmpty => 'Name must not be empty.';

  @override
  String get createBoxSourceLanguageLabel =>
      'Source language - what you already know';

  @override
  String get createBoxTargetLanguageLabel =>
      'Target language - what you\'re learning';

  @override
  String get createBoxSourceLanguagePickerTitle => 'Choose source language';

  @override
  String get createBoxTargetLanguagePickerTitle => 'Choose target language';

  @override
  String get createBoxOnlineSync => 'Save online';

  @override
  String get finish => 'Done';

  @override
  String get createGroupNavTitle => 'New group';

  @override
  String get createGroupTypeTitle =>
      'What kind of group do you want to create?';

  @override
  String get createGroupTypeSubtitle =>
      'Choose a type for the new group. The type can\'t be changed later.';

  @override
  String get createGroupTitleHint => 'Group name';

  @override
  String get groupTypeVocabularyTitle => 'Vocabulary group';

  @override
  String get groupTypeVocabularySubtitle =>
      'For learning the vocabulary of a language, with additional features.';

  @override
  String get groupTypeFlashcardTitle => 'Flashcard group';

  @override
  String get groupTypeFlashcardSubtitle =>
      'For any kind of question-and-answer cards. All the basic features included.';

  @override
  String get groupDetailDeleteTitle => 'Delete group';

  @override
  String get groupDetailDeleteMessage =>
      'Are you sure you want to delete this group? All boxes it contains will be deleted as well.';

  @override
  String get languageSearchPlaceholder => 'Search';

  @override
  String get languageCustomOption => 'Custom...';

  @override
  String get languageCustomTitle => 'Custom language';

  @override
  String get languageCustomPlaceholder => 'Enter language';

  @override
  String get settingsUpgradeToPremium => 'Upgrade to Premium';

  @override
  String get subscriptionHeadline => 'Learn without limits';

  @override
  String get subscriptionSubtitle =>
      'Synchronise your vocabulary across all your devices and get access to pronunciation support.';

  @override
  String get subscriptionPlanYearly => 'Year';

  @override
  String get subscriptionPlanMonthly => 'Month';

  @override
  String get subscriptionCta => 'Try free for 7 days';

  @override
  String subscriptionFinePrint(String price, String period) {
    return 'Then $price / $period';
  }

  @override
  String get subscriptionAutoRenewNotice =>
      'The subscription renews automatically unless cancelled at least 24 hours before the end of the current period.';

  @override
  String get subscriptionRestore => 'Restore purchases';

  @override
  String get subscriptionSuccessTitle => 'You now have Vocabulaire Premium.';

  @override
  String get errorSubscriptionProductsUnavailable =>
      'The subscription products could not be loaded. Please check your internet connection.';

  @override
  String get errorSubscriptionPurchaseFailed =>
      'The purchase could not be completed. Please try again.';

  @override
  String get errorSubscriptionVerificationFailed =>
      'The purchase could not be verified. Please try again or contact support.';

  @override
  String get errorSubscriptionRestoreFailed =>
      'Purchases could not be restored. Please try again.';

  @override
  String errorSubscriptionAlreadyLinked(String email) {
    return 'This subscription is already linked to another account ($email). Delete that account first, then restore the purchase again.';
  }

  @override
  String get errorSubscriptionAlreadyLinkedUnknown =>
      'This subscription is already linked to another account. Delete that account first, then restore the purchase again.';

  @override
  String chooseBoxMoveTitle(String word) {
    return 'Move vocabulary “$word”';
  }

  @override
  String get editVocabMove => 'Move vocabulary';

  @override
  String get sentenceFinderDiscard => 'Discard';

  @override
  String get sentenceFinderPlay => 'Listen';

  @override
  String get sentenceFinderEmpty => 'No example sentences found.';

  @override
  String get sentenceFinderError => 'Sentences could not be loaded.';

  @override
  String get sentenceFinderRetry => 'Retry';

  @override
  String get editVocabFindSentences => 'Generate sentences…';

  @override
  String get sentenceSearchTitle => 'Sentence search';

  @override
  String get sentenceSearchHint =>
      'Enter the search term. It is recommended to remove additions such as articles.';

  @override
  String get sentenceSearchField => 'Search term';

  @override
  String get sentenceSearchStart => 'Search sentences';
}
