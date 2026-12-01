// Copyright the BizCath contributors.
//
// Section 9.2 of the spec.
import '../../l10n/strings.dart';
import '../models/feeling.dart';

class FeelingReply {
  const FeelingReply(this.sentence, this.suggestions);

  final String sentence;
  final List<String> suggestions;
}

FeelingReply replyFor(Feeling? feeling) => switch (feeling) {
  Feeling.calm || Feeling.content => FeelingReply(strings.replyCalm, [
    strings.suggestCalm1,
    strings.suggestCalm2,
    strings.suggestCalm3,
  ]),
  Feeling.hopeful => FeelingReply(strings.replyHopeful, [
    strings.suggestHopeful1,
    strings.suggestHopeful2,
    strings.suggestHopeful3,
  ]),
  Feeling.tired => FeelingReply(strings.replyTired, [
    strings.suggestTired1,
    strings.suggestTired2,
    strings.suggestTired3,
  ]),
  Feeling.anxious || Feeling.wired => FeelingReply(strings.replyEdgy, [
    strings.suggestEdgy1,
    strings.suggestEdgy2,
    strings.suggestEdgy3,
  ]),
  Feeling.low => FeelingReply(strings.replyLow, [
    strings.suggestLow1,
    strings.suggestLow2,
    strings.suggestLow3,
  ]),
  Feeling.notSure || null => FeelingReply(strings.replyUnsure, [
    strings.suggestUnsure1,
    strings.suggestUnsure2,
    strings.suggestUnsure3,
  ]),
};
