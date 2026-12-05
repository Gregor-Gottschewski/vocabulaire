import 'package:flutter_test/flutter_test.dart';
import 'package:vocabulaire/features/vocabulary/controllers/vocabulary_editor_controller.dart';

import 'support/fakes.dart';

void main() {
  late FakeBoxRepository boxes;
  late VocabularyEditorController editor;

  setUp(() {
    boxes = FakeBoxRepository(boxWith([vocabulary('a', word: 'maison')]));
    editor = VocabularyEditorController(
      boxId: 'box',
      box: boxes.box,
      boxes: boxes,
      audioService: FakeAudioService(),
    );
  });

  tearDown(() => editor.dispose());

  test('both sides are required', () {
    editor.front.text = 'chat';

    expect(editor.check(), SaveCheck.missingInput);
  });

  test('an existing front side is reported', () {
    editor.front.text = 'maison';
    editor.back.text = 'house';

    expect(editor.check(), SaveCheck.duplicate);
  });

  test('save stores the trimmed input without empty conjugations', () async {
    editor.front.text = ' chat ';
    editor.back.text = 'cat';
    editor.addConjugation();

    await editor.save();

    final saved = boxes.box.vocabularies.last;
    expect(saved.word, 'chat');
    expect(saved.conjugations, isEmpty);
    expect(editor.isDirty, isFalse);
  });

  test('startNext clears the input', () {
    editor.front.text = 'chat';

    editor.startNext();

    expect(editor.front.text, isEmpty);
    expect(editor.number, 1);
    expect(editor.isDirty, isFalse);
  });
}
