# Rules for AI agents

## Source of truth

- Build from `docs/SPEC.md`, `docs/DESIGN_LOG.md` and
  `docs/Bookends-Major-Screens.pdf` only.
- Do not research, download, open or describe other apps in this category, and
  do not use anything you remember about how any existing wellbeing, habit,
  meditation or quote app works. If something is unclear, ask the owner; do not
  fill the gap by imitating an existing app.

## Content

- All words are placeholders from the spec. Do not add quotes from memory.
- Everything visual is a wireframe. No art, illustrations, icons from other
  apps, fonts other than the system font, or sounds. No brand art.
- Screenshots go in pull requests only, and show only this app.

## Code

- Follow `ARCHITECTURE.md`.
- Dependencies must be open source under a permissive licence (MIT, BSD,
  Apache-2.0). No Google Play services, Firebase, analytics, crash reporters or
  ads.
- The release build declares no `INTERNET` permission.
- Each source file carries the line "Copyright the BizCath contributors."
- Before finishing: `dart format`, `flutter analyze` with no issues, and
  `flutter test` with everything passing.

## Process

- One branch and one pull request per milestone. The owner merges.
- Ask the owner before anything a new commit cannot undo: force-pushes,
  deleting branches, merging, publishing or spending money.

## Standing order: marketing evidence (owner, 2026-11-08)

This is a standing instruction, not a task and not a source of work. It does not authorize product changes, releases, publication, or contacting anyone.

When you add or materially change a user-visible feature, or finish something whose value cannot be shown by a commit alone (it needs a screenshot or recording to be understood), do this before closing the work:

1. Ask the owner, in the session, for permission to capture images or video of it. Do not capture anything without a clear yes.
2. If the owner agrees, capture from a real running build using synthetic demonstration data only. Keep secrets, personal, customer, account or production records, private repository names, notifications and unrelated desktop content out of every capture. Do not present mockups, simulations or edited composites as product footage; label them if they are used at all.
3. Append an entry to `docs/MARKETING_REPORT.md` (create it if missing) with: the date; the feature; the commits, files, tests or builds involved; what you directly verified, how, and in which environment; known limitations and platforms not covered; and for each capture its path, whether it is current and publishable, whether it is genuine product footage, and the app build or version it came from.
4. If the owner declines or defers, record "capture declined" or "capture deferred" in the entry. Do not ask again for the same feature unless asked.
5. **Commit and push `docs/MARKETING_REPORT.md` to `origin/main`** before closing the session. The weekly `marketing-pr` collector runs on Hetzner Linux and reads pushed `origin/main` commits only — uncommitted local marketing reports on a Mac are invisible to it.
6. Never publish, post or contact anyone for marketing from this repository's work. The `marketing-pr` repository collects these reports for editorial planning.

