// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../domain/content/words.dart';
import '../../domain/models/feeling.dart';
import '../common/character.dart';
import '../common/date_labels.dart';
import '../common/info_card.dart';
import '../common/line_card.dart';
import 'today_view_model.dart';

const _gap = SizedBox(height: 16);

Widget _dateLine(BuildContext context, DateTime now) => Text(
  strings.dateAndTime(timeLabel(now), dateLabel(now)),
  style: Theme.of(context).textTheme.bodyMedium,
);

Widget _title(BuildContext context, String text) => Semantics(
  header: true,
  child: Text(text, style: Theme.of(context).textTheme.headlineMedium),
);

/// Screen A.
List<Widget> beforeMorning(BuildContext context, TodayViewModel viewModel) {
  final lastNight = viewModel.lastNight;
  final note = viewModel.noteFromCocoa;
  return [
    _dateLine(context, viewModel.now),
    _title(context, viewModel.greeting),
    _gap,
    CharacterSays(
      character: Character.toast,
      words: [
        if (note != null) strings.cocoaLeftNote(note),
        viewModel.toastWords,
      ].join('\n\n'),
    ),
    _gap,
    FilledButton(
      onPressed: () => context.push(Routes.morning),
      child: Text(strings.startTheDay),
    ),
    _gap,
    if (lastNight != null) ...[Text(strings.lastNight(lastNight)), _gap],
    InfoCard(title: strings.daysShownUp(viewModel.daysShownUp)),
  ];
}

/// Screen E.
List<Widget> duringDay(BuildContext context, TodayViewModel viewModel) {
  final morning = viewModel.today?.morning;
  final line = viewModel.line;
  final goal = morning?.goal;
  final feeling = morning?.checkIn.feeling?.label;
  return [
    _dateLine(context, viewModel.now),
    _title(context, strings.tabToday),
    _gap,
    if (line != null) ...[
      LineCard(
        line: line,
        onToggleSave: viewModel.canSaveLine ? viewModel.toggleSave : null,
        onShare: viewModel.share,
      ),
      _gap,
    ],
    InfoCard(
      title: strings.toastIsCarrying,
      body: [
        goal ?? strings.noGoalTodayCard,
        if (feeling != null) strings.feelingThisMorning(feeling),
      ].join(' · '),
    ),
    if (goal != null) ...[
      const SizedBox(height: 8),
      Text(strings.cocoaWillAsk, style: Theme.of(context).textTheme.bodySmall),
    ],
    _gap,
    InfoCard(
      title: strings.needAMoment,
      body: strings.needAMomentBody,
      onTap: () => context.push(Routes.steady),
    ),
  ];
}

List<Widget> eveningState(BuildContext context, TodayViewModel viewModel) => [
  _dateLine(context, viewModel.now),
  _gap,
  CharacterSays(character: Character.cocoa, words: cocoaEveningToday),
  _gap,
  FilledButton(
    onPressed: () => context.push(Routes.evening),
    child: Text(strings.talkToCocoa),
  ),
];

List<Widget> nightState(BuildContext context, TodayViewModel viewModel) {
  final morning = viewModel.today?.morning;
  final evening = viewModel.today?.evening;
  final goal = morning?.goal;
  final outcome = evening?.outcome;
  final goodThing = evening?.goodThing;
  final note = viewModel.noteForToast;
  String told(Feeling? feeling) => feeling?.label ?? strings.noCheckIn;
  return [
    _dateLine(context, viewModel.now),
    _gap,
    CharacterSays(character: Character.cocoa, words: viewModel.goodnight),
    _gap,
    InfoCard(
      title: strings.tabToday,
      body: [
        strings.fromTo(
          told(morning?.checkIn.feeling),
          told(evening?.checkIn.feeling),
        ),
        if (goal != null)
          [strings.nightGoal(goal), ?outcome?.label].join(' · '),
        if (goodThing != null) strings.nightGoodThing(goodThing),
        if (note != null) strings.nightNote(note),
      ].join('\n'),
    ),
  ];
}
