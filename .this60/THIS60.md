# This60 Primer

This repository is managed using the `.this60` format. This format extracts actionable tasks out of freeform documents and isolates them into a machine-readable, app-renderable format, while leaving reference documentation intact.

## The 5 Buckets of Content Classification

When converting a repository to This60, observe the following rules:

1. **Pure todo list**: A file that is nothing but tasks.
   - Action: Convert every item into a `.this60/<list>.md` file.
   - Archive: YES. Move the original file to `.this60/_archive/`.

2. **Mixed file**: Todos embedded in prose or notes.
   - Action: Extract only the actionable lines into `.this60` tasks. Add a `src:` pointer on the extracted task pointing back to the original file.
   - Archive: NO. Leave the original file in place as reference.

3. **Reference / spec doc**: E.g., `DESIGN.md`, a build spec, a README.
   - Action: DO NOT turn into tasks. Leave in place. Link from related tasks via the `ref:` pointer.
   - Archive: NO.

4. **Asset folder**: A task's folder of subfolders, docs, or images.
   - Action: Leave untouched. Point the task at it via the `ref:` pointer. Never inline binaries into markdown.
   - Archive: NO.

5. **Sub-project**: A folder that is itself a self-contained project with its own todos.
   - Action: Add ONE parent task for the sub-project to `.this60/main.md`, then add its todos to the
     same `main.md`, each with `parent:<parent task id>` (see "Sub-projects" below). Do not create a
     separate list file for it.
   - Archive: Archive its pure todo lists into `.this60/_archive/`.

## Task Line Format (read this before authoring any `.this60` task)

Every task is a **single line**: a Markdown checkbox, the title, then **one HTML
comment** holding the metadata as space-separated `key:value` pairs. The app
parses this exact shape — get it wrong and the task will not render or will be
corrupted on the next edit.

```
- [ ] Task title  <!-- id:UUID start_date:ISO created:ISO category:STRING priority:ENUM tags:TAG1,TAG2 desc:TEXT -->
- [x] Finished task  <!-- id:UUID start_date:ISO created:ISO -->
```

**Hard rules (enforced by the parser):**

- **One line per task.** The `- [ ]` / `- [x]` checkbox must be at the start of
  the line, the `<!-- ... -->` comment at the end. Do not wrap a task across lines.
- **`id:` is required and must be a unique UUID.** It is the task's stable
  identity — every edit, reorder, completion, and delete the app performs matches
  tasks **by `id:`**. Two tasks with the same id (or a missing id) will corrupt
  each other: editing one rewrites the other, and deleting one removes both.
- **`start_date:` controls which time view a task appears in** (Now / Today /
  Upcoming), as an ISO-8601 timestamp. A task with **no `start_date:` is treated
  as backlog** and appears in no time view. Use a far-future date
  (e.g. `2100-01-01T00:00:00.000`) to deliberately park an item in the backlog.
- **All field values except `desc:` must be a single token with no spaces.**
  `category:`, `priority:`, `tags:`, `parent:`, `url:`, `src:`, `ref:`,
  `mode:`, `stub:` each stop at the first space. `tags:` is comma-separated with **no
  spaces** (`tags:ui,backend`, never `tags:ui, backend`).
- **`desc:` must be the LAST field in the comment.** Its value is greedy and
  captures everything to the end of the comment, so any field placed after `desc:`
  will be swallowed into the description and silently lost. Escape `-->` inside a
  description as `--\>` and newlines as `\n`.
- Omit optional fields entirely when empty — don't write `category:` with a blank value.
- **Keep every metadata key you do not recognise.** When you rewrite a task line,
  copy any unfamiliar `key:value` token through unchanged, before `desc:`. Newer
  app versions add keys (such as `notify:true`), and dropping one loses the user's setting.
- **Completed tasks may be archived.** When a list grows past 512 KB the app moves
  its completed tasks to `.this60/_archive/<list>-completed.md` (then `-completed-2.md`, …).
  That is expected: don't move them back, and look there for old completed tasks.

**Recognised fields:**

- `id:` (required, UUID), `start_date:` (ISO), `created:` (ISO)
- `category:STRING`, `priority:high|medium|low|unprioritized`, `tags:T1,T2`
- `mode:code|cowork` (how the task is worked; default `code`)
- `stub:true` (work-in-progress marker; stub tasks cannot be dispatched to an agent)
- `goal:true` (marks the task as a goal; the app's Now view can filter to goals only)
- `notify:true` (the user asked to be reminded at this task's `start_date:`; keep it as is)
- `url:`, `src:path/to/file.md#123` (provenance / idempotency ledger),
  `ref:path/to/docs/` (reference doc or asset folder a task depends on — buckets 3 and 4)
- `parent:TASK_ID` (dependency link: this task is **blocked** behind the task
  with that id in the **same list**. Blocked tasks are hidden from every time
  view until the parent is completed or deleted, then surface by their own
  `start_date:`. Chain tasks by pointing each at the one before it. When the
  app completes a parent it re-parents the children to the parent's own
  `parent:` — the "splice" — so complete a mid-chain task without fear. A
  `parent:` id that doesn't exist in the list blocks nothing.)
- `desc:` (free text, **must be last**)

Example:
`- [ ] Wire up export panel  <!-- id:UUID start_date:2026-07-01T09:00:00.000 priority:high category:ui src:TODO.md#42 ref:designs/export/ -->`

## Sub-projects — use `parent:`, not separate lists

Group a sub-project's tasks under one parent task **in the same file**, using
`parent:` links. Keep everything in `.this60/main.md`; the app reads only that
file for its time views.

Example in `.this60/main.md`:
```
- [ ] Match-3 article series  <!-- id:P-UUID start_date:2026-07-01T09:00:00.000 -->
- [ ] Draft the outline  <!-- id:A-UUID start_date:2026-07-01T09:00:00.000 parent:P-UUID -->
- [ ] Write section one  <!-- id:B-UUID start_date:2026-07-02T09:00:00.000 parent:A-UUID -->
```

**`portal:` is retired.** Older repos may still have tasks with a `portal:<list>`
token pointing at another `.this60/<list>.md` file. Do not write new ones. Leave
existing ones as they are: the app has a one-time converter (Repo Agent Setup)
that moves the linked list's tasks into the parent's file as `parent:` children
and removes the token.

The app does not move tasks between files for you; to relocate a task, remove its
line from one `.this60/*.md` file and add it to another.
