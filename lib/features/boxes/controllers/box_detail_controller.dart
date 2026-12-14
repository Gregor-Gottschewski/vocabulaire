import 'package:flutter/foundation.dart';
import 'package:vocabulaire/core/models/group_type.dart';
import 'package:vocabulaire/features/boxes/models/vocabulary_box.dart';
import 'package:vocabulaire/features/boxes/repositories/box_repository.dart';
import 'package:vocabulaire/features/groups/repositories/group_repository.dart';
import 'package:vocabulaire/features/review/models/review_session.dart';
import 'package:vocabulaire/features/review/models/reviewable_item.dart';

/// The review options of a box.
class BoxDetailController extends ChangeNotifier {
  BoxDetailController(
    VocabularyBox box, {
    required this.boxKey,
    BoxRepository? boxes,
    GroupRepository? groups,
  }) : _boxes = boxes ?? BoxRepository(),
       _groups = groups ?? GroupRepository(),
       _dailyLimitEnabled = box.dailyLimitEnabled,
       _dailyLimit = box.dailyLimit;

  final String boxKey;
  final BoxRepository _boxes;
  final GroupRepository _groups;

  bool _onlyTimely = true;
  bool _reversed = false;
  LearningMethod _method = LearningMethod.all;
  bool _dailyLimitEnabled;
  int _dailyLimit;

  bool get onlyTimely => _onlyTimely;

  bool get reversed => _reversed;

  LearningMethod get method => _method;

  bool get dailyLimitEnabled => _dailyLimitEnabled;

  int get dailyLimit => _dailyLimit;

  /// Whether the cards of [box] can be asked in reverse.
  bool canReverse(VocabularyBox box) =>
      _groups.getGroup(box.groupId)?.groupType == GroupType.vocabulary;

  /// The cards among [items] a session with the current options would show.
  List<ReviewableItem> matching(
    VocabularyBox box,
    List<ReviewableItem> items,
  ) => ReviewSession.filterItems(
    items,
    onlyTimely: _onlyTimely,
    method: _method,
    dailyLimitEnabled: box.dailyLimitEnabled,
    remainingNewCards: box.remainingNewCardsToday,
  );

  set onlyTimely(bool value) {
    _onlyTimely = value;
    notifyListeners();
  }

  set reversed(bool value) {
    _reversed = value;
    notifyListeners();
  }

  set method(LearningMethod value) {
    _method = value;
    notifyListeners();
  }

  /// Stores the daily limit in the box.
  void setDailyLimit({required bool enabled, required int limit}) {
    _dailyLimitEnabled = enabled;
    _dailyLimit = limit;
    final box = _boxes.getBox(boxKey);
    if (box != null) {
      _boxes.updateBox(
        boxKey,
        box.copyWith(dailyLimitEnabled: enabled, dailyLimit: limit),
      );
    }
    notifyListeners();
  }
}
