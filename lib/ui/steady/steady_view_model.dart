// Copyright the BizCath contributors.
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';

import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/day_repository.dart';
import '../../data/repositories/device_repository.dart';
import '../../domain/models/feeling.dart';
import '../../domain/models/steady.dart';

final helplineAddress = Uri.parse('https://findahelpline.com');

/// Screen F.
class SteadyViewModel extends ChangeNotifier {
  SteadyViewModel({
    required this._clock,
    required this._days,
    required this._device,
  });

  final ClockRepository _clock;
  final DayRepository _days;
  final DeviceRepository _device;
  int _minutes = 3;

  int get minutes => _minutes;

  Feeling? get _morning =>
      _days.dayFor(dayDateOf(_clock.now()))?.morning?.checkIn.feeling;

  SteadyKind get suggested => switch (_morning) {
    Feeling.anxious || Feeling.wired => SteadyKind.breathe,
    Feeling.low || Feeling.tired => SteadyKind.ground,
    _ => SteadyKind.refocus,
  };

  String get suggestionText {
    final feeling = _morning;
    final first = strings.suggestedFirst(suggested.label);
    return feeling == null
        ? first
        : strings.feelingSuggested(feeling.label, first);
  }

  void setMinutes(int minutes) {
    _minutes = minutes;
    notifyListeners();
  }

  Future<bool> openHelpline() => _device.openLink(helplineAddress);
}
