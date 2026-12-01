// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

import '../../domain/models/day_record.dart';
import '../../domain/models/feeling.dart';
import '../../domain/rules/tones.dart';
import '../common/date_labels.dart';

typedef DayLookup = DayRecord? Function(DateTime date);

String daySummary(DateTime date, DayRecord? day) => strings.daySummary(
  dateLabel(date),
  day?.morning?.checkIn.feeling?.label ?? strings.blank,
  day?.evening?.checkIn.feeling?.label ?? strings.blank,
);

/// Half a day: a grey tone for the feeling, hatched for "not sure", and
/// nothing at all when there is nothing.
class FeelingTone extends StatelessWidget {
  const FeelingTone({super.key, required this.feeling, required this.height});

  final Feeling? feeling;
  final double height;

  @override
  Widget build(BuildContext context) {
    const greys = [Color(0xFFD6D6D6), Color(0xFF8F8F8F), Color(0xFF3D3D3D)];
    final tone = toneOf(feeling);
    if (feeling == Feeling.notSure) {
      return CustomPaint(
        size: Size(double.infinity, height),
        painter: _Hatch(Theme.of(context).colorScheme.onSurface),
      );
    }
    return Container(
      height: height,
      color: tone == null ? null : greys[tone - 1],
    );
  }
}

class _Hatch extends CustomPainter {
  const _Hatch(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()..color = colour;
    for (var x = -size.height; x < size.width; x += 5) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Hatch old) => old.colour != colour;
}

/// A week or month as a grid, Monday first. Tapping a day with something in
/// it opens it.
class DayGrid extends StatelessWidget {
  const DayGrid({
    super.key,
    required this.dates,
    required this.lookUp,
    this.onOpen,
    this.compact = false,
  });

  /// Consecutive dates; blanks are added before the first.
  final List<DateTime> dates;
  final DayLookup lookUp;
  final ValueChanged<DateTime>? onOpen;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cells = <Widget>[
      for (var i = 1; i < dates.first.weekday; i++) const SizedBox(),
      for (final date in dates) _cell(context, date),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox());
    }
    return Column(
      children: [
        if (!compact)
          ExcludeSemantics(
            child: Row(
              children: [
                for (final letter in [
                  strings.dayLetterMon,
                  strings.dayLetterTue,
                  strings.dayLetterWed,
                  strings.dayLetterThu,
                  strings.dayLetterFri,
                  strings.dayLetterSat,
                  strings.dayLetterSun,
                ])
                  Expanded(child: Text(letter, textAlign: TextAlign.center)),
              ],
            ),
          ),
        for (var start = 0; start < cells.length; start += 7)
          Row(
            children: [
              for (final cell in cells.sublist(start, start + 7))
                Expanded(child: cell),
            ],
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, DateTime date) {
    final day = lookUp(date);
    final half = compact ? 4.0 : 18.0;
    final open = onOpen;
    final content = Padding(
      padding: EdgeInsets.all(compact ? 1 : 3),
      child: Column(
        children: [
          if (!compact)
            FittedBox(fit: BoxFit.scaleDown, child: Text('${date.day}')),
          FeelingTone(feeling: day?.morning?.checkIn.feeling, height: half),
          const SizedBox(height: 1),
          FeelingTone(feeling: day?.evening?.checkIn.feeling, height: half),
        ],
      ),
    );
    final tappable = open != null && (day?.showedUp ?? false);
    // In the year view an empty day says nothing and does nothing.
    if (compact && !tappable) {
      return ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 24),
          child: content,
        ),
      );
    }
    return Semantics(
      label: daySummary(date, day),
      button: day?.showedUp ?? false,
      excludeSemantics: true,
      onTap: tappable ? () => open(date) : null,
      child: InkWell(
        onTap: tappable ? () => open(date) : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: compact ? 24 : 0),
          child: content,
        ),
      ),
    );
  }
}
