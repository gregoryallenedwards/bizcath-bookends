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
