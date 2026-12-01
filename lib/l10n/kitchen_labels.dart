// Copyright the BizCath contributors.
//
// The words for the kitchen content lists of docs/CORE_LOOP_SPEC.md, found by
// position.
import '../domain/models/progress.dart';
import 'strings.dart';

List<String> get _kitchenNames => [
  strings.kitchen1Name,
  strings.kitchen2Name,
  strings.kitchen3Name,
  strings.kitchen4Name,
  strings.kitchen5Name,
];

List<String> get _kitchenDescriptions => [
  strings.kitchen1Desc,
  strings.kitchen2Desc,
  strings.kitchen3Desc,
  strings.kitchen4Desc,
  strings.kitchen5Desc,
];

List<List<String>> get _small => [
  [
    strings.kitchen1Small1,
    strings.kitchen1Small2,
    strings.kitchen1Small3,
    strings.kitchen1Small4,
    strings.kitchen1Small5,
    strings.kitchen1Small6,
    strings.kitchen1Small7,
    strings.kitchen1Small8,
  ],
  [
    strings.kitchen2Small1,
    strings.kitchen2Small2,
    strings.kitchen2Small3,
    strings.kitchen2Small4,
    strings.kitchen2Small5,
    strings.kitchen2Small6,
    strings.kitchen2Small7,
    strings.kitchen2Small8,
  ],
  [
    strings.kitchen3Small1,
    strings.kitchen3Small2,
    strings.kitchen3Small3,
    strings.kitchen3Small4,
    strings.kitchen3Small5,
    strings.kitchen3Small6,
    strings.kitchen3Small7,
    strings.kitchen3Small8,
  ],
  [
    strings.kitchen4Small1,
    strings.kitchen4Small2,
    strings.kitchen4Small3,
    strings.kitchen4Small4,
    strings.kitchen4Small5,
    strings.kitchen4Small6,
    strings.kitchen4Small7,
    strings.kitchen4Small8,
  ],
  [
    strings.kitchen5Small1,
    strings.kitchen5Small2,
    strings.kitchen5Small3,
    strings.kitchen5Small4,
    strings.kitchen5Small5,
    strings.kitchen5Small6,
    strings.kitchen5Small7,
    strings.kitchen5Small8,
  ],
];

List<List<String>> get _important => [
  [
    strings.kitchen1Important1,
    strings.kitchen1Important2,
    strings.kitchen1Important3,
    strings.kitchen1Important4,
  ],
  [
    strings.kitchen2Important1,
    strings.kitchen2Important2,
    strings.kitchen2Important3,
    strings.kitchen2Important4,
  ],
  [
    strings.kitchen3Important1,
    strings.kitchen3Important2,
    strings.kitchen3Important3,
    strings.kitchen3Important4,
  ],
  [
    strings.kitchen4Important1,
    strings.kitchen4Important2,
    strings.kitchen4Important3,
    strings.kitchen4Important4,
  ],
  [
    strings.kitchen5Important1,
    strings.kitchen5Important2,
    strings.kitchen5Important3,
    strings.kitchen5Important4,
  ],
];

List<String> get _extras => [
  strings.littleExtra1,
  strings.littleExtra2,
  strings.littleExtra3,
  strings.littleExtra4,
  strings.littleExtra5,
  strings.littleExtra6,
  strings.littleExtra7,
  strings.littleExtra8,
];

List<String> get _keepsakes => [
  strings.keepsake1,
  strings.keepsake2,
  strings.keepsake3,
  strings.keepsake4,
  strings.keepsake5,
  strings.keepsake6,
];

List<String> get _plants => [
  strings.plant1,
  strings.plant2,
  strings.plant3,
  strings.plant4,
  strings.plant5,
  strings.plant6,
  strings.plant7,
  strings.plant8,
  strings.plant9,
  strings.plant10,
];

List<String> get _constellations => [
  strings.constellation1,
  strings.constellation2,
  strings.constellation3,
  strings.constellation4,
  strings.constellation5,
  strings.constellation6,
  strings.constellation7,
  strings.constellation8,
  strings.constellation9,
  strings.constellation10,
  strings.constellation11,
  strings.constellation12,
];

List<String> get _stages => [
  strings.stageSeed,
  strings.stageSprout,
  strings.stageLeafy,
  strings.stageBudding,
  strings.stageInFlower,
];

/// "II", "III", "IV" for the second, third and fourth time round.
String _numeral(int cycle) {
  var n = cycle + 1;
  const values = [
    (1000, 'M'),
    (900, 'CM'),
    (500, 'D'),
    (400, 'CD'),
    (100, 'C'),
    (90, 'XC'),
    (50, 'L'),
    (40, 'XL'),
    (10, 'X'),
    (9, 'IX'),
    (5, 'V'),
    (4, 'IV'),
    (1, 'I'),
  ];
  final out = StringBuffer();
  for (final (value, text) in values) {
    while (n >= value) {
      out.write(text);
      n -= value;
    }
  }
  return out.toString();
}

String kitchenName(int kitchen) => _kitchenNames[kitchen];

String kitchenDescription(int kitchen) => _kitchenDescriptions[kitchen];

String itemName(ItemRef item) => switch (item.kind) {
  ItemKind.small => _small[item.kitchen][item.index],
  ItemKind.important => _important[item.kitchen][item.index],
  ItemKind.extra => _extras[item.index],
  ItemKind.keepsake => _keepsakes[item.index],
};

/// [plant] counts every plant ever planted; the names go round and repeat
/// with a numeral.
String plantName(int plant) {
  final name = _plants[plant % _plants.length];
  final cycle = plant ~/ _plants.length;
  return cycle == 0 ? name : strings.plantRepeat(name, _numeral(cycle));
}

String constellationName(int constellation) {
  final name = _constellations[constellation % _constellations.length];
  final cycle = constellation ~/ _constellations.length;
  return cycle == 0 ? name : strings.constellationRepeat(name, _numeral(cycle));
}

/// [stage] is 1 (seed) to 5 (in flower).
String stageName(int stage) => _stages[stage - 1];
