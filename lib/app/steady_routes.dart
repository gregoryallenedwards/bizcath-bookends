// Copyright the BizCath contributors.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/steady/breathe_screen.dart';
import '../ui/steady/breathe_view_model.dart';
import '../ui/steady/focus_screen.dart';
import '../ui/steady/focus_view_model.dart';
import '../ui/steady/ground_screen.dart';
import '../ui/steady/ground_view_model.dart';
import '../ui/steady/refocus_screen.dart';
import '../ui/steady/refocus_view_model.dart';
import '../ui/steady/steady_screen.dart';
import '../ui/steady/steady_view_model.dart';
import 'dependencies.dart';
import 'routes.dart';
import 'theme.dart';

List<GoRoute> steadyRoutes(Dependencies deps) {
  BreatheViewModel breath(Duration? length, {bool record = false}) =>
      BreatheViewModel(
        clock: deps.clock,
        settings: deps.settings,
        device: deps.device,
        steady: record ? deps.steady : null,
        length: length,
      );

  int minutes(GoRouterState state) =>
      int.tryParse(state.uri.queryParameters['minutes'] ?? '') ?? 3;

  GoRoute page(String path, Widget Function(GoRouterState state) build) =>
      GoRoute(path: path, builder: (context, state) => build(state));

  return [
    page(
      Routes.steady,
      (state) => SteadyScreen(
        createViewModel: () => SteadyViewModel(
          clock: deps.clock,
          days: deps.days,
          device: deps.device,
        ),
      ),
    ),
    page(
      '/steady/breathe',
      (state) => BreatheScreen(
        createViewModel: () =>
            breath(Duration(minutes: minutes(state)), record: true),
      ),
    ),
    // The single breath on screen J, in the evening colours.
    page(
      Routes.breath,
      (state) => Theme(
        data: eveningTheme,
        child: BreatheScreen(createViewModel: () => breath(null)),
      ),
    ),
    page(
      '/steady/ground',
      (state) => GroundScreen(
        createViewModel: () => GroundViewModel(
          clock: deps.clock,
          steady: deps.steady,
          minutes: minutes(state),
        ),
      ),
    ),
    page(
      '/steady/refocus',
      (state) => RefocusScreen(
        createViewModel: () => RefocusViewModel(
          clock: deps.clock,
          days: deps.days,
          steady: deps.steady,
          minutes: minutes(state),
          createBreath: breath,
        ),
      ),
    ),
    page(
      Routes.focus,
      (state) => FocusScreen(
        createViewModel: () => FocusViewModel(
          clock: deps.clock,
          days: deps.days,
          settings: deps.settings,
          steady: deps.steady,
          device: deps.device,
          reminders: deps.reminders,
          createBreath: breath,
        ),
      ),
    ),
  ];
}
