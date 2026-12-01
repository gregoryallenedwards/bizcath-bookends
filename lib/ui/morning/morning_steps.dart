// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

import '../common/character.dart';
import '../common/check_in_form.dart';
import '../common/info_card.dart';
import '../common/line_card.dart';
import '../common/save_failed.dart';
import 'morning_view_model.dart';
import '../common/labelled_field.dart';
import '../common/chip_group.dart';

const _gap = SizedBox(height: 16);

/// Screen B.
List<Widget> howAreYouStep(MorningViewModel viewModel) {
  final note = viewModel.noteFromCocoa;
  return [
    CharacterSays(
      character: Character.toast,
      words: [
        if (note != null) strings.cocoaLeftNote(note),
        viewModel.question,
      ].join('\n\n'),
    ),
    _gap,
    CheckInForm(
      feelings: viewModel.feelings,
      feeling: viewModel.checkIn.feeling,
      strength: viewModel.checkIn.strength,
      why: viewModel.checkIn.why,
      onFeeling: viewModel.setFeeling,
      onStrength: viewModel.setStrength,
      onWhy: viewModel.setWhy,
    ),
    _gap,
    FilledButton(onPressed: viewModel.next, child: Text(strings.next)),
    TextButton(
      onPressed: viewModel.skipFeeling,
      child: Text(strings.skipForToday),
    ),
  ];
}

/// Screen C.
List<Widget> smallThingStep(MorningViewModel viewModel) => [
  CharacterSays(character: Character.toast, words: viewModel.reply.sentence),
  _gap,
  InfoCard(
    title: viewModel.suggestion,
    body: viewModel.checkIn.feeling == null
        ? strings.suggestionPlain
        : strings.suggestionFor(viewModel.checkIn.feeling!.label),
  ),
  const SizedBox(height: 8),
  ChipGroup(
    children: [
      ActionChip(
        label: Text(strings.another, softWrap: true, maxLines: 3),
        onPressed: viewModel.another,
      ),
      ChoiceChip(
        label: Text(strings.writeMyOwn, softWrap: true, maxLines: 3),
        selected: viewModel.choice == GoalChoice.own,
        onSelected: (selected) =>
            selected ? viewModel.writeOwn() : viewModel.useSuggestion(),
      ),
    ],
  ),
  if (viewModel.choice == GoalChoice.own) ...[
    const SizedBox(height: 8),
    LabelledField(
      label: strings.oneSmallThing,
      child: TextFormField(
        initialValue: viewModel.ownGoal,
        maxLength: 60,
        autofocus: true,
        onChanged: viewModel.setOwnGoal,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
    ),
  ],
  _gap,
  OutlinedButton(
    onPressed: viewModel.noGoal,
    child: Text(strings.noGoalButton),
  ),
  _gap,
  FilledButton(onPressed: viewModel.next, child: Text(strings.next)),
];

/// Screen D.
List<Widget> lineStep(
  MorningViewModel viewModel, {
  required VoidCallback onDone,
}) {
  final checkIn = viewModel.checkIn.toCheckIn();
  return [
    CharacterSays(character: Character.toast, words: strings.oneForTheRoad),
    _gap,
    LineCard(
      line: viewModel.line,
      onToggleSave: viewModel.toggleSave,
      onShare: viewModel.share,
    ),
    _gap,
    InfoCard(
      title: strings.tabToday,
      body: [
        feelingLabel(checkIn.feeling, checkIn.strength) ?? strings.noCheckIn,
        viewModel.goal ?? strings.noGoal,
      ].join(' · '),
    ),
    _gap,
    if (viewModel.failed) const SaveFailed(),
    FilledButton(
      onPressed: viewModel.saving ? null : onDone,
      child: Text(strings.haveAGoodDay),
    ),
  ];
}
