// Copyright the BizCath contributors.
//
// The words for values in the models, which hold none of their own.
import '../domain/models/day_record.dart';
import '../domain/models/feeling.dart';
import '../domain/models/line.dart';
import '../domain/models/steady.dart';
import 'strings.dart';

extension FeelingWords on Feeling {
  String get label => switch (this) {
    Feeling.calm => strings.feelingCalm,
    Feeling.hopeful => strings.feelingHopeful,
    Feeling.content => strings.feelingContent,
    Feeling.tired => strings.feelingTired,
    Feeling.anxious => strings.feelingAnxious,
    Feeling.low => strings.feelingLow,
    Feeling.wired => strings.feelingWired,
    Feeling.notSure => strings.feelingNotSure,
  };
}

extension StrengthWords on Strength {
  String get label => switch (this) {
    Strength.aLittle => strings.strengthLittle,
    Strength.some => strings.strengthSome,
    Strength.aLot => strings.strengthLot,
  };
}

/// "calm", "calm · a little", or null when there is no feeling.
String? feelingLabel(Feeling? feeling, Strength? strength) {
  if (feeling == null) return null;
  return strength == null
      ? feeling.label
      : strings.feelingAndStrength(feeling.label, strength.label);
}

extension GoalOutcomeWords on GoalOutcome {
  String get label => switch (this) {
    GoalOutcome.did => strings.outcomeDid,
    GoalOutcome.partly => strings.outcomePartly,
    GoalOutcome.notToday => strings.outcomeNotToday,
  };
}

extension GoodKindWords on GoodKind {
  String get label => switch (this) {
    GoodKind.people => strings.goodPeople,
    GoodKind.rest => strings.goodRest,
    GoodKind.outside => strings.goodOutside,
    GoodKind.smallWin => strings.goodSmallWin,
    GoodKind.work => strings.goodWork,
    GoodKind.own => strings.goodOwn,
  };
}

extension EveningWords on Evening {
  /// The good thing in words: the typed text, or the chip that was tapped.
  String? get goodThing => switch (goodKind) {
    null => null,
    GoodKind.own => goodText,
    final kind => kind.label,
  };
}

extension SteadyKindWords on SteadyKind {
  String get label => switch (this) {
    SteadyKind.breathe => strings.breathe,
    SteadyKind.ground => strings.ground,
    SteadyKind.refocus => strings.refocus,
    SteadyKind.focus => strings.focusSession,
  };
}

extension BreathPhaseWords on BreathPhase {
  String get words => switch (this) {
    BreathPhase.breatheIn => strings.breatheIn,
    BreathPhase.holdIn || BreathPhase.holdOut => strings.breatheHold,
    BreathPhase.breatheOut => strings.breatheOut,
  };
}

extension BreathPatternWords on BreathPattern {
  String get label => switch (this) {
    BreathPattern.even => strings.patternEven,
    BreathPattern.longerOut => strings.patternLongerOut,
    BreathPattern.box => strings.patternBox,
  };
}

extension LineWords on Line {
  /// Shown under the line. A found quote reads "Author, Work, Year".
  String get attribution => switch (source) {
    LineSource.toast => strings.fromToast,
    LineSource.own => strings.ownLine,
    LineSource.found => strings.foundAttribution(author!, work!, year!),
  };

  String get shareText => strings.shareLine(text, attribution);
}
