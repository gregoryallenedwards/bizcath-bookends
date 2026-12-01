// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

import '../../domain/models/day_record.dart';
import '../common/character.dart';
import '../common/check_in_form.dart';
import '../common/info_card.dart';
import '../common/save_failed.dart';
import 'evening_view_model.dart';
import '../common/labelled_field.dart';
import '../common/chip_group.dart';

const _gap = SizedBox(height: 16);

/// Screen H.
List<Widget> howNowStep(EveningViewModel viewModel) {
  final morning = viewModel.thisMorning;
  return [
    CharacterSays(character: Character.cocoa, words: viewModel.question),
    _gap,
    InfoCard(
      title: morning == null
          ? strings.noCheckInThisMorning
          : strings.thisMorning,
      body: morning,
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
      child: Text(strings.skipForTonight),
    ),
  ];
}

/// Screen I.
List<Widget> theDayStep(EveningViewModel viewModel) {
  final goal = viewModel.goal;
  return [
    CharacterSays(
      character: Character.cocoa,
      words: goal == null ? strings.oneGoodThing : strings.toastPassedOn,
    ),
    _gap,
    if (goal != null) ...[
      Card(
        child: Padding(padding: const EdgeInsets.all(16), child: Text(goal)),
      ),
      Text(strings.howDidItGo),
      const SizedBox(height: 8),
      ChipGroup(
        children: [
          for (final outcome in GoalOutcome.values)
            ChoiceChip(
              label: Text(outcome.label, softWrap: true, maxLines: 3),
              selected: viewModel.outcome == outcome,
              onSelected: (selected) =>
                  viewModel.setOutcome(selected ? outcome : null),
            ),
        ],
      ),
      if (viewModel.outcome != null) Text(strings.dayIsDone),
      _gap,
      Text(strings.oneGoodThing),
    ],
    ChipGroup(
      children: [
        for (final kind in GoodKind.values)
          ChoiceChip(
            label: Text(kind.label, softWrap: true, maxLines: 3),
            selected: viewModel.goodKind == kind,
            onSelected: (selected) =>
                viewModel.setGoodKind(selected ? kind : null),
          ),
      ],
    ),
    if (viewModel.goodKind == GoodKind.own) ...[
      const SizedBox(height: 8),
      LabelledField(
        label: strings.goodField,
        child: TextFormField(
          initialValue: viewModel.goodText,
          maxLength: 120,
          autofocus: true,
          onChanged: viewModel.setGoodText,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
      ),
    ],
    _gap,
    FilledButton(onPressed: viewModel.next, child: Text(strings.next)),
    TextButton(onPressed: viewModel.skipDay, child: Text(strings.skip)),
  ];
}

/// Screen J.
List<Widget> goodnightStep(
  EveningViewModel viewModel, {
  required VoidCallback onBreath,
  required VoidCallback onClose,
}) => [
  CharacterSays(character: Character.cocoa, words: viewModel.goodnight),
  _gap,
  LabelledField(
    label: strings.noteForToastField,
    child: TextFormField(
      initialValue: viewModel.note,
      minLines: 2,
      maxLines: null,
      onChanged: viewModel.editNote,
      decoration: const InputDecoration(border: OutlineInputBorder()),
    ),
  ),
  _gap,
  OutlinedButton(onPressed: onBreath, child: Text(strings.oneSlowBreath)),
  _gap,
  Text(strings.staysQuiet),
  const SizedBox(height: 8),
  if (viewModel.failed) const SaveFailed(),
  FilledButton(
    onPressed: viewModel.saving ? null : onClose,
    child: Text(strings.closeTheDay),
  ),
];
