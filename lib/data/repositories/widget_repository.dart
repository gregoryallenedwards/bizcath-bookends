// Copyright the BizCath contributors.
import 'dart:convert';

import '../../domain/models/widget_entry.dart';
import '../services/platform_service.dart';

/// The home-screen widgets, and the screens they and the reminders ask for.
class WidgetRepository {
  WidgetRepository(this._platform);

  final PlatformService _platform;

  Future<void> publish(WidgetPlan plan) =>
      _platform.publishWidgets(jsonEncode(plan.toJson()));

  Future<void> refresh() => _platform.refreshWidgets();

  Future<String?> takeLaunchRoute() => _platform.takeRoute();

  Stream<String> get requestedRoutes => _platform.routes;
}
