// Copyright the BizCath contributors.
//
// The Kitchen's lines of words, made from what has been earned. Shared by the
// Kitchen screen and the widget.
import '../domain/content/kitchen_counts.dart';
import '../domain/rules/progress.dart';
import 'kitchen_labels.dart';
import 'strings.dart';

String _list(Iterable<String> names) =>
    names.isEmpty ? strings.noneYet : names.join(', ');

String kitchenLine(Progress progress) => strings.kitchenOf(
  kitchenName(progress.kitchen),
  progress.kitchen + 1,
  kitchenCount,
);

String shelvesLine(Progress progress) =>
    strings.onTheShelves(_list(progress.inThisKitchen.map(itemName)));

String broughtLine(Progress progress) =>
    strings.broughtWithYou(_list(progress.broughtWithYou.map(itemName)));

String growingLine(Progress progress) => strings.growingNow(
  plantName(progress.currentPlant),
  stageName(progress.currentPlantStage),
  progress.currentPlantStage,
  plantStages,
);

String windowsillLine(Progress progress) => strings.onTheWindowsill(
  _list([for (var i = 0; i < progress.plantsOnWindowsill; i++) plantName(i)]),
);

String skyLine(Progress progress) => strings.constellationStars(
  constellationName(progress.currentConstellation),
  progress.starsInCurrent,
  starsPerConstellation,
);

String finishedLine(Progress progress) => strings.constellationsFinished(
  _list([
    for (var i = 0; i < progress.constellationsFinished; i++)
      constellationName(i),
  ]),
);

/// Days counted in a week, as "3 days with Toast and Cocoa".
String daysLine(int days) => strings.daysThisWeek(days);

/// What comes next in the week, and never anything about days not visited.
String nextLine(int days) => switch (days) {
  < 2 => strings.nextItemDay2,
  < 4 => strings.nextItemDay4,
  < specialWeekDay => strings.nextSpecial,
  _ => strings.weekSpecial,
};
