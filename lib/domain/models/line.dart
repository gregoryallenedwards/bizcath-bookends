// Copyright the BizCath contributors.

enum LineSource { toast, found, own }

class Line {
  const Line({
    required this.id,
    required this.text,
    required this.source,
    required this.createdAt,
    this.author,
    this.work,
    this.year,
    this.checkedSource,
    this.favourite = false,
  });

  final String id;
  final String text;
  final LineSource source;
  final String? author;
  final String? work;
  final String? year;

  /// Where a found quote was checked.
  final String? checkedSource;
  final bool favourite;
  final DateTime createdAt;

  Line withFavourite(bool value) => _copy(favourite: value);

  Line withText(String value) => _copy(text: value);

  Line _copy({String? text, bool? favourite}) => Line(
    id: id,
    text: text ?? this.text,
    source: source,
    author: author,
    work: work,
    year: year,
    checkedSource: checkedSource,
    favourite: favourite ?? this.favourite,
    createdAt: createdAt,
  );
}
