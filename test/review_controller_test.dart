import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart';
import 'package:vocabulaire/features/review/controllers/review_controller.dart';

import 'support/fakes.dart';

void main() {
  late FakeBoxRepository boxes;
  late ReviewController controller;

  setUp(() {
    boxes = FakeBoxRepository(boxWith([vocabulary('a'), vocabulary('b')]));
    controller = ReviewController(
      boxKey: 'box',
      boxes: boxes,
      settings: FakeSettingsController(),
      audio: FakeAudioService(),
    )..load();
  });

  bool isReviewed(String id) =>
      boxes.box.vocabularies.firstWhere((v) => v.id == id).card.lastReview !=
      null;

  test('a rating is held back until the next one', () {
    final first = controller.current!.id;

    controller.rate(Rating.good);

    expect(controller.canRevert, isTrue);
    expect(isReviewed(first), isFalse);
  });

  test('revert returns to the rated card', () {
    final first = controller.current!.id;

    controller
      ..rate(Rating.good)
      ..revert();

    expect(controller.current!.id, first);
    expect(controller.canRevert, isFalse);
  });

  test('finishing applies all ratings and counts new cards', () {
    controller
      ..rate(Rating.good)
      ..rate(Rating.easy);

    expect(controller.isFinished, isTrue);
    expect(controller.displayItem, isNotNull);
    expect(isReviewed('a') && isReviewed('b'), isTrue);
    expect(boxes.newCardsRecorded, 2);
  });

  test('disposing applies the held back rating', () {
    final first = controller.current!.id;

    controller
      ..rate(Rating.good)
      ..dispose();

    expect(isReviewed(first), isTrue);
  });
}
