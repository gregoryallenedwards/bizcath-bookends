# Words

Every word the app shows or speaks, except the debug menu. All of it is
placeholder wording until the wording pass. "Source" says where a string
came from: the spec, the screens PDF, or the builder.

Made from `lib/l10n/app_en.arb` and `android/app/src/main/res/values/strings.xml`;
do not edit by hand (see `test/l10n/words_test.dart`).

## App (`lib/l10n/app_en.arb`)

### Names and common

| Key | Where | Source | English |
|---|---|---|---|
| `appName` | App name, About, licences | spec | BizCath Bookends |
| `aboutAppRow` | Settings row opening About | PDF | About Bookends |
| `toastBadge` | Label on Toast's figure (app) | spec | TOAST |
| `cocoaBadge` | Label on Cocoa's figure (app) | spec | COCOA |
| `toastAnnouncement` | Screen reader: Toast's figure | spec | Toast, the morning character |
| `cocoaAnnouncement` | Screen reader: Cocoa's figure | spec | Cocoa, the evening character |
| `next` | Buttons that go on | spec | Next |
| `skip` | Skip on screen I, Refocus and the breather | spec | Skip |
| `done` | End of Ground and Breathe | spec | Done |
| `stop` | Breathe and Focus session | spec | Stop |
| `pause` | Breathe and Focus session | builder placeholder | Pause |
| `resume` | Breathe and Focus session | builder placeholder | Resume |
| `cancel` | Dialogs | builder placeholder | Cancel |
| `save` | Save a line; save an edited line | spec | Save |
| `saved` | A line already saved | spec | Saved |
| `share` | Share a line | spec | Share |
| `later` | Items not built yet | spec | later |
| `steady` | Floating button and screen title | spec | Steady |
| `backToToday` | End of Refocus and Focus session | builder placeholder | Back to Today |
| `backToSession` | Today, while a focus session is under way | spec | Back to your session |

### Tabs

| Key | Where | Source | English |
|---|---|---|---|
| `tabToday` | Bottom navigation; card and screen titles | spec | Today |
| `tabLookBack` | Bottom navigation and title | spec | Look back |
| `tabLines` | Bottom navigation and title | spec | Lines |
| `tabSettings` | Bottom navigation and title | spec | Settings |

### First run

| Key | Where | Source | English |
|---|---|---|---|
| `welcomeStep` | First run title | builder placeholder | Welcome · {step} of 3 |
| `introToast` | First run 1, Toast | spec | Hi, I'm Toast. I'll see you each morning to ask how you are, and hand you a line for the day. If you like, we'll pick one small thing together. |
| `introCocoa` | First run 1, Cocoa | spec | And I'm Cocoa. I'll see you in the evening to ask how you are now. Whatever the day brings, we'll close it gently. |
| `timesQuestion` | First run 2 | builder placeholder | When would you like each moment? |
| `morning` | First run time row; day detail heading | spec | Morning |
| `evening` | First run time row; day detail heading | spec | Evening |
| `firstName` | First run 2 field | builder placeholder | Your first name (optional) |
| `notMedical` | First run 3 and About | spec | Bookends is not a medical or crisis service. |
| `goToToday` | First run 3 button | builder placeholder | Go to Today |
| `timesOrder` | First run and Settings: evening not later than morning | builder placeholder | Pick an evening time later than the morning reminder. |
| `saveFailed` | A morning or evening that could not be saved | spec | Couldn't save. Try again. |

### Today

| Key | Where | Source | English |
|---|---|---|---|
| `greetingMorning` | Today before the morning, before 12:00 | spec | Good morning |
| `greetingAfternoon` | Today before the morning, 12:00 to 16:59 | spec | Good afternoon |
| `greetingEvening` | Today before the morning, from 17:00 | spec | Good evening |
| `toastToday1` | Screen A, rotating | spec | Ready when you are. Today's going to go well. |
| `toastToday2` | Screen A, rotating | spec | Morning! Something good is on its way. |
| `toastToday3` | Screen A, rotating | spec | Here we go. A fresh day. |
| `toastToday4` | Screen A, rotating | spec | Good to see you. Let's start gently. |
| `toastToday5` | Screen A, rotating | spec | Today has room for you. |
| `startTheDay` | Screen A button | spec | Start the day with Toast |
| `cocoaLeftNote` | Screens A and B | spec | Cocoa left a note: “{note}” |
| `lastNight` | Screen A | spec | Last night you said: {feeling} |
| `daysShownUp` | Screen A card | spec | Days you showed up: {count} |
| `dateAndTime` | Date line on Today | spec | {time} · {date} |
| `toastIsCarrying` | Screen E card | spec | Toast is carrying |
| `noGoalTodayCard` | Screen E card with no goal | spec | No goal today |
| `feelingThisMorning` | Screen E card | spec | {feeling} this morning |
| `cocoaWillAsk` | Screen E, with a goal | spec | Cocoa will ask how it went this evening. |
| `needAMoment` | Screen E card and Steady widget | spec | Need a moment? |
| `needAMomentBody` | Screen E card | PDF | Breathe, ground yourself, or refocus |
| `cocoaEveningToday` | Today in the evening | spec | Cocoa's here. How are you now? |
| `talkToCocoa` | Today and widget in the evening | spec | Talk to Cocoa |
| `nightGoal` | Night summary | builder placeholder | Goal: {goal} |
| `nightGoodThing` | Night summary | builder placeholder | Good thing: {thing} |
| `nightNote` | Night summary | builder placeholder | Note for Toast: {note} |
| `noCheckIn` | Night summary, screen D, Look back list | builder placeholder | no check-in |
| `fromTo` | Night summary and Look back list | spec | {morning} → {evening} |

### Morning

| Key | Where | Source | English |
|---|---|---|---|
| `morningStep` | Screens B to D title | spec | Morning · {step} of 3 |
| `toastQuestion1` | Screen B, rotating | spec | Morning! How are you feeling? |
| `toastQuestion2` | Screen B, rotating | spec | How are you, this morning? |
| `toastQuestion3` | Screen B, rotating | spec | Before we start: how are you? |
| `toastQuestion4` | Screen B, rotating | spec | How's the start of your day? |
| `howStrongly` | Screens B and H | PDF | How strongly? {strength} |
| `optionalMark` | Screens B and H, no strength chosen | builder placeholder | (optional) |
| `clear` | Screens B and H, clears the strength | builder placeholder | Clear |
| `clearStrength` | Screen reader: the same button | builder placeholder | Clear strength |
| `whyField` | Screens B and H field | spec | A word about why (optional) |
| `skipForToday` | Screen B | spec | Skip for today |
| `suggestionPlain` | Screen C card, no feeling | builder placeholder | a suggestion |
| `suggestionFor` | Screen C card | PDF | suggested for {feeling} mornings |
| `another` | Screen C chip | spec | Another |
| `writeMyOwn` | Screens C chip | spec | Write my own |
| `oneSmallThing` | Screen C field | spec | One small thing |
| `noGoalButton` | Screen C button | spec | No goal today — that's fine |
| `oneForTheRoad` | Screen D, Toast | spec | One for the road. |
| `noGoal` | Screen D card with no goal | builder placeholder | no goal |
| `haveAGoodDay` | Screen D button | spec | Have a good day |

### Evening

| Key | Where | Source | English |
|---|---|---|---|
| `eveningStep` | Screens H to J title | spec | Evening · {step} of 3 |
| `cocoaQuestion1` | Screen H, rotating | spec | Evening. How are you feeling now? |
| `cocoaQuestion2` | Screen H, rotating | spec | There you are. How are you now? |
| `cocoaQuestion3` | Screen H, rotating | spec | The day's nearly done. How are you? |
| `cocoaQuestion4` | Screen H, rotating | spec | Come and sit. How are you feeling? |
| `goodnight1` | Screen J, Today and widget at night, rotating | spec | Everything is exactly where it needs to be. Goodnight. |
| `goodnight2` | Screen J, Today and widget at night, rotating | spec | The day is done, and that's enough. Goodnight. |
| `goodnight3` | Screen J, Today and widget at night, rotating | spec | Nothing left to do tonight. Rest well. |
| `goodnight4` | Screen J, Today and widget at night, rotating | spec | It all counts. Sleep well. |
| `goodnight5` | Screen J, Today and widget at night, rotating | spec | You can put the day down now. Goodnight. |
| `thisMorning` | Screen H card | PDF | This morning |
| `noCheckInThisMorning` | Screen H card with no morning | spec | No check-in this morning, and that's fine. |
| `skipForTonight` | Screen H | spec | Skip for tonight |
| `toastPassedOn` | Screen I, with a goal | spec | Toast passed this on from this morning: |
| `howDidItGo` | Screen I | spec | How did it go? |
| `outcomeDid` | Screen I chip, day detail | spec | Did it |
| `outcomePartly` | Screen I chip, day detail | spec | Partly |
| `outcomeNotToday` | Screen I chip, day detail | spec | Not today |
| `dayIsDone` | Screen I, after an answer | spec | Whatever happened, the day is done. That's fine. |
| `oneGoodThing` | Screen I | spec | One good thing from today? |
| `goodPeople` | Screen I chip and notes | spec | people |
| `goodRest` | Screen I chip and notes | spec | rest |
| `goodOutside` | Screen I chip and notes | spec | outside |
| `goodSmallWin` | Screen I chip and notes | spec | a small win |
| `goodWork` | Screen I chip and notes | spec | work |
| `goodOwn` | Screen I chip | spec | write my own |
| `goodField` | Screen I field | PDF | Write it (optional) |
| `noteForToastField` | Screen J field | spec | A note for Toast |
| `oneSlowBreath` | Screen J button and the breath's title | spec | One slow breath |
| `staysQuiet` | Screen J | spec | Bookends will stay quiet until morning. |
| `closeTheDay` | Screen J button | spec | Close the day |

### Notes between the characters

| Key | Where | Source | English |
|---|---|---|---|
| `noteNoName` | Notes: used when no first name was given | spec | They |
| `noteStoppedBy` | Cocoa's note, no evening feeling | spec | {name} stopped by tonight |
| `noteWasTonight` | Cocoa's note with a first name | spec | {name} was {feeling} tonight |
| `noteWereTonight` | Cocoa's note with no name | spec | {name} were {feeling} tonight |
| `noteAndDid` | Cocoa's note, goal done | spec | {start} and did {goal} |
| `noteAndPartly` | Cocoa's note, goal partly done | spec | {start} and partly did {goal} |
| `noteAndNot` | Cocoa's note, goal not today | spec | {start} and didn't get to {goal} |
| `noteGoodThing` | Cocoa's note | spec | Something good today: {thing} |
| `noteBeGentle` | End of Cocoa's note | spec | Be gentle with them in the morning. |
| `noteStartedIs` | Toast's note with a first name | spec | {name} started the day and is carrying {goal} |
| `noteStartedFeelingIs` | Toast's note with a first name and feeling | spec | {name} started the day {feeling} and is carrying {goal} |
| `noteStartedAre` | Toast's note with no name | spec | {name} started the day and are carrying {goal} |
| `noteStartedFeelingAre` | Toast's note with no name, with feeling | spec | {name} started the day {feeling} and are carrying {goal} |
| `noteNothing` | Toast's note with no goal | spec | nothing in particular |
| `noteLookAfter` | End of Toast's note | spec | Look after them tonight. |

### Feelings and strength

| Key | Where | Source | English |
|---|---|---|---|
| `feelingCalm` | Feeling chips and wherever a feeling is named | spec | calm |
| `feelingHopeful` | Feeling | spec | hopeful |
| `feelingContent` | Feeling | spec | content |
| `feelingTired` | Feeling | spec | tired |
| `feelingAnxious` | Feeling | spec | anxious |
| `feelingLow` | Feeling | spec | low |
| `feelingWired` | Feeling | spec | wired |
| `feelingNotSure` | Feeling | spec | not sure |
| `strengthLittle` | Strength slider | spec | a little |
| `strengthSome` | Strength slider | spec | some |
| `strengthLot` | Strength slider | spec | a lot |
| `feelingAndStrength` | Feeling with its strength | spec | {feeling} · {strength} |

### Toast's replies and suggestions

| Key | Where | Source | English |
|---|---|---|---|
| `replyCalm` | Screen C: calm or content | spec | Lovely. Let's keep it gentle. |
| `suggestCalm1` | Suggestion: calm or content | spec | a ten-minute walk |
| `suggestCalm2` | Suggestion: calm or content | spec | drink a glass of water now |
| `suggestCalm3` | Suggestion: calm or content | spec | tidy one small surface |
| `replyHopeful` | Screen C: hopeful | spec | Feeling hopeful? Here's something small to carry that along. |
| `suggestHopeful1` | Suggestion: hopeful | spec | start the thing you've been putting off, for five minutes |
| `suggestHopeful2` | Suggestion: hopeful | spec | message someone you like |
| `suggestHopeful3` | Suggestion: hopeful | spec | step outside at lunch |
| `replyTired` | Screen C: tired | spec | Tired is allowed. Let's keep it small. |
| `suggestTired1` | Suggestion: tired | spec | one early night |
| `suggestTired2` | Suggestion: tired | spec | a five-minute rest with eyes closed |
| `suggestTired3` | Suggestion: tired | spec | one easy meal |
| `replyEdgy` | Screen C: anxious or wired | spec | Let's give the day one steady thing. |
| `suggestEdgy1` | Suggestion: anxious or wired | spec | three slow breaths before each meeting |
| `suggestEdgy2` | Suggestion: anxious or wired | spec | write the worry down once |
| `suggestEdgy3` | Suggestion: anxious or wired | spec | a short walk |
| `replyLow` | Screen C: low | spec | Thanks for telling me. Something very small, then. |
| `suggestLow1` | Suggestion: low | spec | open a window |
| `suggestLow2` | Suggestion: low | spec | one shower |
| `suggestLow3` | Suggestion: low | spec | one kind message to yourself |
| `replyUnsure` | Screen C: not sure or no feeling | spec | That's fine. Here's an easy one. |
| `suggestUnsure1` | Suggestion: not sure or no feeling | spec | a glass of water |
| `suggestUnsure2` | Suggestion: not sure or no feeling | spec | a short walk |
| `suggestUnsure3` | Suggestion: not sure or no feeling | spec | one thing you'd like to finish |

### Lines

| Key | Where | Source | English |
|---|---|---|---|
| `toastLine1` | Toast's line | spec | Here is a fine place to start. |
| `toastLine2` | Toast's line | spec | Small steps still count. |
| `toastLine3` | Toast's line | spec | Today doesn't have to be perfect to be good. |
| `toastLine4` | Toast's line | spec | You've done hard days before. |
| `toastLine5` | Toast's line | spec | One thing at a time. |
| `toastLine6` | Toast's line | spec | Kindness counts, especially to yourself. |
| `toastLine7` | Toast's line | spec | The day is still wide open. |
| `toastLine8` | Toast's line | spec | Slow is still moving. |
| `toastLine9` | Toast's line | spec | You're allowed to take up space. |
| `toastLine10` | Toast's line | spec | Good things can be small. |
| `toastLine11` | Toast's line | spec | Rest is part of the work. |
| `toastLine12` | Toast's line | spec | Notice one nice thing today. |
| `toastLine13` | Toast's line | spec | You don't have to carry it all at once. |
| `toastLine14` | Toast's line | spec | Let today be simple. |
| `toastLine15` | Toast's line | spec | Breathe first, then decide. |
| `toastLine16` | Toast's line | spec | You can start again at lunch. |
| `toastLine17` | Toast's line | spec | It's fine to ask for help. |
| `toastLine18` | Toast's line | spec | Finished is good enough today. |
| `toastLine19` | Toast's line | spec | Today, just show up. |
| `toastLine20` | Toast's line | spec | Something good is on its way. |
| `foundLine` | The found-quote placeholder | spec | [found quote placeholder — to be sourced and checked] |
| `foundAuthor` | Found-quote attribution | spec | Author |
| `foundWork` | Found-quote attribution | spec | Work |
| `foundYear` | Found-quote attribution | spec | Year |
| `fromToast` | Under a line | spec | From Toast |
| `ownLine` | Under a user's line | builder placeholder | Your own line |
| `foundAttribution` | Under a found quote | spec | {author}, {work}, {year} |
| `shareLine` | Text handed to the share sheet | builder placeholder | {text} ⏎ — {attribution} |
| `linesSavedTab` | Lines tabs | spec | Saved |
| `linesOwnTab` | Lines tabs | spec | My own |
| `linesNotesTab` | Lines tabs | spec | Notes |
| `linesSavedEmpty` | Saved tab, empty | builder placeholder | Lines you save appear here. |
| `linesNotesEmpty` | Notes tab, empty | builder placeholder | Notes between Toast and Cocoa appear here. |
| `removeFromSaved` | Screen reader and tooltip on a saved line | builder placeholder | Remove from saved |
| `useMyLines` | My own tab switch | spec | Let Toast use my lines some mornings |
| `writeALine` | My own tab button | spec | + Write a line of my own |
| `newLineTitle` | Writing dialog | builder placeholder | A line of my own |
| `editLineTitle` | Editing dialog | builder placeholder | Edit my line |
| `add` | Writing dialog | builder placeholder | Add |
| `edit` | Own-line actions | spec | Edit |
| `delete` | Own-line actions and Delete everything | spec | Delete |
| `deleteLineTitle` | Confirm deleting a line | builder placeholder | Delete this line? |
| `keepIt` | Confirm deleting a line | builder placeholder | Keep it |
| `deleteLine` | Confirm deleting a line | builder placeholder | Delete line |
| `toastToCocoa` | A note's direction | builder placeholder | Toast to Cocoa |
| `cocoaToToast` | A note's direction | builder placeholder | Cocoa to Toast |

### Steady

| Key | Where | Source | English |
|---|---|---|---|
| `howLong` | Screen F | spec | How long have you got? |
| `minutes` | Length chips | spec | {count} min |
| `breathe` | Screen F row and day detail | spec | Breathe |
| `ground` | Screen F row, title and day detail | spec | Ground yourself |
| `refocus` | Screen F row, title and day detail | spec | Refocus |
| `focusSession` | Screen F row, title and day detail | spec | Focus session |
| `hintBreathe` | Screen F row | PDF | slow, guided |
| `hintGround` | Screen F row | PDF | notice five things |
| `hintRefocus` | Screen F row | PDF | settle, then back to it |
| `hintFocus` | Screen F row | builder placeholder | a stretch of work |
| `suggestedFirst` | Screen F suggestion | spec | {kind} is suggested first. |
| `feelingSuggested` | Screen F suggestion with a morning feeling | PDF | Feeling {feeling} this morning? {suggestion} |
| `needHelp` | Screen F link | spec | Need more help? Talk to someone now |
| `linkFailed` | A link that could not be opened | spec | Couldn't open the link. |
| `groundPrompt1` | Ground, 1 | builder placeholder | Notice five things you can see. |
| `groundPrompt2` | Ground, 2 | builder placeholder | Notice four things you can feel. |
| `groundPrompt3` | Ground, 3 | builder placeholder | Notice three things you can hear. |
| `groundPrompt4` | Ground, 4 | builder placeholder | Notice two things you can smell. |
| `groundPrompt5` | Ground, 5 | builder placeholder | Notice one thing you can taste. |
| `groundDone` | Ground, end | builder placeholder | That was all five. |
| `stepOf` | Ground and Refocus step label | spec | {step} of {total} |
| `comingBackTo` | Refocus question | spec | What are you coming back to? |
| `toastCarrying` | Refocus, with a goal | builder placeholder | Toast is carrying: {goal} |
| `somethingElse` | Refocus field | builder placeholder | Something else (optional) |
| `offYouGo` | Refocus end | spec | Off you go. |
| `chooseLength` | Focus session setup | spec | Choose a length |
| `backgroundSound` | Focus session switch | spec | Background sound |
| `workingOnField` | Focus session field | spec | What are you working on? (optional) |
| `start` | Focus session button | spec | Start |
| `progress` | Screen reader: focus session ring | builder placeholder | Progress |
| `niceWork` | Focus session end | spec | Nice work. That's done. |
| `stopSessionQuestion` | Back during a running focus session | spec | Stop the session? |
| `keepGoing` | Back during a running focus session | spec | Keep going |
| `breatheTitle` | Breathe title | spec | Breathe · {count} min |
| `breatheIn` | Breath words | spec | breathe in |
| `breatheHold` | Breath words | spec | hold |
| `breatheOut` | Breath words | spec | breathe out |
| `timeLeft` | Under the breath | spec | {time} left |
| `patternEven` | Breathe pattern | spec | Even |
| `patternLongerOut` | Breathe pattern | spec | Longer out |
| `patternBox` | Breathe pattern | spec | Box |
| `gentleHaptics` | Breathe switch | PDF | Gentle haptics |
| `soundOff` | Breathe, under the switch | PDF | Sound: off |

### Look back

| Key | Where | Source | English |
|---|---|---|---|
| `periodWeek` | Period chip | spec | Week |
| `periodMonth` | Period chip | spec | Month |
| `periodYear` | Period chip | spec | Year |
| `thisWeek` | Title for the current week | builder placeholder | This week |
| `weekSameMonth` | Week title within a month | spec | {from}–{to} {month} |
| `weekTwoMonths` | Week title across months | spec | {from} {fromMonth} – {to} {toMonth} |
| `titleAndYear` | Title in another year | spec | {title} {year} |
| `previousWeek` | Screen reader: arrow | builder placeholder | Previous week |
| `previousMonth` | Screen reader: arrow | builder placeholder | Previous month |
| `previousYear` | Screen reader: arrow | builder placeholder | Previous year |
| `nextWeek` | Screen reader: arrow | builder placeholder | Next week |
| `nextMonth` | Screen reader: arrow | builder placeholder | Next month |
| `nextYear` | Screen reader: arrow | builder placeholder | Next year |
| `calendarLegend` | Under the period chips | PDF | top: morning · bottom: evening |
| `recentDays` | Heading of the list under the calendar | spec | Recent days |
| `dayLetterMon` | Calendar column | spec | M |
| `dayLetterTue` | Calendar column | spec | T |
| `dayLetterWed` | Calendar column | spec | W |
| `dayLetterThu` | Calendar column | spec | T |
| `dayLetterFri` | Calendar column | spec | F |
| `dayLetterSat` | Calendar column | spec | S |
| `dayLetterSun` | Calendar column | spec | S |
| `daySummary` | Screen reader: a calendar day | builder placeholder | {date}: morning {morning}, evening {evening} |
| `blank` | Screen reader: nothing recorded | builder placeholder | blank |
| `noticedTitle` | Patterns card | spec | What we've noticed |
| `eveningsCalmer` | Pattern sentence | spec | Evenings were calmer on days {what}. |
| `morningsBrighter` | Pattern sentence | spec | Mornings started brighter after {what}. |
| `patternOutside` | Pattern ending | spec | you went outside |
| `patternStayedIn` | Pattern ending | spec | you stayed in |
| `patternGoal` | Pattern ending | builder placeholder | you got to your goal |
| `patternNoGoal` | Pattern ending | builder placeholder | without a goal |
| `patternLater` | Pattern ending | builder placeholder | later evenings |
| `patternEarlier` | Pattern ending | builder placeholder | earlier evenings |
| `basedOnAll` | Under the patterns | spec | Based on all your days. |
| `noFeeling` | Day detail | builder placeholder | no feeling recorded |
| `why` | Day detail | builder placeholder | Why: {why} |
| `detailGoal` | Day detail heading | builder placeholder | Goal |
| `detailGoodThing` | Day detail heading | builder placeholder | One good thing |
| `detailLine` | Day detail heading | builder placeholder | The line |
| `detailNotes` | Day detail heading | builder placeholder | Notes |
| `noteLabelled` | Day detail: one note | builder placeholder | {direction}: {note} |

### Dates

| Key | Where | Source | English |
|---|---|---|---|
| `monday` | Dates | builder placeholder | Monday |
| `tuesday` | Dates | builder placeholder | Tuesday |
| `wednesday` | Dates | builder placeholder | Wednesday |
| `thursday` | Dates | builder placeholder | Thursday |
| `friday` | Dates | builder placeholder | Friday |
| `saturday` | Dates | builder placeholder | Saturday |
| `sunday` | Dates | builder placeholder | Sunday |
| `january` | Dates | builder placeholder | January |
| `february` | Dates | builder placeholder | February |
| `march` | Dates | builder placeholder | March |
| `april` | Dates | builder placeholder | April |
| `may` | Dates | builder placeholder | May |
| `june` | Dates | builder placeholder | June |
| `july` | Dates | builder placeholder | July |
| `august` | Dates | builder placeholder | August |
| `september` | Dates | builder placeholder | September |
| `october` | Dates | builder placeholder | October |
| `november` | Dates | builder placeholder | November |
| `december` | Dates | builder placeholder | December |
| `fullDate` | A date with its weekday | spec | {weekday} {day} {month} |

### Settings

| Key | Where | Source | English |
|---|---|---|---|
| `morningReminder` | Settings row | spec | Morning reminder |
| `eveningReminder` | Settings row | spec | Evening time and reminder |
| `notificationsOff` | Settings, when notifications are off for the app | spec | Notifications are off for Bookends |
| `openNotificationSettings` | Button to the system setting | builder placeholder | Open settings |
| `reminderWontArrive` | Under each reminder time when notifications are off | builder placeholder | {time} · won't arrive |
| `switchOn` | Screen reader: a reminder's switch | builder placeholder | {label} on |
| `widgetPrivacy` | Settings switch | spec | Show feeling and goal on widgets |
| `haptics` | Settings switch | spec | Haptics |
| `reducedMotion` | Settings row | spec | Reduced motion |
| `motionSystem` | Reduced motion choice | spec | follow system |
| `motionOn` | Reduced motion choice | spec | on |
| `motionOff` | Reduced motion choice | spec | off |
| `feelings` | Settings row | builder placeholder | Feelings |
| `showOrHide` | Settings row | builder placeholder | Show or hide |
| `exportData` | Settings row | spec | Export my data |
| `deleteEverything` | Settings row | spec | Delete everything |
| `syncAndBackup` | Settings row | spec | Sync & backup |
| `helpNow` | Settings row | spec | Help now |
| `helpNowHint` | Settings row | builder placeholder | Opens a helpline page |
| `deleteAllTitle` | First confirmation | builder placeholder | Delete everything? |
| `deleteAllBody` | First confirmation | builder placeholder | Your days, lines, notes and settings on this phone will be removed. |
| `continueLabel` | First confirmation | builder placeholder | Continue |
| `areYouSure` | Second confirmation | builder placeholder | Are you sure? |
| `cannotBeUndone` | Second confirmation | builder placeholder | This cannot be undone. |

### About

| Key | Where | Source | English |
|---|---|---|---|
| `about` | About title | spec | About |
| `version` | About and licences | builder placeholder | Version {version} (build {build}) |
| `versionShort` | Licences page | builder placeholder | {version} (build {build}) |
| `buildDebug` | Build type | spec | debug |
| `buildOfficial` | Build type | spec | official |
| `madeBy` | About link | spec | Made by Gregory Allen Edwards |
| `freeForLife` | About | spec | Free for life. No ads, no subscriptions. Open source. |
| `watchChannel` | About link | spec | Watch the channel |
| `moreApps` | About link | spec | More free apps |
| `tipTheMaker` | About row | spec | Tip the maker |
| `licences` | About row | spec | Open-source licences |
| `nothingLeaves` | About | spec | Nothing leaves your phone. |

### Main widget, words chosen in the app

| Key | Where | Source | English |
|---|---|---|---|
| `widgetTapToStart` | Widget before the morning | spec | Tap to start |
| `widgetMorning` | Widget label | builder placeholder | Morning |
| `widgetNoGoalToday` | Widget footer, privacy switch on | builder placeholder | no goal today |
| `widgetHowNow` | Widget in the evening | spec | How are you now? |
| `widgetThisMorning` | Widget footer in the evening | spec | This morning: {feeling} |
| `widgetNoCheckIn` | Widget footer in the evening | spec | No check-in this morning |

## Android: launcher, notifications, widgets (`strings.xml`)

| Key | Where | Source | English |
|---|---|---|---|
| `app_name` | Launcher name | spec | BizCath Bookends |
| `widget_main_name` | Widget picker | spec | BizCath Bookends |
| `widget_steady_name` | Widget picker | spec | BizCath Bookends: Steady |
| `reminder_morning` | Morning notification | spec | Toast is up. How are you this morning? |
| `reminder_evening` | Evening notification | spec | Cocoa's here when you're ready. |
| `channel_reminders` | Notification channel in system settings | builder placeholder | Morning and evening reminders |
| `channel_focus` | Notification channel in system settings | builder placeholder | Focus session |
| `channel_focus_done` | Notification channel in system settings | builder placeholder | Focus session done |
| `focus_title` | Notification while a session runs | builder placeholder | Focus session |
| `focus_paused_title` | Notification while a session is paused | builder placeholder | Focus session paused |
| `session_done` | Notification at the end of a session | spec | Session done |
| `widget_toast_badge` | Widget label under Toast | spec | TOAST |
| `widget_cocoa_badge` | Widget label under Cocoa | spec | COCOA |
| `widget_toast_description` | Screen reader: widget figure | spec | Toast, the morning character |
| `widget_cocoa_description` | Screen reader: widget figure | spec | Cocoa, the evening character |
| `widget_tap_to_start` | Widget before the app has sent words | spec | Tap to start |
| `widget_need_a_moment` | Steady widget | spec | Need a moment? |
| `widget_breathe` | Steady widget button | spec | Breathe · 1 min |
| `widget_ground` | Steady widget button | builder placeholder | Ground · 3 min |
| `widget_refocus` | Steady widget button | builder placeholder | Refocus · 3 min |
