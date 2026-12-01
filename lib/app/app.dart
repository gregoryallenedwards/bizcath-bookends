// Copyright the BizCath contributors.
import '../l10n/app_localizations.dart';
import '../l10n/strings.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/debug/debug_view_model.dart';
import '../ui/kitchen/kitchen_view_model.dart';
import 'dependencies.dart';
import 'launch_route.dart';
import 'router.dart';
import 'routes.dart';
import 'system_sync.dart';
import 'theme.dart';

class BookendsApp extends StatefulWidget {
  const BookendsApp({super.key, required this.dependencies});

  /// Already loaded.
  final Dependencies dependencies;

  @override
  State<BookendsApp> createState() => _BookendsAppState();
}

class _BookendsAppState extends State<BookendsApp> {
  late final Dependencies _deps = widget.dependencies;
  late final KitchenViewModel _today = KitchenViewModel(
    clock: _deps.clock,
    days: _deps.days,
    visits: _deps.visits,
    away: _deps.away,
    settings: _deps.settings,
    focus: _deps.focus,
  );
  late final DebugViewModel _debug = DebugViewModel(
    clock: _deps.clock,
    days: _deps.days,
    visits: _deps.visits,
    settings: _deps.settings,
    data: _deps.data,
    reminders: _deps.reminders,
    widgets: _deps.widgets,
  );
  late final GoRouter _router = buildRouter(
    dependencies: _deps,
    todayViewModel: _today,
    debugViewModel: _debug,
    debugMenuEnabled: kDebugMode,
  );

  late final SystemSync _sync = SystemSync(_deps);
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<String>? _requests;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _deps.focus.check();
        _sync.sync();
      },
    );
    _sync.start();
    _requests = _deps.widgets.requestedRoutes.listen(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final route = await _deps.widgets.takeLaunchRoute();
      if (!mounted) return;
      if (route != null) {
        _open(route);
      } else if (_deps.focus.current != null) {
        // Reopened with a session under way: show the time left, or the end.
        _router.push(Routes.focus);
      }
    });
  }

  /// A tap on a reminder or widget.
  void _open(String requested) {
    if (!_deps.settings.current.firstRunDone) return;
    final route = launchRouteFor(
      requested,
      today: _today.today,
      state: _today.state,
    );
    if (_router.state.uri.toString() == route) return;
    _router.go(Routes.today);
    if (route == Routes.today) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) _router.push(route);
      })
      ..scheduleFrame();
  }

  @override
  void dispose() {
    _requests?.cancel();
    _lifecycle.dispose();
    _sync.stop();
    _router.dispose();
    _debug.dispose();
    _today.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: strings.appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: dayTheme,
      routerConfig: _router,
    );
  }
}
