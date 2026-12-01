// Copyright the BizCath contributors.
import '../../l10n/strings.dart';

import 'package:flutter/material.dart';

import '../common/character.dart';
import '../common/check_in_form.dart';
import '../common/line_card.dart';
import '../common/rewards_view.dart';
import '../common/save_failed.dart';
import 'morning_view_model.dart';

const _gap = SizedBox(height: 16);

CharacterSays _toast(MorningViewModel viewModel, String words) => CharacterSays(
  character: Character.toast,
  words: words,
  expression: viewModel.expression,
);

/// Toast the bread.
List<Widget> breadStep(MorningViewModel viewModel) => [
  _toast(viewModel, strings.toastWakes),
  _gap,
  FilledButton(onPressed: viewModel.next, child: Text(strings.toastTheBread)),
];

/// How are you?
List<Widget> howAreYouStep(MorningViewModel viewModel) => [
  _toast(viewModel, viewModel.question),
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
  FilledButton(onPressed: viewModel.next, child: Text(strings.addButter)),
  TextButton(
    onPressed: viewModel.skipFeeling,
    child: Text(strings.skipForToday),
  ),
];

/// Butter on: Toast's encouragement.
List<Widget> butterStep(MorningViewModel viewModel) => [
  _toast(viewModel, viewModel.encouragement),
  _gap,
  FilledButton(onPressed: viewModel.next, child: Text(strings.addJam)),
];

/// Jam on: the line for the day.
List<Widget> jamStep(
  MorningViewModel viewModel, {
  required VoidCallback onDone,
}) => [
  _toast(viewModel, strings.oneForTheRoad),
  _gap,
  LineCard(
    line: viewModel.line,
    onToggleSave: viewModel.toggleSave,
    onShare: viewModel.share,
  ),
  _gap,
  if (viewModel.failed) const SaveFailed(),
  FilledButton(
    onPressed: viewModel.saving ? null : onDone,
    child: Text(strings.next),
  ),
];

/// What happened.
List<Widget> morningRewardsStep(
  BuildContext context,
  MorningViewModel viewModel, {
  required VoidCallback onDone,
}) => [
  if (viewModel.result != null) ...rewardsView(context, viewModel.result!),
  _gap,
  FilledButton(onPressed: onDone, child: Text(strings.haveAGoodDay)),
];
