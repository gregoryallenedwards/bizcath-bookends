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
400-line rule and is not edited by hand.

Deleted content is overwritten (SQLite `secure_delete`), and the file is
rewritten after "Delete everything" and after an upgrade. Nothing is backed up
to a cloud; the backup rules let the database move directly to the user's own
new phone (Android 9 and later).

Progress (the kitchen, windowsill and night sky of
`docs/CORE_LOOP_SPEC.md`) is never stored. Only counted visits are, in the
`visits` table, and `Progress.fromVisits` works the rest out from them.

Things under way (an unfinished morning or evening, a focus session) are kept
in the database too, so that closing the app loses nothing.

## Phone features

Haptics, links and sharing go through services. Keeping the screen on,
notifications and widgets are handled by our own Android code, reached through
two small method channels in `MainActivity`; no notification or widget package
is used.

Dart decides what the main widget says and from when (`widgetPlan`): dated
entries for 14 days, and what each later day says if the app is not opened.
The Android code shows what is current and wakes itself for the next change.
Alarms, including the end of a running focus session, are set again after a
reboot, an app update, and a change of clock or time zone. When things happen
is worked out in `Schedule.kt`, which touches nothing of Android; its checks
run with `cd android && ./gradlew app:scheduleTest`. They are a plain program,
because the usual test libraries are not under a licence this project takes.
Run them, and `docs/DEVICE_CHECKS.md`, before handing over a build.

After a week with no visit the reminders pause by themselves: Dart tells
Android the first day on which they stay quiet (`pausedFrom`), and Android
shows and sets nothing from then on. A visit or the Settings switch sends a new
day. `AwayRepository` works this out from the visits.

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
