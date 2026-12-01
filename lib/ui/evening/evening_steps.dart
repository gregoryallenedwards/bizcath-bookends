// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

import '../../domain/models/day_record.dart';
import '../common/character.dart';
import '../common/check_in_form.dart';
import '../common/chip_group.dart';
import '../common/info_card.dart';
import '../common/labelled_field.dart';
import '../common/rewards_view.dart';
import '../common/save_failed.dart';
import 'evening_view_model.dart';

const _gap = SizedBox(height: 16);

CharacterSays _cocoa(EveningViewModel viewModel, String words) => CharacterSays(
  character: Character.cocoa,
  words: words,
  expression: viewModel.expression,
);

/// Warm the milk.
List<Widget> milkStep(EveningViewModel viewModel) => [
  _cocoa(viewModel, strings.cocoaStarts),
  _gap,
  FilledButton(onPressed: viewModel.next, child: Text(strings.warmTheMilk)),
];

/// How are you now?
List<Widget> howNowStep(EveningViewModel viewModel) {
  final morning = viewModel.thisMorning;
  return [
    _cocoa(viewModel, viewModel.question),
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
    FilledButton(onPressed: viewModel.next, child: Text(strings.stirItIn)),
    TextButton(
      onPressed: viewModel.skipFeeling,
      child: Text(strings.skipForTonight),
    ),
  ];
}

/// Stirred in: one good thing.
List<Widget> goodThingStep(EveningViewModel viewModel) => [
  _cocoa(viewModel, strings.oneGoodThing),
  _gap,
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
  FilledButton(
    onPressed: viewModel.next,
    child: Text(strings.addCreamAndMarshmallow),
  ),
  TextButton(onPressed: viewModel.skipGoodThing, child: Text(strings.skip)),
];

/// Cream and a marshmallow: the closing words.
List<Widget> goodnightStep(
  EveningViewModel viewModel, {
  required VoidCallback onDone,
}) => [
  _cocoa(viewModel, viewModel.goodnight),
  _gap,
  if (viewModel.failed) const SaveFailed(),
  FilledButton(
    onPressed: viewModel.saving ? null : onDone,
    child: Text(strings.next),
  ),
];

/// What happened.
List<Widget> eveningRewardsStep(
  BuildContext context,
  EveningViewModel viewModel, {
  required VoidCallback onDone,
}) => [
  if (viewModel.result != null) ...rewardsView(context, viewModel.result!),
  _gap,
  FilledButton(onPressed: onDone, child: Text(strings.goodnightButton)),
];
