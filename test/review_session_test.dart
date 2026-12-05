import 'package:flutter_test/flutter_test.dart';
import 'package:vocabulaire/features/review/models/review_session.dart';

import 'support/fakes.dart';

void main() {
  final box = boxWith([vocabulary('a'), vocabulary('b'), vocabulary('c')]);

  test('new cards are due', () {
    expect(ReviewSession.dueItems(box), hasLength(3));
  });

  test('the daily limit caps new cards', () {
    final limited = box.copyWith(dailyLimitEnabled: true, dailyLimit: 2);

    expect(ReviewSession.dueItems(limited), hasLength(2));
  });

  test('onlyDifficult leaves out unreviewed cards', () {
    final items = ReviewSession.filterItems(
      ReviewSession.reviewableItemsForBox(box),
      onlyTimely: false,
      method: LearningMethod.onlyDifficult,
    );

    expect(items, isEmpty);
  });
}
