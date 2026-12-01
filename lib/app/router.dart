// Copyright the BizCath contributors.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/debug/debug_screen.dart';
import '../ui/debug/debug_view_model.dart';
import '../ui/evening/evening_screen.dart';
import '../ui/evening/evening_view_model.dart';
import '../ui/first_run/first_run_screen.dart';
import '../ui/first_run/first_run_view_model.dart';
import '../ui/morning/morning_screen.dart';
import '../ui/morning/morning_view_model.dart';
import '../ui/shell/shell_screen.dart';
import '../ui/kitchen/kitchen_screen.dart';
import '../ui/kitchen/kitchen_view_model.dart';
import 'dependencies.dart';
import 'routes.dart';
import 'steady_routes.dart';
import 'tab_screens.dart';
import 'theme.dart';

GoRouter buildRouter({
  required Dependencies dependencies,
  required KitchenViewModel todayViewModel,
  required DebugViewModel debugViewModel,
  required bool debugMenuEnabled,
}) {
  final screens = TabScreens(dependencies, debugMenuEnabled);

  GoRoute page(String path, Widget Function(GoRouterState state) build) =>
      GoRoute(path: path, builder: (context, state) => build(state));

  return GoRouter(
    initialLocation: Routes.today,
    // Until the first run is done there is nowhere else to go.
    refreshListenable: dependencies.settings,
    redirect: (context, state) {
      final done = dependencies.settings.current.firstRunDone;
      final atFirstRun = state.matchedLocation == Routes.firstRun;
      return !done && !atFirstRun ? Routes.firstRun : null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => ShellScreen(
          navigationShell: navigationShell,
          todayViewModel: todayViewModel,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              page(
                Routes.today,
                (state) => ListenableBuilder(
                  listenable: todayViewModel,
                  builder: (context, _) => Theme(
                    data: todayViewModel.isDark ? eveningTheme : dayTheme,
                    child: KitchenScreen(viewModel: todayViewModel),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [page(Routes.lookBack, (state) => screens.lookBack())],
          ),
          StatefulShellBranch(
            routes: [page(Routes.lines, (state) => screens.lines())],
          ),
          StatefulShellBranch(
            routes: [page(Routes.settings, (state) => screens.settings())],
          ),
        ],
      ),
      page(Routes.about, (state) => screens.about()),
      page('/day', (state) => screens.day(state)),
      if (debugMenuEnabled)
        page(Routes.debug, (state) => DebugScreen(viewModel: debugViewModel)),
      page(
        Routes.firstRun,
        (state) => FirstRunScreen(
          createViewModel: () =>
              FirstRunViewModel(settings: dependencies.settings),
        ),
      ),
      page(
        Routes.morning,
        (state) => MorningScreen(
          createViewModel: () => MorningViewModel(
            clock: dependencies.clock,
            days: dependencies.days,
            visits: dependencies.visits,
            lines: dependencies.lines,
            settings: dependencies.settings,
            reminders: dependencies.reminders,
            drafts: dependencies.drafts,
          ),
        ),
      ),
      page(
        Routes.evening,
        (state) => Theme(
          data: eveningTheme,
          child: EveningScreen(
            createViewModel: () => EveningViewModel(
              clock: dependencies.clock,
              days: dependencies.days,
              visits: dependencies.visits,
              settings: dependencies.settings,
              drafts: dependencies.drafts,
            ),
          ),
        ),
      ),
      ...steadyRoutes(dependencies),
    ],
  );
}
