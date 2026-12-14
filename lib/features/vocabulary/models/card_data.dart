import 'package:fsrs/fsrs.dart';

/// Review data of a card which has never been reviewed.
Map<String, dynamic> newCardData() =>
    Card(cardId: DateTime.now().millisecondsSinceEpoch).toMap();
