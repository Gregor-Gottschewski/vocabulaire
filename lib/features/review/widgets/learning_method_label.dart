import 'package:vocabulaire/features/review/models/review_session.dart';
import 'package:vocabulaire/l10n/app_localizations.dart';

/// Display name of each learning method.
extension LearningMethodLabel on LearningMethod {
  String label(AppLocalizations l10n) => switch (this) {
    LearningMethod.all => l10n.learningMethodAll,
    LearningMethod.onlyDifficult => l10n.learningMethodHard,
    LearningMethod.onlyNew => l10n.learningMethodNew,
    LearningMethod.onlyUnstable => l10n.learningMethodUnstable,
  };
}
