import 'package:flutter/foundation.dart';
import 'package:fsrs/fsrs.dart' hide State;
import 'package:vocabulaire/core/models/group_type.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/review/models/review_session.dart';
import 'package:vocabulaire/features/review/models/reviewable_item.dart';
import 'package:vocabulaire/features/settings/controllers/settings_controller.dart';
import 'package:vocabulaire/features/vocabulary/services/tts_service.dart';
import 'package:vocabulaire/features/vocabulary/services/vocabulary_audio_service.dart';

/// A rating which is not yet applied to its card and can still be reverted.
typedef _PendingRating = ({String itemId, Rating rating, DateTime reviewedAt});

/// Controller for managing the review process of vocabulary cards in a box.
class ReviewController extends ChangeNotifier {
  final String boxKey;
  final bool onlyTimely;
  final LearningMethod learningMethod;
  final bool reversed;

  final BoxRepository _boxes;
  final SettingsController _settings;
  final VocabularyAudioService _audio;
  final Scheduler _scheduler = Scheduler();

  VocabularyBox? _box;
  List<ReviewableItem> _cards = [];
  int _index = 0;
  String? _listeningCardId;
  bool _listeningActive = false;
  String? _generatingItemId;
  _PendingRating? _pendingRating;
  ValueListenable<Object?>? _boxListenable;
  bool _disposed = false;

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
    BoxRepository? boxes,
    SettingsController? settings,
    VocabularyAudioService? audio,
  }) : _boxes = boxes ?? BoxRepository(),
       _settings = settings ?? SettingsController(),
       _audio = audio ?? VocabularyAudioService.instance;

  int get index => _index;

  int get length => _cards.length;

  ReviewableItem? get current => _index < _cards.length ? _cards[_index] : null;

  /// The card to show. The last one stays visible once the session finished.
  ReviewableItem? get displayItem => current ?? _cards.lastOrNull;

  VocabularyBox? get box => _box;

  bool get isVocabularyBox => _box?.groupType == GroupType.vocabulary;

  /// Whether the current card is presented as audio only.
  bool get listeningActive => current != null && _listeningActive;

  bool get isFinished => _index >= _cards.length;

  /// Whether there is a rating which can be reverted, see [revert].
  bool get canRevert => _pendingRating != null;

  bool get cardAnimationsEnabled => _settings.getCardAnimations();

  /// The recording of the shown card, or null if it has none.
  String? get recordingPath {
    final item = displayItem;
    if (item is! VocabularyItem || !_audio.hasRecording(item.id)) return null;
    return _audio.file(item.id).path;
  }

  /// Whether a pronunciation can be generated for the shown card.
  bool get canGenerateAudio {
    final item = displayItem;
    return item is VocabularyItem &&
        item.backText.length <= TtsService.maxChars;
  }

  bool get isGeneratingAudio =>
      _generatingItemId != null && _generatingItemId == displayItem?.id;

  @override
  void dispose() {
    _disposed = true;
    _boxListenable?.removeListener(_onBoxChanged);
    _applyPendingRating();
    super.dispose();
  }

  /// Loads the vocabulary box and applies the specified filters to prepare the review session.
  void load() {
    _cards = buildCardList();
    _index = 0;
    _boxListenable = _boxes.listenableForKeys([boxKey])
      ..addListener(_onBoxChanged);
    _update();
  }

  /// Builds the list of reviewable items to review based on the box and applied filters.
  /// Returned list is shuffled.
  List<ReviewableItem> buildCardList() {
    final box = _boxes.resetDailyLimitIfStale(boxKey);
    if (box == null) throw Exception("Box with key $boxKey not found");
    _box = box;

    return ReviewSession.filterItems(
      ReviewSession.reviewableItemsForBox(box),
      onlyTimely: onlyTimely,
      method: learningMethod,
      dailyLimitEnabled: box.dailyLimitEnabled,
      remainingNewCards: box.remainingNewCardsToday,
    )..shuffle();
  }

  /// Builds the queue of the next session, see [ReviewSession.nextQueue].
  List<ReviewableItem> _buildNextQueue(VocabularyBox? box) {
    if (box == null) return [];
    return ReviewSession.nextQueue(
      ReviewSession.reviewableItemsForBox(box),
      dailyLimitEnabled: box.dailyLimitEnabled,
      remainingNewCards: box.remainingNewCardsToday,
    );
  }

  /// Whether there is anything to learn in a next session.
  bool get hasNext => _buildNextQueue(_boxes.getBox(boxKey)).isNotEmpty;

  /// Replaces the finished session with the next endless-mode queue.
  void loadNext() {
    _applyPendingRating();
    _box = _boxes.getBox(boxKey) ?? _box;
    _cards = _buildNextQueue(_boxes.getBox(boxKey));
    _index = 0;
    _update();
  }

  /// Remove items from current review session that were deleted from this
  /// box (as a vocabulary or a conjugation) while the review session is in
  /// progress.
  void _onBoxChanged() {
    final liveBox = _boxes.getBox(boxKey);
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
    _update();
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

  void skip() {
    if (_index < _cards.length) _advance();
  }

  /// Discards the last rating and returns to the rated card.
  /// Only one rating can be reverted.
  void revert() {
    final pending = _pendingRating;
    if (pending == null) return;

    _pendingRating = null;
    final index = _cards.indexWhere((i) => i.id == pending.itemId);
    if (index >= 0) _index = index;
    _update();
  }

  /// Applies the held back rating, if any. It can't be reverted afterwards.
  void commitPendingRating() {
    if (_pendingRating == null) return;
    _applyPendingRating();
    _update();
  }

  /// Generates and stores a pronunciation of the shown card's back side.
  Future<void> generateAudio() async {
    final item = displayItem;
    final box = _boxes.getBox(boxKey);
    final language = box?.targetAppLanguage;
    if (item == null || box == null || language == null) return;
    if (_generatingItemId == item.id || !canGenerateAudio) return;

    _generatingItemId = item.id;
    _update();
    try {
      await _audio.synthesize(
        text: item.backText.trim(),
        languageCode: language.iso639_1,
        vocabularyId: item.id,
        destination: _audio.newFile(item.id),
      );
      if (!_boxes.isLocal(boxKey)) {
        _audio.enqueueUpload(box.groupId, boxKey, item.id);
      }
    } finally {
      if (_generatingItemId == item.id) _generatingItemId = null;
      _update();
    }
  }

  void _advance() {
    _index++;
    if (isFinished) _applyPendingRating();
    _update();
  }

  /// Decides once per shown card whether it is listened to, then notifies.
  void _update() {
    if (_disposed) return;
    final item = current;
    if (item != null && reversed && _listeningCardId != item.id) {
      _listeningCardId = item.id;
      _listeningActive = _settings.getListeningInReview().shouldListen(
        hasAudio: item is VocabularyItem && _audio.hasRecording(item.id),
      );
    }
    notifyListeners();
  }

  ReviewableItem? _liveItem(String itemId) {
    final box = _boxes.getBox(boxKey);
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
    final card = _scheduler
        .reviewCard(
          item.card,
          pending.rating,
          reviewDateTime: pending.reviewedAt,
        )
        .card;
    final updated = item.withCardData(card.toMap());

    final index = _cards.indexWhere((i) => i.id == pending.itemId);
    if (index >= 0) _cards[index] = updated;
    _boxes.updateVocabularyInBox(boxKey, updated.parentVocabulary);
    if (wasNew) _boxes.recordNewCardReviewed(boxKey);
  }
}
