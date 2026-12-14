import 'package:flutter/widgets.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';
import 'package:vocabulaire/core/widgets/app_dialog.dart';

import 'package:vocabulaire/core/errors/app_exception.dart';

/// [AppExceptionDialog] adds application global error dialogs methods.
extension AppExceptionDialog on BuildContext {
  /// Show a dialog with given error.
  Future<void> showAppError(AppException e) {
    final i18n = AppLocalizations.of(this)!;

    final message = switch (e.error) {
      AppError.exportDirectoryFailed => i18n.errorExportDirectoryFailed,
      AppError.exportWriteFailed => i18n.errorExportWriteFailed,
      AppError.exportAudioFailed => i18n.errorExportAudioFailed,
      AppError.exportArchiveFailed => i18n.errorExportArchiveFailed,
      AppError.exportCacheFailed => i18n.errorExportCacheFailed,
      AppError.exportBulkDirectoryFailed => i18n.errorExportBulkDirectoryFailed,
      AppError.exportBulkArchiveFailed => i18n.errorExportBulkArchiveFailed,
      AppError.importMissingStoreFile => i18n.errorImportMissingStoreFile,
      AppError.importInvalidFormat => i18n.errorImportInvalidFormat,
      AppError.importGroupMismatch => i18n.errorImportGroupMismatch,
      AppError.importFailed => i18n.errorImportFailed,
      AppError.duplicateBoxName => i18n.errorDuplicateBoxName(
        e.details as String,
      ),
      AppError.duplicateGroupName => i18n.errorDuplicateGroupName(
        e.details as String,
      ),
      AppError.networkUnavailable => i18n.errorNetworkUnavailable,
      AppError.moveGroupOfflineFailed => i18n.errorMoveGroupOfflineFailed,
      AppError.moveGroupOnlineFailed => i18n.errorMoveGroupOnlineFailed,
      AppError.addVocabularyFailed => i18n.errorAddVocabularyFailed,
      AppError.vocabularyLimitReached => i18n.errorVocabularyLimitReached,
      AppError.groupLimitReached => i18n.errorGroupLimitReached,
      AppError.boxLimitPerGroupReached => i18n.errorBoxLimitPerGroupReached,
      AppError.audioStorageLimitReached => i18n.errorAudioStorageLimitReached,
      AppError.audioDownloadFailed => i18n.errorAudioDownloadFailed,
      AppError.ttsEmptyText => i18n.errorTtsEmptyText,
      AppError.ttsTextTooLong => i18n.errorTtsTextTooLong,
      AppError.ttsRateLimitExceeded => i18n.errorTtsRateLimitExceeded,
      AppError.ttsNotAuthenticated => i18n.errorTtsNotAuthenticated,
      AppError.ttsUnknownError => i18n.errorTtsUnknownError,
      AppError.authInvalidEmail => i18n.errorAuthInvalidEmail,
      AppError.authUserDisabled => i18n.errorAuthUserDisabled,
      AppError.authUserNotFound => i18n.errorAuthUserNotFound,
      AppError.authWrongPassword => i18n.errorAuthWrongPassword,
      AppError.authEmailAlreadyInUse => i18n.errorAuthEmailAlreadyInUse,
      AppError.authWeakPassword => i18n.errorAuthWeakPassword,
      AppError.authWeakPasswordDetailed => i18n.errorAuthWeakPasswordDetailed(
        e.details as String,
      ),
      AppError.authNetworkFailed => i18n.errorAuthNetworkFailed,
      AppError.authTooManyRequests => i18n.errorAuthTooManyRequests,
      AppError.authUnknownError => i18n.errorAuthUnknownError,
      AppError.authPasswordsDoNotMatch => i18n.errorAuthPasswordsDoNotMatch,
      AppError.subscriptionProductsUnavailable =>
        i18n.errorSubscriptionProductsUnavailable,
      AppError.subscriptionPurchaseFailed =>
        i18n.errorSubscriptionPurchaseFailed,
      AppError.subscriptionVerificationFailed =>
        i18n.errorSubscriptionVerificationFailed,
      AppError.subscriptionRestoreFailed => i18n.errorSubscriptionRestoreFailed,
      AppError.subscriptionAlreadyLinked =>
        (e.details as String?) != null
            ? i18n.errorSubscriptionAlreadyLinked(e.details as String)
            : i18n.errorSubscriptionAlreadyLinkedUnknown,
    };

    return showAppDialog(
      context: this,
      title: i18n.commonError,
      message: message,
      actions: [AppDialogAction(label: i18n.commonOk, onPressed: () {})],
    );
  }
}
