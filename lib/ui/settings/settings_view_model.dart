// Copyright the BizCath contributors.
import 'package:flutter/foundation.dart';

import '../../app/day_clock.dart';
import '../../data/repositories/clock_repository.dart';
import '../../data/repositories/data_repository.dart';
import '../../data/repositories/device_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/feeling.dart';
import '../steady/steady_view_model.dart' show helplineAddress;

/// Screen M.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required this._clock,
    required this._settings,
    required this._data,
    required this._device,
  }) {
    _settings.addListener(notifyListeners);
  }

  final ClockRepository _clock;
  final SettingsRepository _settings;
  final DataRepository _data;
  final DeviceRepository _device;

  AppSettings get settings => _settings.current;

  /// "not sure" is always offered, so it cannot be hidden.
  List<Feeling> get hideable => [
    for (final feeling in Feeling.values)
      if (feeling != Feeling.notSure) feeling,
  ];

  Future<void> change(AppSettings changed) => _settings.save(changed);

  /// Returns false, changing nothing, if the evening would not be later than
  /// the morning reminder.
  Future<bool> setTimes({int? morningMinutes, int? eveningMinutes}) async {
    final changed = settings.copyWith(
      morningMinutes: morningMinutes,
      eveningMinutes: eveningMinutes,
    );
    if (!eveningIsAfterMorning(
      changed.morningMinutes,
      changed.eveningMinutes,
    )) {
      return false;
    }
    await change(changed);
    return true;
  }

  Future<void> setFeelingShown(Feeling feeling, bool shown) {
    final hidden = {...settings.hiddenFeelings};
    shown ? hidden.remove(feeling) : hidden.add(feeling);
    return change(settings.copyWith(hiddenFeelings: hidden));
  }

  Future<void> export() => _data.shareExport(_clock.now());

  Future<void> deleteEverything() => _data.deleteEverything();

  Future<bool> openHelpline() => _device.openLink(helplineAddress);

  @override
  void dispose() {
    _settings.removeListener(notifyListeners);
    super.dispose();
  }
}
