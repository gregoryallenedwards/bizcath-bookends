// Copyright the BizCath contributors.
import '../../domain/content/kitchen_counts.dart';
import '../../domain/models/progress.dart';
import '../../domain/rules/progress.dart';
import '../../l10n/kitchen_labels.dart';
import '../../l10n/kitchen_lines.dart' as lines;
import '../common/date_labels.dart';

String _itemKind(ItemKind kind) => switch (kind) {
  ItemKind.small => 'small',
  ItemKind.extra => 'extra',
  ItemKind.important => 'important',
  ItemKind.keepsake => 'keepsake',
};

/// Everything calculated from the visits, as plain text, for the debug menu.
String progressStateText(Progress progress, DateTime today) {
  final days = progress.daysInWeekOf(today);
  final specials = progress.specialWeeks;
  final toNextKitchen =
      specialWeeksPerKitchen - specials % specialWeeksPerKitchen;
  final out = StringBuffer()
    ..writeln(
      'Counted visits: ${progress.visits.length} '
      '(${progress.morningsCounted} mornings, '
      '${progress.eveningsCounted} evenings)',
    )
    ..writeln(
      'Last visit day: '
      '${progress.lastVisitDay == null ? 'none' : dateLabel(progress.lastVisitDay!)}',
    )
    ..writeln(
      'This week: $days day(s) counted; special weeks in total: $specials',
    )
    ..writeln('Next this week: ${lines.nextLine(days)}')
    ..writeln(
      'Next kitchen: after $toNextKitchen more special week(s)'
      '${progress.kitchen >= kitchenCount - 1 ? ' (none: last kitchen)' : ''}',
    )
    ..writeln()
    ..writeln(lines.kitchenLine(progress))
    ..writeln(lines.shelvesLine(progress))
    ..writeln(lines.broughtLine(progress))
    ..writeln()
    ..writeln(lines.growingLine(progress))
    ..writeln(lines.windowsillLine(progress))
    ..writeln(
      'Mornings to the next plant: '
      '${plantStages - progress.currentPlantStage}',
    )
    ..writeln()
    ..writeln(lines.skyLine(progress))
    ..writeln(lines.finishedLine(progress))
    ..writeln()
    ..writeln('Items (${progress.items.length}):');
  for (final item in progress.items) {
    out.writeln(
      '  ${dateLabel(item.arrivedOn)}: ${itemName(item)} '
      '(${_itemKind(item.kind)}, kitchen ${item.kitchen + 1})',
    );
  }
  return out.toString().trimRight();
}
