// Copyright the BizCath contributors.
//
// Section 9.2 of the spec: Toast's reply to a feeling. Only the first
// sentence is used (docs/CORE_LOOP_SPEC.md section 5).
import '../../l10n/strings.dart';
import '../models/feeling.dart';

String replyFor(Feeling? feeling) => switch (feeling) {
  Feeling.calm || Feeling.content => strings.replyCalm,
  Feeling.hopeful => strings.replyHopeful,
  Feeling.tired => strings.replyTired,
  Feeling.anxious || Feeling.wired => strings.replyEdgy,
  Feeling.low => strings.replyLow,
  Feeling.notSure || null => strings.replyUnsure,
};
