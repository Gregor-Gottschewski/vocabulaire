import 'package:vocabulaire/core/models/group_type.dart';
import 'package:vocabulaire/features/review/models/reviewable_item.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';

/// Learning method for a review session.
/// - `all`: All cards in the box.
/// - `onlyDifficult`: Only cards that are difficult, difficulty is calculated in FSRS.
/// - `onlyNew`: Only new cards that haven't been reviewed before.
/// - `onlyUnstable`: Only cards that are marked as unstable.
enum LearningMethod { all, onlyDifficult, onlyNew, onlyUnstable }

/// Builds the card queues of review sessions.
abstract final class ReviewSession {
  /// Builds the flattened pool of reviewable items for [box]: every
  /// [Vocabulary] itself, plus [ConjugationItem]s.
  static List<ReviewableItem> reviewableItemsForBox(VocabularyBox box) {
    final items = <ReviewableItem>[];
    for (final v in box.vocabularies) {
      items.add(VocabularyItem(v));
      if (box.groupType == GroupType.vocabulary) {
        for (final c in v.conjugations) {
          items.add(ConjugationItem(v, c));
        }
      }
    }
    return items;
  }

  /// The cards of [box] which are due now, respecting its daily limit.
  static List<ReviewableItem> dueItems(VocabularyBox box) => filterItems(
    reviewableItemsForBox(box),
    onlyTimely: true,
    method: LearningMethod.all,
    dailyLimitEnabled: box.dailyLimitEnabled,
    remainingNewCards: box.remainingNewCardsToday,
  );

  /// Filters [items] down to the ones matching [onlyTimely] and [method].
  /// Following heuristics based on FSRS card properties:
  ///   - `onlyDifficult`: Cards with difficulty >= 7.0.
  ///   - `onlyNew`: Cards that have never been reviewed (step == null).
  ///   - `onlyUnstable`: Cards with stability <= 5.0.
  ///
  /// - [onlyTimely]: If true, only include cards that are due for review (due date <= now).
  /// - [method]: The learning method to filter cards, see [LearningMethod].
  /// - [dailyLimitEnabled] / [remainingNewCards]: If a daily limit is active,
  ///   caps the number of never-reviewed cards in the result to [remainingNewCards].
  static List<ReviewableItem> filterItems(
    List<ReviewableItem> items, {
    required bool onlyTimely,
    required LearningMethod method,
    bool dailyLimitEnabled = false,
    int? remainingNewCards,
  }) {
    var list = List<ReviewableItem>.from(items);

    if (onlyTimely) {
      list = list
          .where((i) => i.card.due.compareTo(DateTime.now()) < 0)
          .toList();
    }

    switch (method) {
      case LearningMethod.onlyDifficult:
        list = list
            .where(
              (i) => i.card.lastReview != null && i.card.difficulty! >= 7.0,
            )
            .toList();
        break;
      case LearningMethod.onlyNew:
        list = list.where((i) => i.card.lastReview == null).toList();
        break;
      case LearningMethod.onlyUnstable:
        list = list
            .where((i) => i.card.lastReview != null && i.card.stability! <= 5.0)
            .toList();
        break;
      case LearningMethod.all:
        break;
    }

    return _applyDailyLimit(list, dailyLimitEnabled, remainingNewCards);
  }

  /// Builds the queue for the next session of the endless review mode: all
  /// items that are overdue or become due within [window].
  static List<ReviewableItem> nextQueue(
    List<ReviewableItem> items, {
    bool dailyLimitEnabled = false,
    int? remainingNewCards,
    Duration window = const Duration(minutes: 15),
  }) {
    final horizon = DateTime.now().add(window);
    return _applyDailyLimit(
      items.where((i) => i.card.due.isBefore(horizon)).toList(),
      dailyLimitEnabled,
      remainingNewCards,
    )..shuffle();
  }

  static List<ReviewableItem> _applyDailyLimit(
    List<ReviewableItem> items,
    bool dailyLimitEnabled,
    int? remainingNewCards,
  ) {
    var list = items;
    if (dailyLimitEnabled && remainingNewCards != null) {
      if (remainingNewCards <= 0) {
        list = list.where((i) => i.card.lastReview != null).toList();
      } else {
        final newCards = list.where((i) => i.card.lastReview == null).toList();
        if (newCards.length > remainingNewCards) {
          final excess = newCards.length - remainingNewCards;
          final excluded = newCards
              .sublist(newCards.length - excess)
              .map((i) => i.id)
              .toSet();
          list = list.where((i) => !excluded.contains(i.id)).toList();
        }
      }
    }

    return list;
  }
}
