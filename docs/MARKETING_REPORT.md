<!-- Copyright the BizCath contributors. -->
# Marketing report

Evidence for editorial planning, kept under the standing order in `AGENTS.md`.
Nothing here has been published or sent to anyone.

## 1 December 2026: answers after M4, and the focus session end (builds 6 and 7)

**Features**
- New first-run introduction; the evening goal shown in a card; a new note when
  the evening feeling is skipped.
- Own lines can be edited and deleted; Look back pages to earlier periods;
  "What we've noticed" names only what went with better days.
- "Show feeling and goal on widgets", off by default.
- No reminder for a moment already done that day.
- A focus session ends with a "Session done" notification that vibrates.

**Commits and files**
- `63f875c` (build 6) and `298de4c` (build 7), merged in pull request 5
  (`9051978`).
- Mainly `lib/ui/`, `lib/domain/rules/`, `lib/data/` and the Kotlin files under
  `android/app/src/main/kotlin/`.
- At `298de4c`: `flutter analyze` with no issues, 80 tests passing.

**Verified by the agent** (Android 15 emulator)
- Build 6 installed over build 5 with data kept; reminders skipped for a done
  moment and shown otherwise; widget text without feeling or goal by default.
- Build 7: a 15-minute focus session with the screen off and the device forced
  into deep idle. "Session done" arrived at the end time and vibrated once.
- 1 December: the screens in the captures below.

**Reported by the owner** (own phone; not observed by the agent)
- Build 6: the build number, editing and deleting own lines, Look back arrows and
  the widget setting worked. The focus session end gave no buzz (fixed in 7).
- Build 7: the focus session end buzzed, and the morning reminder arrived.

**Limitations and not covered**
- Wireframe prototype: placeholder words, no art. Android only.
- No captures of notifications, the vibration, home-screen widgets or the
  permission prompt.
- TalkBack not used. Build 7 not re-checked with the app's process killed.
- No buzz if the app is open on screen when a focus session ends.
- The exact-alarm permission needs review before any store build.

**Captures** (permission given by the owner, 1 December 2026)

All are genuine screenshots of a running app on the emulator, unedited, with
made-up data. Android's demo mode tidied the status bar, and the emulator clock
was moved to reach the evening and the next morning. They are kept outside git in
`marketing-captures/2026-12-01-build7/` on the owner's computer.

| File | Shows | Build (version 1.0.0) | Current | Publishable |
|---|---|---|---|---|
| `01-introduction.png` | First-run introduction | 7, release | yes | yes, if the owner chooses |
| `02-evening-goal-card.png` | Evening goal card | 7, release | yes | yes, if the owner chooses |
| `03-note-after-skipped-feeling.png` | Note after a skipped evening feeling | 7, release | yes | yes, if the owner chooses |
| `04-own-line-edit-delete.png` | Edit and Delete for an own line | 7, release | yes | yes, if the owner chooses |
| `05-widget-privacy-setting.png` | Widget setting, off | 7, release | yes | yes, if the owner chooses |
| `06-focus-session-running.png` | Focus session running | 7, release | yes | yes, if the owner chooses |
| `07-look-back-previous-week.png` | A previous week, 30 sample days | 7, debug | yes | no: debug banner |
| `08-what-we-have-noticed.png` | Month and "What we've noticed" | 7, debug | yes | no: debug banner |
