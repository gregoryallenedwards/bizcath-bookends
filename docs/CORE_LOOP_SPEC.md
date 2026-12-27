# Toast & Cocoa: core loop prototype specification

For the builder. Clean side: this describes our own design. It changes the existing prototype
(`docs/SPEC.md`) into a core-loop prototype. Where this file and `docs/SPEC.md` differ, this file
wins. Items marked **(default)** are reasonable starting choices the owner may change later; build
them as written.

## 1. Purpose and rules

- Prove the core loop: daily visits with Toast and Cocoa, the weekly rewards, and the long-term
  garden, sky and kitchens. **No art.** Every state is shown as words.
- All words in this file are placeholders. Add any new ones to `docs/WORDS.md` as usual.
- The clean-room rules in `docs/SPEC.md` section 1 still apply: build from these documents only,
  and do not draw on any other app.

## 2. The loop in one paragraph

Once each morning you make Toast and tell Toast how you are; Toast encourages you and gives you a
line for the day. Once each evening you make Cocoa and tell Cocoa about your day; Cocoa reassures
you that everything is where it needs to be. Every day you visit counts towards the week: on
your 2nd and 4th days a small item arrives in your kitchen, and on your 5th day the week is a
success, an important item arrives and Toast and Cocoa celebrate with you. Each morning visit
grows Toast's current plant on the windowsill; each evening visit adds a star to Cocoa's night
sky. After four successful weeks in total you move to a better kitchen, and everything comes with
you. Nothing is ever lost, and missing days costs nothing.

## 3. Time

- A **day** runs from 04:00 to 03:59 local time (unchanged from `docs/SPEC.md`).
- A **week** runs from Monday 04:00 to the next Monday 03:59 local time.
- **Morning window:** from 04:00 until the user's evening time. **Evening window:** from the
  evening time until 03:59.
- If the morning visit wasn't done before the evening time, it is simply not offered that day.
- Time-zone changes use the new local time. There is no protection against changing the phone's
  clock.

## 4. The kitchen screen (replaces Today)

The home tab becomes **Kitchen**. It is text only, in this order:

```
[Greeting by clock time]

TOAST · [expression]          (morning window, visit not done)  → button "Make Toast"
COCOA · [expression]          (evening window, visit not done)  → button "Make Cocoa"
(otherwise: "Toast's done for today." / "Cocoa's done for today. Sleep well.")

YOUR KITCHEN
The small kitchenette (kitchen 1 of 5)
On the shelves: kettle, tea towel, egg cup
Brought with you: (none yet)

TOAST'S WINDOWSILL
Growing now: Mint, leafy (stage 3 of 5)
On the windowsill: Basil, Chives

COCOA'S NIGHT SKY
The Teaspoon: 4 of 7 stars
Constellations finished: The Kettle, The Slipper

THIS WEEK
3 days with Toast and Cocoa
Next: something new on day 4 · a special week at day 5
```

- "THIS WEEK" never says "missed", never shows which days were empty, and never shows a
  countdown. After day 5 it says "A special week. Anything more is a bonus."
- The bottom tabs become: Kitchen, Look back, Lines, Settings. "Breathe & focus" (the former
  daytime moment) stays reachable from the Kitchen screen as a button, always optional.

## 5. The morning visit: make Toast (once a day)

1. **Toast the bread.** Button "Toast the bread". Toast's expression changes from *sleepy* to
   *warm*.
2. **How are you?** Toast asks (rotating question from `docs/SPEC.md` section 14). Feelings chips
   and optional strength, as before. Optional, with Skip.
3. **Add butter.** Button "Add butter". Expression: *happy*. Toast replies to the feeling with
   one encouraging sentence (the per-feeling sentences in `docs/SPEC.md` 9.2, first sentence
   only).
4. **Add jam.** Button "Add jam". Expression: *beaming*. Toast gives the line for the day (line
   rules unchanged).
5. **Rewards.** One screen listing what happened, in this order, only the lines that apply:
   - "Your [plant] grew: now [stage name] (stage n of 5)." or "Your [plant] is fully grown and
     joins the windowsill. A new [next plant] seed is planted."
   - "Something new in the kitchen: [item]." (day 2 or 4 of the week)
   - The weekly celebration (section 8), if this visit made day 5.
   - The kitchen move (section 11), if it happened.
6. Button "Have a good day" → Kitchen.

- No goal and no "one small thing" step. Toast's sentence may mention a tiny act of care, but
  nothing is tracked or asked about later.
- Leaving before the end keeps the visit as a draft (as now). A visit only **counts** when the
  rewards screen is reached.

## 6. The evening visit: make Cocoa (once a day)

1. **Warm the milk.** Expression: *cool* → *warming*.
2. **How are you now?** Cocoa asks (rotating, `docs/SPEC.md` section 14). Feelings chips, with
   this morning's answer shown beside them, as before. Optional, with Skip.
3. **Stir it in.** Expression: *warm*.
4. **One good thing?** Optional, kinds or own words, as before.
5. **Add cream and a marshmallow.** Expression: *cosy*. Cocoa says the closing words (rotating
   goodnight lines, `docs/SPEC.md` section 14).
6. **Rewards** screen, as in 5.5, with:
   - "A new star in [constellation] ([n] of 7)." If the user wrote a good thing, add it under
     the star: "This star: [good thing]." If the star completes the constellation: "[Name] is
     complete. A new constellation begins: [next name]."
   - Kitchen item, celebration and kitchen move as applicable.
7. Button "Goodnight" → Kitchen (night state).

- "Did it happen?" and the note for Toast are removed, because there is no goal and the
  characters don't write to each other.

## 7. What counts

- A **visit counts** when its rewards screen is reached.
- A **day counts** for the week if a morning or an evening visit counted that day. Two visits in
  one day still make one day.
- **Toast's plant** grows one stage per counted morning visit (at most one per day).
- **Cocoa's sky** gains one star per counted evening visit (at most one per day).

## 8. The week

| Days counted this week | What happens (at the end of the visit that reaches it) |
|---|---|
| 1 | Nothing extra. |
| 2 | A small item arrives. |
| 3 | Nothing extra. |
| 4 | A small item arrives. |
| 5 | **A special week.** An important item arrives, and the celebration shows: both characters with their happiest expressions and one line each (Toast: "Five days! Look at us."; Cocoa: "What a lovely week. Thank you for coming."). The week counts towards the next kitchen. |
| 6, 7 | Plant and star only. "THIS WEEK" shows "A special week. Anything more is a bonus." |

- On Monday at 04:00 the count returns to 0. Nothing else changes.
- Celebrations happen once per week, at day 5.

## 9. Kitchen items

- Each kitchen has its own lists: **8 small items** and **4 important items** (section 13).
- Small items are given in list order. When a kitchen's small list is used up, small items come
  from the **"Little extras"** list in order, cycling forever (a repeat is fine: "another jam
  jar").
- Important items are given in list order; the 4th important item in a kitchen triggers the move
  (section 11).
- Items never disappear. Each item records the kitchen and the week it arrived in.

## 10. Toast's windowsill and Cocoa's night sky

**Plants (default):** 5 stages: *seed, sprout, leafy, budding, in flower*. A plant starts as a
seed (stage 1 of 5) and grows one stage per counted morning, so it reaches *in flower* on its 4th
counted morning (owner's decision), then joins the windowsill and the next plant in the list is
planted as a seed. Plants never wilt; an untended plant just stays at its stage.
Plant list, in order, cycling: Basil, Mint, Chives, Parsley, Thyme, Rosemary, Lavender,
Chamomile, Geranium, Sunflower. After the first cycle, names repeat with "II", "III".

**Stars (default):** 7 stars make a constellation. Constellation names, in order, cycling: The
Teaspoon, The Kettle, The Slipper, The Open Door, The Jam Jar, The Warm Hands, The Long Table,
The Window Seat, The Lantern, The Bread Loaf, The Armchair, The Little Boat. After the first
cycle, names repeat with "II", "III". Stars never fade. The night sky is the same sky in every
kitchen.

## 11. Kitchens

- After **4 special weeks in total** (not in a row), at the end of the visit that completes the
  4th, the rewards screen says: "Time for a new kitchen: [next kitchen]. Everything comes with
  you." The Kitchen screen then shows the new kitchen; earlier items are listed under "Brought
  with you".
- Kitchens (default), in order:
  1. The small kitchenette: "a two-ring hob, one window, one chair"
  2. The bright kitchen: "a bigger window and a table for two"
  3. The cottage kitchen: "a deep sink and a painted dresser"
  4. The garden kitchen: "a door that opens onto a little garden"
  5. The big warm kitchen: "a range cooker and a long table"
- After kitchen 5, special weeks keep bringing important items from the "Keepsakes" list
  (section 13), cycling, and there is no further move.

## 12. If the user doesn't interact

| Situation | What happens |
|---|---|
| Misses a morning or evening | Nothing. No plant growth or star for that visit. No message about it. |
| Misses days in a week | The week simply has fewer days. Fewer than 2 days: no items that week. Fewer than 5: no special week. Nothing is said. |
| A week ends below 5 | Monday starts a fresh week. Items, plants, stars and kitchens are untouched. No message. |
| Away for a long time | Everything is exactly as it was. On return, Toast or Cocoa says "There you are. Good to see you." (once), never how long it's been. |
| No visit for 7 days in a row (default) | Reminders pause automatically. Settings shows "Reminders paused while you were away", with a switch to resume. They resume by themselves at the next visit. |
| Starts a visit, doesn't finish | Kept as a draft until the window ends (as now). An unfinished visit doesn't count. |
| Delete everything | All progress, items, plants, stars and kitchens go; back to first run (as now). |

There are never notifications other than the two daily reminders (and focus-session ones), and
no wording anywhere that mentions missing, losing, breaking or catching up.

## 13. Item lists (placeholders)

| Kitchen | Small items (8, in order) | Important items (4, in order) |
|---|---|---|
| 1. Small kitchenette | kettle, tea towel, egg cup, jam jar, wooden spoon, sugar bowl, toast rack, salt and pepper | a proper toaster, a milk pan, a cushion for the chair, a little radio |
| 2. Bright kitchen | fruit bowl, honey pot, bread bin, measuring jug, oven gloves, a second mug, a spice rack, a biscuit tin | a teapot, a rug, a wall clock, a bookshelf of cookbooks |
| 3. Cottage kitchen | butter dish, cake stand, cheese board, a jug of flowers, a recipe card box, a tea caddy, a hook for aprons, a striped apron | a painted dresser, a rocking chair, a pantry door, a window seat |
| 4. Garden kitchen | watering can, flower pot, garden gloves, a basket, a bird feeder, a string of bunting, a pinboard, a doormat | a bench by the door, a herb planter, an outdoor lamp, a little greenhouse |
| 5. Big warm kitchen | candlesticks, a fruit press, a bread board, a pie dish, a gravy boat, a soup tureen, a big jug, a cake tin | a long table, a range cooker, an armchair by the fire, a grandfather clock |

**Little extras** (cycling): another jam jar, a new tea towel, a fresh loaf, a pot of honey, a
bag of marshmallows, a new candle, a postcard for the pinboard, a pair of slippers by the door.

**Keepsakes** (cycling, after kitchen 5): a photo frame, a patchwork quilt, a music box, a
snow globe, a hand-written recipe, a vase of sunflowers.

## 14. What happens to the rest of the prototype

| Prototype part | In the core-loop prototype |
|---|---|
| Today tab | Replaced by Kitchen (section 4). |
| Goal of the day, "Did it happen?" | Removed. |
| Notes between Toast and Cocoa | Removed. Lines → Notes tab removed. |
| Morning line, saved and own lines | Kept. |
| Feelings check-ins | Kept, inside the visits. |
| Look back | Kept as is (default). |
| Daytime moment | Kept, labelled "Breathe & focus" (placeholder name). Never counts towards anything. |
| Reminders | Two, as now, plus the pause rule in section 12. Wording: morning "Toast's ready when you are."; evening "Cocoa's warming up." |
| Widgets | Show the Kitchen state in words: whose turn it is, the plant, the stars, the week. Feeling only if the widget privacy switch is on (as now). |

## 15. Data

- Store each **counted visit**: day, morning or evening, completed-at time, and the good thing
  for evenings (if any).
- **All progress is calculated from the list of counted visits and the content lists:** week
  counts, items, plants and stages, stars and constellations, kitchens. Store nothing that could
  drift out of step; if stored for speed, it must be rebuildable from the visits.
- Migration from the existing prototype: past days with a completed morning or evening count as
  visits, so existing users start with the progress they earned.

## 16. Debug menu additions

- Add a counted morning or evening visit for the current or a chosen day.
- Simulate "N days pass" with a chosen pattern (every day / mornings only / evenings only / every
  other day / none).
- Jump to the next Monday.
- Show the full calculated state as text (all counts, lists and next rewards).
- All of these act on preview data unless "Use real data" is switched on, consistent with
  `docs/SPEC.md` section 15.

## 17. Acceptance

The core-loop prototype is done when, on the phone and in tests:
1. A morning visit toasts, butters and jams Toast in steps, with expressions changing in words,
   and shows the right rewards.
2. An evening visit warms, stirs and tops Cocoa, adds a star (with the good thing under it when
   given), and shows the right rewards.
3. Over a simulated week: items on days 2 and 4, the special week and celebration on day 5, plant
   and star only on days 6–7, and a clean reset on Monday.
4. Over simulated months: plants complete and cycle, constellations complete and cycle, and the
   4th special week moves you to the next kitchen with everything listed under "Brought with
   you"; after kitchen 5, keepsakes arrive.
5. Every row of section 12 behaves as written, including the reminder pause and resume.
6. Rebuilding all progress from the stored visits gives the same state.
7. No screen, notification or widget contains the words "missed", "lost", "broke", "streak" or
   "catch up".
