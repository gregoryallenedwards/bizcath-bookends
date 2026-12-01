# Architecture

Flutter and Dart 3, Android first. The pattern is MVVM, following Flutter's
architecture guide.

```
lib/
  main.dart
  app/            routing, theme, Today state machine
  ui/<feature>/   <feature>_screen.dart + <feature>_view_model.dart
  domain/models/  plain immutable data, no Flutter imports
  data/
    repositories/ the source of truth
    services/     database, notifications, widget bridge, clock, export
test/             mirrors lib/
android/          including the native widget code
```

## Rules

- A view talks only to its view model.
- View models hold repositories privately.
- Only repositories use services.
- Models are plain and immutable.
- Each view model and repository has a test file.
- No file is longer than 400 lines.

## Words

Every word the app shows or speaks is in `lib/l10n/app_en.arb` or, for what
Android shows by itself, in `res/values/strings.xml`. Code reads them through
`strings` (`lib/l10n/strings.dart`); models hold no words, and
`lib/l10n/labels.dart` names their values. The debug menu is the exception.
`docs/WORDS.md` is made from the two lists and a test keeps it in step.
The generated `app_localizations*.dart` files, and the ARB list itself, are
exempt from the 400-line rule.

## Storage

Data is kept in a local database (drift). Repositories read it into memory at
start and write to the database before updating what they hold.
`lib/data/services/database.g.dart` is generated; it is exempt from the
400-line rule and is not edited by hand. Android backup is switched off.

## Phone features

Haptics, links and sharing go through services. Keeping the screen on,
notifications and widgets are handled by our own Android code, reached through
two small method channels in `MainActivity`; no notification or widget package
is used.

Dart decides what the main widget says and from when (`widgetTimeline`), and
the Android code only shows the entry that is current. Alarms are set again
after a reboot, an app update, and a change of clock or time zone.

Reminder alarms are windowed and may run up to 15 minutes late. Dart tells
Android which of today's moments are done, and a reminder for a done moment is
not shown. A focus session has no foreground service; its "Session done"
notification is scheduled with an exact alarm when it starts, and vibrates. The
exact-alarm permission is for that alone.

## Time

All time-of-day logic reads the time from `ClockService`, so the debug menu can
override it. A day runs from 04:00 to 03:59 local time.

## Privacy

The release build declares no `INTERNET` permission. Nothing leaves the phone.
(Debug and profile builds have it, because Flutter's development tools need it.)
