// Copyright the BizCath contributors.
import 'package:flutter/material.dart';

import '../../domain/content/kitchen_counts.dart';
import '../../domain/models/progress.dart';
import '../../l10n/kitchen_labels.dart';
import '../../l10n/strings.dart';
import 'character.dart';

/// What happened at a visit, in words: only the lines that apply, in the
/// order of docs/CORE_LOOP_SPEC.md section 5.
List<Widget> rewardsView(BuildContext context, VisitResult result) {
  final style = Theme.of(context).textTheme.bodyLarge;
  Widget line(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: style),
  );

  final plant = result.plant;
  final star = result.star;
  final item = result.item;
  final move = result.moveToKitchen;
  return [
    Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          strings.whatHappened,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    ),
    if (plant != null)
      line(
        plant.completed
            ? strings.plantDone(
                plantName(plant.plant),
                plantName(plant.plant + 1),
              )
            : strings.plantGrew(
                plantName(plant.plant),
                stageName(plant.stage),
                plant.stage,
                plantStages,
              ),
      ),
    if (star != null) ...[
      line(
        strings.newStar(
          constellationName(star.constellation),
          star.star,
          starsPerConstellation,
        ),
      ),
      if (star.goodThing != null) line(strings.thisStar(star.goodThing!)),
      if (star.completesConstellation)
        line(
          strings.constellationComplete(
            constellationName(star.constellation),
            constellationName(star.constellation + 1),
          ),
        ),
    ],
    if (item != null) line(strings.newItem(itemName(item))),
    if (result.specialWeek) ...[
      CharacterSays(
        character: Character.toast,
        words: strings.celebrationToast,
        expression: strings.expBeaming,
      ),
      const SizedBox(height: 12),
      CharacterSays(
        character: Character.cocoa,
        words: strings.celebrationCocoa,
        expression: strings.expCosy,
      ),
      const SizedBox(height: 12),
    ],
    if (move != null) line(strings.newKitchen(kitchenName(move))),
  ];
}
