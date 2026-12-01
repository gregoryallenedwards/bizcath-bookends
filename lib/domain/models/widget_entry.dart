// Copyright the BizCath contributors.

/// What the main widget shows from a moment on.
class WidgetEntry {
  const WidgetEntry({
    required this.from,
    required this.title,
    required this.route,
    this.cocoa = false,
    this.body = '',
    this.footer = '',
  });

  /// Local wall-clock time.
  final DateTime from;
  final bool cocoa;
  final String title;
  final String body;
  final String footer;
  final String route;

  Map<String, Object> toJson() => {
    // "yyyy-MM-ddTHH:mm", with no time zone.
    'from': from.toIso8601String().substring(0, 16),
    'who': cocoa ? 'cocoa' : 'toast',
    'dark': cocoa,
    'title': title,
    'body': body,
    'footer': footer,
    'route': route,
  };
}

/// What the main widget says: dated [entries], and what each later day says
/// when the app has not been opened to date them.
class WidgetPlan {
  const WidgetPlan({
    required this.entries,
    this.coveredUntil,
    this.eveningMinutes,
    this.laterMorning,
    this.laterEvening,
  });

  final List<WidgetEntry> entries;

  /// The first moment the entries say nothing about.
  final DateTime? coveredUntil;
  final int? eveningMinutes;
  final WidgetEntry? laterMorning;
  final WidgetEntry? laterEvening;

  Map<String, Object?> toJson() => {
    'entries': [for (final entry in entries) entry.toJson()],
    'coveredUntil': coveredUntil?.toIso8601String().substring(0, 16),
    'eveningMinutes': eveningMinutes,
    'laterMorning': laterMorning?.toJson(),
    'laterEvening': laterEvening?.toJson(),
  };
}
