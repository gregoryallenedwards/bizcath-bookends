// Copyright the BizCath contributors.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/lines/lines_screen.dart';
import '../ui/lines/lines_view_model.dart';
import '../ui/look_back/day_detail_screen.dart';
import '../ui/look_back/day_detail_view_model.dart';
import '../ui/look_back/look_back_screen.dart';
import '../ui/look_back/look_back_view_model.dart';
import '../ui/settings/about_screen.dart';
import '../ui/settings/about_view_model.dart';
import '../ui/settings/settings_screen.dart';
import '../ui/settings/settings_view_model.dart';
import 'dependencies.dart';

/// Builds Look back, Lines, Settings and the screens under them.
class TabScreens {
  TabScreens(this._deps, this._debugBuild);

  final Dependencies _deps;
  final bool _debugBuild;

  Widget lookBack() => LookBackScreen(
    createViewModel: () =>
        LookBackViewModel(clock: _deps.clock, days: _deps.days),
  );

  Widget day(GoRouterState state) => DayDetailScreen(
    createViewModel: () => DayDetailViewModel(
      days: _deps.days,
      lines: _deps.lines,
      steady: _deps.steady,
      date: DateTime.parse(state.uri.queryParameters['date']!),
    ),
  );

  Widget lines() => LinesScreen(
    createViewModel: () => LinesViewModel(
      clock: _deps.clock,
      days: _deps.days,
      lines: _deps.lines,
      settings: _deps.settings,
    ),
  );

  Widget settings() => SettingsScreen(
    createViewModel: () => SettingsViewModel(
      clock: _deps.clock,
      away: _deps.away,
      settings: _deps.settings,
      data: _deps.data,
      device: _deps.device,
      reminders: _deps.reminders,
    ),
  );

  Widget about() => AboutScreen(
    createViewModel: () =>
        AboutViewModel(device: _deps.device, debugBuild: _debugBuild),
  );
}
