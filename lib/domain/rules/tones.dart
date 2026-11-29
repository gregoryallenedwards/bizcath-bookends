// Copyright the BizCath contributors.
//
// Section 9.1: light, mid and dark feelings. "not sure" has no tone.
import '../models/feeling.dart';

int? toneOf(Feeling? feeling) => switch (feeling) {
  Feeling.calm || Feeling.hopeful || Feeling.content => 1,
  Feeling.tired || Feeling.wired => 2,
  Feeling.anxious || Feeling.low => 3,
  Feeling.notSure || null => null,
};
