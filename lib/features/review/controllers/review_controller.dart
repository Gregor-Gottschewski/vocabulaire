import 'package:flutter/foundation.dart';
import 'package:fsrs/fsrs.dart' hide State;
import 'package:vocabulaire/features/boxes/controllers/box_controller.dart';
import 'package:vocabulaire/features/settings/controllers/settings_controller.dart';
import 'package:vocabulaire/core/services/app_paths.dart';
import 'package:vocabulaire/features/review/models/reviewable_item.dart';
import 'package:vocabulaire/features/vocabulary/models/vocabulary.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/review/models/review_session.dart';

/// A rating which is not yet applied to its card and can still be reverted.
typedef _PendingRating = ({String itemId, Rating rating, DateTime reviewedAt});

/// Controller for managing the review process of vocabulary cards in a box.
class ReviewController extends ChangeNotifier {
  final BoxController _boxController = BoxController();
  final Scheduler _scheduler = Scheduler();
  final SettingsController _settingsController = SettingsController();

  final String boxKey;
  final bool onlyTimely;
  final LearningMethod learningMethod;
  final bool reversed;

  VocabularyBox? _box;
  List<ReviewableItem> _cards = [];
  int _index = 0;
  String? _listeningCardId;
  bool _listeningActive = false;
  _PendingRating? _pendingRating;

  late final ValueListenable _boxListenable;

  /// Initializes the review controller with the specified box key and filters.
  /// - [boxKey]: The key of the vocabulary box to review.
  /// - [onlyTimely]: If true, only include cards that are due for review (due date <= now).
  /// - [learningMethod]: The learning method to filter cards, see [LearningMethod] enum.
  /// - [reversed]: If true, the back side is asked; enables listening mode, see [listeningActive].
  ReviewController({
    required this.boxKey,
    this.onlyTimely = true,
    this.learningMethod = LearningMethod.all,
    this.reversed = false,
  });

  int get index => _index;

  int get length => _cards.length;

  ReviewableItem? get current => _index < _cards.length ? _cards[_index] : null;

  List<ReviewableItem> get cards => List.unmodifiable(_cards);

  VocabularyBox? get box => _box;

  /// Whether the current card is presented as audio only.
  bool get listeningActive {
    final item = current;
    if (item == null || !reversed) return false;
    if (_listeningCardId != item.id) {
      _listeningCardId = item.id;
      _listeningActive = _settingsController
          .getListeningInReview()
          .shouldListen(
            hasAudio:
                item is VocabularyItem &&
                AppPaths.audioFile(item.id).existsSync(),
          );
    }
    return _listeningActive;
  }

  bool get isFinished => _index >= _cards.length;

  /// Whether there is a rating which can be reverted, see [revert].
  bool get canRevert => _pendingRating != null;

  @override
  void dispose() {
    _boxListenable.removeListener(_onBoxChanged);
    _applyPendingRating();
    super.dispose();
  }

  /// Loads the vocabulary box and applies the specified filters to prepare the review session.
  void load() {
    _cards = buildCardList();
    _index = 0;
    _boxListenable = _boxController.listenableForKeys([boxKey]);
    _boxListenable.addListener(_onBoxChanged);
    notifyListeners();
  }

  /// Builds the queue of the next session, see [ReviewSession.nextQueue].
  List<ReviewableItem> _buildNextQueue() {
    final b = _boxController.getBox(boxKey);
    if (b == null) return [];
    _box = b;
    return ReviewSession.nextQueue(
      ReviewSession.reviewableItemsForBox(b),
      dailyLimitEnabled: b.dailyLimitEnabled,
      remainingNewCards: b.remainingNewCardsToday,
    );
  }

  /// Whether there is anything to learn in a next session.
  bool get hasNext => _buildNextQueue().isNotEmpty;

  /// Replaces the finished session with the next endless-mode queue.
  void loadNext() {
    _applyPendingRating();
    _cards = _buildNextQueue();
    _index = 0;
    notifyListeners();
  }

  /// Remove items from current review session that were deleted from this
  /// box (as a vocabulary or a conjugation) while the review session is in
  /// progress.
  void _onBoxChanged() {
    final liveBox = _boxController.getBox(boxKey);
    if (liveBox != null) {
      final currentIds = ReviewSession.reviewableItemsForBox(
        liveBox,
      ).map((i) => i.id).toSet();
      _cards.removeWhere((i) => !currentIds.contains(i.id));
    }
    if (_pendingRating != null &&
        !_cards.any((i) => i.id == _pendingRating!.itemId)) {
      _pendingRating = null;
    }
    if (_index >= _cards.length) {
      _index = _cards.length;
      _applyPendingRating();
    }
    notifyListeners();
  }

  /// Builds the list of reviewable items to review based on the box and applied filters.
  /// Returned list is shuffled.
  List<ReviewableItem> buildCardList() {
    var b = _boxController.getBox(boxKey);
    if (b == null) {
      throw Exception("Box with key $boxKey not found");
    }

    if (b.newCardsReviewedToday > 0 && b.isDailyLimitStale) {
      b = b.copyWith(newCardsReviewedToday: 0);
      _boxController.updateBox(boxKey, b);
    }

    _box = b;

    return ReviewSession.filterItems(
      ReviewSession.reviewableItemsForBox(b),
      onlyTimely: onlyTimely,
      method: learningMethod,
      dailyLimitEnabled: b.dailyLimitEnabled,
      remainingNewCards: b.remainingNewCardsToday,
    )..shuffle();
  }

  /// Rates the current card and moves to the next card.
  /// The rating is held back until the next card is rated, so that it can be
  /// reverted, see [revert]. The rating of the last card is applied directly.
  /// - [rating]: The rating given by the user for the current card, see [Rating] enum.
  void rate(Rating rating) {
    if (_index >= _cards.length) return;

    final itemId = _cards[_index].id;
    if (_liveItem(itemId) == null) {
      skip();
      return;
    }

    _applyPendingRating();
    _pendingRating = (
      itemId: itemId,
      rating: rating,
      reviewedAt: DateTime.now().toUtc(),
    );
    _advance();
  }

  /// Discards the last rating and returns to the rated card.
  /// Only one rating can be reverted.
  void revert() {
    final pending = _pendingRating;
    if (pending == null) return;

    _pendingRating = null;
    final index = _cards.indexWhere((i) => i.id == pending.itemId);
    if (index >= 0) _index = index;
    notifyListeners();
  }

  /// Applies the held back rating, if any. It can't be reverted afterwards.
  void commitPendingRating() {
    if (_pendingRating == null) return;
    _applyPendingRating();
    notifyListeners();
  }

  void _advance() {
    _index++;
    if (isFinished) _applyPendingRating();
    notifyListeners();
  }

  ReviewableItem? _liveItem(String itemId) {
    final box = _boxController.getBox(boxKey);
    if (box == null) return null;
    return ReviewSession.reviewableItemsForBox(
      box,
    ).where((i) => i.id == itemId).firstOrNull;
  }

  /// Updates the review data of the rated card and stores it in the box.
  void _applyPendingRating() {
    final pending = _pendingRating;
    if (pending == null) return;
    _pendingRating = null;

    // Use the stored item, it may have been edited or deleted in the meantime.
    final item = _liveItem(pending.itemId);
    if (item == null) return;

    final wasNew = item.card.lastReview == null;
    final reviewResult = _scheduler
        .reviewCard(
          item.card,
          pending.rating,
          reviewDateTime: pending.reviewedAt,
        )
        .card;
    final newCardData = reviewResult.toMap();

    final Vocabulary updatedVocab;
    final ReviewableItem updatedItem;
    if (item is VocabularyItem) {
      updatedVocab = item.vocabulary.copyWith(cardData: newCardData);
      updatedItem = VocabularyItem(updatedVocab);
    } else if (item is ConjugationItem) {
      final updatedConjugations = item.parent.conjugations
          .map(
            (c) => c.id == item.conjugation.id
                ? c.copyWith(cardData: newCardData)
                : c,
          )
          .toList();
      updatedVocab = item.parent.copyWith(conjugations: updatedConjugations);
      updatedItem = ConjugationItem(
        updatedVocab,
        updatedVocab.conjugations.firstWhere((c) => c.id == item.id),
      );
    } else {
      throw StateError('Unknown ReviewableItem variant');
    }

    final index = _cards.indexWhere((i) => i.id == pending.itemId);
    if (index >= 0) _cards[index] = updatedItem;
    _boxController.updateVocabularyInBox(boxKey, updatedVocab);
    if (wasNew) {
      _incrementNewCardsReviewedToday();
    }
  }

  /// Increments the box's new-cards-reviewed-today counter and stamps
  /// [VocabularyBox.lastNewVocabularyReview] on the 0 -> 1 transition.
  void _incrementNewCardsReviewedToday() {
    final box = _boxController.getBox(boxKey);
    if (box == null) return;

    _boxController.incrementNewCardsReviewedToday(boxKey, box);
    _box = box.copyWith(
      newCardsReviewedToday: box.newCardsReviewedToday + 1,
      dailyLimitResetDate: box.newCardsReviewedToday == 0
          ? DateTime.now()
          : null,
    );
  }

  void skip() {
    if (_index < _cards.length) _advance();
  }

  void reset() {
    _applyPendingRating();
    _index = 0;
    notifyListeners();
  }
}
