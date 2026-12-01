// Copyright the BizCath contributors.

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'BizCath Bookends';

  @override
  String get aboutAppRow => 'About Bookends';

  @override
  String get toastBadge => 'TOAST';

  @override
  String get cocoaBadge => 'COCOA';

  @override
  String get toastAnnouncement => 'Toast, the morning character';

  @override
  String get cocoaAnnouncement => 'Cocoa, the evening character';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get done => 'Done';

  @override
  String get stop => 'Stop';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get share => 'Share';

  @override
  String get later => 'later';

  @override
  String get steady => 'Steady';

  @override
  String get backToToday => 'Back to the kitchen';

  @override
  String get backToSession => 'Back to your session';

  @override
  String get tabToday => 'Today';

  @override
  String get tabLookBack => 'Look back';

  @override
  String get tabLines => 'Lines';

  @override
  String get tabSettings => 'Settings';

  @override
  String welcomeStep(Object step) {
    return 'Welcome · $step of 3';
  }

  @override
  String get introToast =>
      'Hi, I\'m Toast. I\'ll see you each morning to ask how you are, and hand you a line for the day. If you like, we\'ll pick one small thing together.';

  @override
  String get introCocoa =>
      'And I\'m Cocoa. I\'ll see you in the evening to ask how you are now. Whatever the day brings, we\'ll close it gently.';

  @override
  String get timesQuestion => 'When would you like each moment?';

  @override
  String get morning => 'Morning';

  @override
  String get evening => 'Evening';

  @override
  String get firstName => 'Your first name (optional)';

  @override
  String get notMedical => 'Bookends is not a medical or crisis service.';

  @override
  String get goToToday => 'Go to the kitchen';

  @override
  String get timesOrder =>
      'Pick an evening time later than the morning reminder.';

  @override
  String get saveFailed => 'Couldn\'t save. Try again.';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get toastToday1 => 'Ready when you are. Today\'s going to go well.';

  @override
  String get toastToday2 => 'Morning! Something good is on its way.';

  @override
  String get toastToday3 => 'Here we go. A fresh day.';

  @override
  String get toastToday4 => 'Good to see you. Let\'s start gently.';

  @override
  String get toastToday5 => 'Today has room for you.';

  @override
  String get startTheDay => 'Start the day with Toast';

  @override
  String cocoaLeftNote(Object note) {
    return 'Cocoa left a note: “$note”';
  }

  @override
  String lastNight(Object feeling) {
    return 'Last night you said: $feeling';
  }

  @override
  String daysShownUp(Object count) {
    return 'Days you showed up: $count';
  }

  @override
  String dateAndTime(Object time, Object date) {
    return '$time · $date';
  }

  @override
  String get toastIsCarrying => 'Toast is carrying';

  @override
  String get noGoalTodayCard => 'No goal today';

  @override
  String feelingThisMorning(Object feeling) {
    return '$feeling this morning';
  }

  @override
  String get cocoaWillAsk => 'Cocoa will ask how it went this evening.';

  @override
  String get needAMoment => 'Need a moment?';

  @override
  String get needAMomentBody => 'Breathe, ground yourself, or refocus';

  @override
  String get cocoaEveningToday => 'Cocoa\'s here. How are you now?';

  @override
  String get talkToCocoa => 'Talk to Cocoa';

  @override
  String nightGoal(Object goal) {
    return 'Goal: $goal';
  }

  @override
  String nightGoodThing(Object thing) {
    return 'Good thing: $thing';
  }

  @override
  String nightNote(Object note) {
    return 'Note for Toast: $note';
  }

  @override
  String get noCheckIn => 'no check-in';

  @override
  String fromTo(Object morning, Object evening) {
    return '$morning → $evening';
  }

  @override
  String morningStep(Object step) {
    return 'Morning · $step of 5';
  }

  @override
  String get toastQuestion1 => 'Morning! How are you feeling?';

  @override
  String get toastQuestion2 => 'How are you, this morning?';

  @override
  String get toastQuestion3 => 'Before we start: how are you?';

  @override
  String get toastQuestion4 => 'How\'s the start of your day?';

  @override
  String howStrongly(Object strength) {
    return 'How strongly? $strength';
  }

  @override
  String get optionalMark => '(optional)';

  @override
  String get clear => 'Clear';

  @override
  String get clearStrength => 'Clear strength';

  @override
  String get whyField => 'A word about why (optional)';

  @override
  String get skipForToday => 'Skip for today';

  @override
  String get suggestionPlain => 'a suggestion';

  @override
  String suggestionFor(Object feeling) {
    return 'suggested for $feeling mornings';
  }

  @override
  String get another => 'Another';

  @override
  String get writeMyOwn => 'Write my own';

  @override
  String get oneSmallThing => 'One small thing';

  @override
  String get noGoalButton => 'No goal today — that\'s fine';

  @override
  String get oneForTheRoad => 'One for the road.';

  @override
  String get noGoal => 'no goal';

  @override
  String get haveAGoodDay => 'Have a good day';

  @override
  String eveningStep(Object step) {
    return 'Evening · $step of 5';
  }

  @override
  String get cocoaQuestion1 => 'Evening. How are you feeling now?';

  @override
  String get cocoaQuestion2 => 'There you are. How are you now?';

  @override
  String get cocoaQuestion3 => 'The day\'s nearly done. How are you?';

  @override
  String get cocoaQuestion4 => 'Come and sit. How are you feeling?';

  @override
  String get goodnight1 =>
      'Everything is exactly where it needs to be. Goodnight.';

  @override
  String get goodnight2 => 'The day is done, and that\'s enough. Goodnight.';

  @override
  String get goodnight3 => 'Nothing left to do tonight. Rest well.';

  @override
  String get goodnight4 => 'It all counts. Sleep well.';

  @override
  String get goodnight5 => 'You can put the day down now. Goodnight.';

  @override
  String get thisMorning => 'This morning';

  @override
  String get noCheckInThisMorning =>
      'No check-in this morning, and that\'s fine.';

  @override
  String get skipForTonight => 'Skip for tonight';

  @override
  String get toastPassedOn => 'Toast passed this on from this morning:';

  @override
  String get howDidItGo => 'How did it go?';

  @override
  String get outcomeDid => 'Did it';

  @override
  String get outcomePartly => 'Partly';

  @override
  String get outcomeNotToday => 'Not today';

  @override
  String get dayIsDone => 'Whatever happened, the day is done. That\'s fine.';

  @override
  String get oneGoodThing => 'One good thing from today?';

  @override
  String get goodPeople => 'people';

  @override
  String get goodRest => 'rest';

  @override
  String get goodOutside => 'outside';

  @override
  String get goodSmallWin => 'a small win';

  @override
  String get goodWork => 'work';

  @override
  String get goodOwn => 'write my own';

  @override
  String get goodField => 'Write it (optional)';

  @override
  String get noteForToastField => 'A note for Toast';

  @override
  String get oneSlowBreath => 'One slow breath';

  @override
  String get staysQuiet => 'Bookends will stay quiet until morning.';

  @override
  String get closeTheDay => 'Close the day';

  @override
  String get noteNoName => 'They';

  @override
  String noteStoppedBy(Object name) {
    return '$name stopped by tonight';
  }

  @override
  String noteWasTonight(Object name, Object feeling) {
    return '$name was $feeling tonight';
  }

  @override
  String noteWereTonight(Object name, Object feeling) {
    return '$name were $feeling tonight';
  }

  @override
  String noteAndDid(Object start, Object goal) {
    return '$start and did $goal';
  }

  @override
  String noteAndPartly(Object start, Object goal) {
    return '$start and partly did $goal';
  }

  @override
  String noteAndNot(Object start, Object goal) {
    return '$start and didn\'t get to $goal';
  }

  @override
  String noteGoodThing(Object thing) {
    return 'Something good today: $thing';
  }

  @override
  String get noteBeGentle => 'Be gentle with them in the morning.';

  @override
  String noteStartedIs(Object name, Object goal) {
    return '$name started the day and is carrying $goal';
  }

  @override
  String noteStartedFeelingIs(Object name, Object feeling, Object goal) {
    return '$name started the day $feeling and is carrying $goal';
  }

  @override
  String noteStartedAre(Object name, Object goal) {
    return '$name started the day and are carrying $goal';
  }

  @override
  String noteStartedFeelingAre(Object name, Object feeling, Object goal) {
    return '$name started the day $feeling and are carrying $goal';
  }

  @override
  String get noteNothing => 'nothing in particular';

  @override
  String get noteLookAfter => 'Look after them tonight.';

  @override
  String get feelingCalm => 'calm';

  @override
  String get feelingHopeful => 'hopeful';

  @override
  String get feelingContent => 'content';

  @override
  String get feelingTired => 'tired';

  @override
  String get feelingAnxious => 'anxious';

  @override
  String get feelingLow => 'low';

  @override
  String get feelingWired => 'wired';

  @override
  String get feelingNotSure => 'not sure';

  @override
  String get strengthLittle => 'a little';

  @override
  String get strengthSome => 'some';

  @override
  String get strengthLot => 'a lot';

  @override
  String feelingAndStrength(Object feeling, Object strength) {
    return '$feeling · $strength';
  }

  @override
  String get replyCalm => 'Lovely. Let\'s keep it gentle.';

  @override
  String get suggestCalm1 => 'a ten-minute walk';

  @override
  String get suggestCalm2 => 'drink a glass of water now';

  @override
  String get suggestCalm3 => 'tidy one small surface';

  @override
  String get replyHopeful =>
      'Feeling hopeful? Here\'s something small to carry that along.';

  @override
  String get suggestHopeful1 =>
      'start the thing you\'ve been putting off, for five minutes';

  @override
  String get suggestHopeful2 => 'message someone you like';

  @override
  String get suggestHopeful3 => 'step outside at lunch';

  @override
  String get replyTired => 'Tired is allowed. Let\'s keep it small.';

  @override
  String get suggestTired1 => 'one early night';

  @override
  String get suggestTired2 => 'a five-minute rest with eyes closed';

  @override
  String get suggestTired3 => 'one easy meal';

  @override
  String get replyEdgy => 'Let\'s give the day one steady thing.';

  @override
  String get suggestEdgy1 => 'three slow breaths before each meeting';

  @override
  String get suggestEdgy2 => 'write the worry down once';

  @override
  String get suggestEdgy3 => 'a short walk';

  @override
  String get replyLow => 'Thanks for telling me. Something very small, then.';

  @override
  String get suggestLow1 => 'open a window';

  @override
  String get suggestLow2 => 'one shower';

  @override
  String get suggestLow3 => 'one kind message to yourself';

  @override
  String get replyUnsure => 'That\'s fine. Here\'s an easy one.';

  @override
  String get suggestUnsure1 => 'a glass of water';

  @override
  String get suggestUnsure2 => 'a short walk';

  @override
  String get suggestUnsure3 => 'one thing you\'d like to finish';

  @override
  String get toastLine1 => 'Here is a fine place to start.';

  @override
  String get toastLine2 => 'Small steps still count.';

  @override
  String get toastLine3 => 'Today doesn\'t have to be perfect to be good.';

  @override
  String get toastLine4 => 'You\'ve done hard days before.';

  @override
  String get toastLine5 => 'One thing at a time.';

  @override
  String get toastLine6 => 'Kindness counts, especially to yourself.';

  @override
  String get toastLine7 => 'The day is still wide open.';

  @override
  String get toastLine8 => 'Slow is still moving.';

  @override
  String get toastLine9 => 'You\'re allowed to take up space.';

  @override
  String get toastLine10 => 'Good things can be small.';

  @override
  String get toastLine11 => 'Rest is part of the work.';

  @override
  String get toastLine12 => 'Notice one nice thing today.';

  @override
  String get toastLine13 => 'You don\'t have to carry it all at once.';

  @override
  String get toastLine14 => 'Let today be simple.';

  @override
  String get toastLine15 => 'Breathe first, then decide.';

  @override
  String get toastLine16 => 'You can start again at lunch.';

  @override
  String get toastLine17 => 'It\'s fine to ask for help.';

  @override
  String get toastLine18 => 'Finished is good enough today.';

  @override
  String get toastLine19 => 'Today, just show up.';

  @override
  String get toastLine20 => 'Something good is on its way.';

  @override
  String get foundLine =>
      '[found quote placeholder — to be sourced and checked]';

  @override
  String get foundAuthor => 'Author';

  @override
  String get foundWork => 'Work';

  @override
  String get foundYear => 'Year';

  @override
  String get fromToast => 'From Toast';

  @override
  String get ownLine => 'Your own line';

  @override
  String foundAttribution(Object author, Object work, Object year) {
    return '$author, $work, $year';
  }

  @override
  String shareLine(Object text, Object attribution) {
    return '$text\n— $attribution';
  }

  @override
  String get linesSavedTab => 'Saved';

  @override
  String get linesOwnTab => 'My own';

  @override
  String get linesNotesTab => 'Notes';

  @override
  String get linesSavedEmpty => 'Lines you save appear here.';

  @override
  String get linesNotesEmpty => 'Notes between Toast and Cocoa appear here.';

  @override
  String get removeFromSaved => 'Remove from saved';

  @override
  String get useMyLines => 'Let Toast use my lines some mornings';

  @override
  String get writeALine => '+ Write a line of my own';

  @override
  String get newLineTitle => 'A line of my own';

  @override
  String get editLineTitle => 'Edit my line';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get deleteLineTitle => 'Delete this line?';

  @override
  String get keepIt => 'Keep it';

  @override
  String get deleteLine => 'Delete line';

  @override
  String get toastToCocoa => 'Toast to Cocoa';

  @override
  String get cocoaToToast => 'Cocoa to Toast';

  @override
  String get howLong => 'How long have you got?';

  @override
  String minutes(Object count) {
    return '$count min';
  }

  @override
  String get breathe => 'Breathe';

  @override
  String get ground => 'Ground yourself';

  @override
  String get refocus => 'Refocus';

  @override
  String get focusSession => 'Focus session';

  @override
  String get hintBreathe => 'slow, guided';

  @override
  String get hintGround => 'notice five things';

  @override
  String get hintRefocus => 'settle, then back to it';

  @override
  String get hintFocus => 'a stretch of work';

  @override
  String suggestedFirst(Object kind) {
    return '$kind is suggested first.';
  }

  @override
  String feelingSuggested(Object feeling, Object suggestion) {
    return 'Feeling $feeling this morning? $suggestion';
  }

  @override
  String get needHelp => 'Need more help? Talk to someone now';

  @override
  String get linkFailed => 'Couldn\'t open the link.';

  @override
  String get groundPrompt1 => 'Notice five things you can see.';

  @override
  String get groundPrompt2 => 'Notice four things you can feel.';

  @override
  String get groundPrompt3 => 'Notice three things you can hear.';

  @override
  String get groundPrompt4 => 'Notice two things you can smell.';

  @override
  String get groundPrompt5 => 'Notice one thing you can taste.';

  @override
  String get groundDone => 'That was all five.';

  @override
  String stepOf(Object step, Object total) {
    return '$step of $total';
  }

  @override
  String get comingBackTo => 'What are you coming back to?';

  @override
  String toastCarrying(Object goal) {
    return 'Toast is carrying: $goal';
  }

  @override
  String get somethingElse => 'Something else (optional)';

  @override
  String get offYouGo => 'Off you go.';

  @override
  String get chooseLength => 'Choose a length';

  @override
  String get backgroundSound => 'Background sound';

  @override
  String get workingOnField => 'What are you working on? (optional)';

  @override
  String get start => 'Start';

  @override
  String get progress => 'Progress';

  @override
  String get niceWork => 'Nice work. That\'s done.';

  @override
  String get stopSessionQuestion => 'Stop the session?';

  @override
  String get keepGoing => 'Keep going';

  @override
  String breatheTitle(Object count) {
    return 'Breathe · $count min';
  }

  @override
  String get breatheIn => 'breathe in';

  @override
  String get breatheHold => 'hold';

  @override
  String get breatheOut => 'breathe out';

  @override
  String timeLeft(Object time) {
    return '$time left';
  }

  @override
  String get patternEven => 'Even';

  @override
  String get patternLongerOut => 'Longer out';

  @override
  String get patternBox => 'Box';

  @override
  String get gentleHaptics => 'Gentle haptics';

  @override
  String get soundOff => 'Sound: off';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String get thisWeek => 'This week';

  @override
  String weekSameMonth(Object from, Object to, Object month) {
    return '$from–$to $month';
  }

  @override
  String weekTwoMonths(
    Object from,
    Object fromMonth,
    Object to,
    Object toMonth,
  ) {
    return '$from $fromMonth – $to $toMonth';
  }

  @override
  String titleAndYear(Object title, Object year) {
    return '$title $year';
  }

  @override
  String get previousWeek => 'Previous week';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get previousYear => 'Previous year';

  @override
  String get nextWeek => 'Next week';

  @override
  String get nextMonth => 'Next month';

  @override
  String get nextYear => 'Next year';

  @override
  String get calendarLegend => 'top: morning · bottom: evening';

  @override
  String get recentDays => 'Recent days';

  @override
  String get dayLetterMon => 'M';

  @override
  String get dayLetterTue => 'T';

  @override
  String get dayLetterWed => 'W';

  @override
  String get dayLetterThu => 'T';

  @override
  String get dayLetterFri => 'F';

  @override
  String get dayLetterSat => 'S';

  @override
  String get dayLetterSun => 'S';

  @override
  String daySummary(Object date, Object morning, Object evening) {
    return '$date: morning $morning, evening $evening';
  }

  @override
  String get blank => 'blank';

  @override
  String get noticedTitle => 'What we\'ve noticed';

  @override
  String eveningsCalmer(Object what) {
    return 'Evenings were calmer on days $what.';
  }

  @override
  String morningsBrighter(Object what) {
    return 'Mornings started brighter after $what.';
  }

  @override
  String get patternOutside => 'you went outside';

  @override
  String get patternStayedIn => 'you stayed in';

  @override
  String get patternGoal => 'you got to your goal';

  @override
  String get patternNoGoal => 'without a goal';

  @override
  String get patternLater => 'later evenings';

  @override
  String get patternEarlier => 'earlier evenings';

  @override
  String get basedOnAll => 'Based on all your days.';

  @override
  String get noFeeling => 'no feeling recorded';

  @override
  String why(Object why) {
    return 'Why: $why';
  }

  @override
  String get detailGoal => 'Goal';

  @override
  String get detailGoodThing => 'One good thing';

  @override
  String get detailLine => 'The line';

  @override
  String get detailNotes => 'Notes';

  @override
  String noteLabelled(Object direction, Object note) {
    return '$direction: $note';
  }

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get january => 'January';

  @override
  String get february => 'February';

  @override
  String get march => 'March';

  @override
  String get april => 'April';

  @override
  String get may => 'May';

  @override
  String get june => 'June';

  @override
  String get july => 'July';

  @override
  String get august => 'August';

  @override
  String get september => 'September';

  @override
  String get october => 'October';

  @override
  String get november => 'November';

  @override
  String get december => 'December';

  @override
  String fullDate(Object weekday, Object day, Object month) {
    return '$weekday $day $month';
  }

  @override
  String get morningReminder => 'Morning reminder';

  @override
  String get eveningReminder => 'Evening time and reminder';

  @override
  String get notificationsOff => 'Notifications are off for Bookends';

  @override
  String get openNotificationSettings => 'Open settings';

  @override
  String reminderWontArrive(Object time) {
    return '$time · won\'t arrive';
  }

  @override
  String switchOn(Object label) {
    return '$label on';
  }

  @override
  String get widgetPrivacy => 'Show feeling on widgets';

  @override
  String get haptics => 'Haptics';

  @override
  String get reducedMotion => 'Reduced motion';

  @override
  String get motionSystem => 'follow system';

  @override
  String get motionOn => 'on';

  @override
  String get motionOff => 'off';

  @override
  String get feelings => 'Feelings';

  @override
  String get showOrHide => 'Show or hide';

  @override
  String get exportData => 'Export my data';

  @override
  String get deleteEverything => 'Delete everything';

  @override
  String get syncAndBackup => 'Sync & backup';

  @override
  String get helpNow => 'Help now';

  @override
  String get helpNowHint => 'Opens a helpline page';

  @override
  String get deleteAllTitle => 'Delete everything?';

  @override
  String get deleteAllBody =>
      'Your days, lines, notes and settings on this phone will be removed.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get cannotBeUndone => 'This cannot be undone.';

  @override
  String get about => 'About';

  @override
  String version(Object version, Object build) {
    return 'Version $version (build $build)';
  }

  @override
  String versionShort(Object version, Object build) {
    return '$version (build $build)';
  }

  @override
  String get buildDebug => 'debug';

  @override
  String get buildOfficial => 'official';

  @override
  String get madeBy => 'Made by Gregory Allen Edwards';

  @override
  String get freeForLife =>
      'Free for life. No ads, no subscriptions. Open source.';

  @override
  String get watchChannel => 'Watch the channel';

  @override
  String get moreApps => 'More free apps';

  @override
  String get tipTheMaker => 'Tip the maker';

  @override
  String get licences => 'Open-source licences';

  @override
  String get nothingLeaves => 'Nothing leaves your phone.';

  @override
  String get widgetTapToStart => 'Tap to start';

  @override
  String get widgetMorning => 'Morning';

  @override
  String get widgetNoGoalToday => 'no goal today';

  @override
  String get widgetHowNow => 'How are you now?';

  @override
  String widgetThisMorning(Object feeling) {
    return 'This morning: $feeling';
  }

  @override
  String get widgetNoCheckIn => 'No check-in this morning';

  @override
  String get tabKitchen => 'Kitchen';

  @override
  String get makeToast => 'Make Toast';

  @override
  String get makeCocoa => 'Make Cocoa';

  @override
  String characterLine(Object name, Object expression) {
    return '$name · $expression';
  }

  @override
  String get toastDoneToday => 'Toast\'s done for today.';

  @override
  String get cocoaDoneToday => 'Cocoa\'s done for today. Sleep well.';

  @override
  String get sectionKitchen => 'YOUR KITCHEN';

  @override
  String get sectionWindowsill => 'TOAST\'S WINDOWSILL';

  @override
  String get sectionSky => 'COCOA\'S NIGHT SKY';

  @override
  String get sectionWeek => 'THIS WEEK';

  @override
  String kitchenOf(Object name, Object n, Object total) {
    return '$name (kitchen $n of $total)';
  }

  @override
  String onTheShelves(Object items) {
    return 'On the shelves: $items';
  }

  @override
  String broughtWithYou(Object items) {
    return 'Brought with you: $items';
  }

  @override
  String get noneYet => '(none yet)';

  @override
  String growingNow(Object plant, Object stage, Object n, Object total) {
    return 'Growing now: $plant, $stage (stage $n of $total)';
  }

  @override
  String onTheWindowsill(Object plants) {
    return 'On the windowsill: $plants';
  }

  @override
  String constellationStars(Object name, Object n, Object total) {
    return '$name: $n of $total stars';
  }

  @override
  String constellationsFinished(Object names) {
    return 'Constellations finished: $names';
  }

  @override
  String daysThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days with Toast and Cocoa',
      one: '1 day with Toast and Cocoa',
      zero: 'A fresh week with Toast and Cocoa',
    );
    return '$_temp0';
  }

  @override
  String get nextItemDay2 =>
      'Next: something new on day 2 · a special week at day 5';

  @override
  String get nextItemDay4 =>
      'Next: something new on day 4 · a special week at day 5';

  @override
  String get nextSpecial => 'Next: a special week at day 5';

  @override
  String get weekSpecial => 'A special week. Anything more is a bonus.';

  @override
  String get breatheAndFocus => 'Breathe & focus';

  @override
  String get expSleepy => 'sleepy';

  @override
  String get expWarm => 'warm';

  @override
  String get expHappy => 'happy';

  @override
  String get expBeaming => 'beaming';

  @override
  String get expCool => 'cool';

  @override
  String get expWarming => 'warming';

  @override
  String get expCosy => 'cosy';

  @override
  String get toastTheBread => 'Toast the bread';

  @override
  String get addButter => 'Add butter';

  @override
  String get addJam => 'Add jam';

  @override
  String get toastWakes => 'Good morning. Shall we get toasting?';

  @override
  String get warmTheMilk => 'Warm the milk';

  @override
  String get stirItIn => 'Stir it in';

  @override
  String get addCreamAndMarshmallow => 'Add cream and a marshmallow';

  @override
  String get cocoaStarts => 'Good evening. Shall we warm the milk?';

  @override
  String get goodnightButton => 'Goodnight';

  @override
  String get whatHappened => 'What happened';

  @override
  String plantGrew(Object plant, Object stage, Object n, Object total) {
    return 'Your $plant grew: now $stage (stage $n of $total).';
  }

  @override
  String plantDone(Object plant, Object next) {
    return 'Your $plant is fully grown and joins the windowsill. A new $next seed is planted.';
  }

  @override
  String newItem(Object item) {
    return 'Something new in the kitchen: $item.';
  }

  @override
  String newStar(Object constellation, Object n, Object total) {
    return 'A new star in $constellation ($n of $total).';
  }

  @override
  String thisStar(Object good) {
    return 'This star: $good.';
  }

  @override
  String constellationComplete(Object name, Object next) {
    return '$name is complete. A new constellation begins: $next.';
  }

  @override
  String get celebrationToast => 'Five days! Look at us.';

  @override
  String get celebrationCocoa => 'What a lovely week. Thank you for coming.';

  @override
  String newKitchen(Object name) {
    return 'Time for a new kitchen: $name. Everything comes with you.';
  }

  @override
  String plantRepeat(Object name, Object numeral) {
    return '$name $numeral';
  }

  @override
  String constellationRepeat(Object name, Object numeral) {
    return '$name $numeral';
  }

  @override
  String get stageSeed => 'seed';

  @override
  String get stageSprout => 'sprout';

  @override
  String get stageLeafy => 'leafy';

  @override
  String get stageBudding => 'budding';

  @override
  String get stageInFlower => 'in flower';

  @override
  String get kitchen1Name => 'The small kitchenette';

  @override
  String get kitchen1Desc => 'a two-ring hob, one window, one chair';

  @override
  String get kitchen2Name => 'The bright kitchen';

  @override
  String get kitchen2Desc => 'a bigger window and a table for two';

  @override
  String get kitchen3Name => 'The cottage kitchen';

  @override
  String get kitchen3Desc => 'a deep sink and a painted dresser';

  @override
  String get kitchen4Name => 'The garden kitchen';

  @override
  String get kitchen4Desc => 'a door that opens onto a little garden';

  @override
  String get kitchen5Name => 'The big warm kitchen';

  @override
  String get kitchen5Desc => 'a range cooker and a long table';

  @override
  String get kitchen1Small1 => 'kettle';

  @override
  String get kitchen1Small2 => 'tea towel';

  @override
  String get kitchen1Small3 => 'egg cup';

  @override
  String get kitchen1Small4 => 'jam jar';

  @override
  String get kitchen1Small5 => 'wooden spoon';

  @override
  String get kitchen1Small6 => 'sugar bowl';

  @override
  String get kitchen1Small7 => 'toast rack';

  @override
  String get kitchen1Small8 => 'salt and pepper';

  @override
  String get kitchen2Small1 => 'fruit bowl';

  @override
  String get kitchen2Small2 => 'honey pot';

  @override
  String get kitchen2Small3 => 'bread bin';

  @override
  String get kitchen2Small4 => 'measuring jug';

  @override
  String get kitchen2Small5 => 'oven gloves';

  @override
  String get kitchen2Small6 => 'a second mug';

  @override
  String get kitchen2Small7 => 'a spice rack';

  @override
  String get kitchen2Small8 => 'a biscuit tin';

  @override
  String get kitchen3Small1 => 'butter dish';

  @override
  String get kitchen3Small2 => 'cake stand';

  @override
  String get kitchen3Small3 => 'cheese board';

  @override
  String get kitchen3Small4 => 'a jug of flowers';

  @override
  String get kitchen3Small5 => 'a recipe card box';

  @override
  String get kitchen3Small6 => 'a tea caddy';

  @override
  String get kitchen3Small7 => 'a hook for aprons';

  @override
  String get kitchen3Small8 => 'a striped apron';

  @override
  String get kitchen4Small1 => 'watering can';

  @override
  String get kitchen4Small2 => 'flower pot';

  @override
  String get kitchen4Small3 => 'garden gloves';

  @override
  String get kitchen4Small4 => 'a basket';

  @override
  String get kitchen4Small5 => 'a bird feeder';

  @override
  String get kitchen4Small6 => 'a string of bunting';

  @override
  String get kitchen4Small7 => 'a pinboard';

  @override
  String get kitchen4Small8 => 'a doormat';

  @override
  String get kitchen5Small1 => 'candlesticks';

  @override
  String get kitchen5Small2 => 'a fruit press';

  @override
  String get kitchen5Small3 => 'a bread board';

  @override
  String get kitchen5Small4 => 'a pie dish';

  @override
  String get kitchen5Small5 => 'a gravy boat';

  @override
  String get kitchen5Small6 => 'a soup tureen';

  @override
  String get kitchen5Small7 => 'a big jug';

  @override
  String get kitchen5Small8 => 'a cake tin';

  @override
  String get kitchen1Important1 => 'a proper toaster';

  @override
  String get kitchen1Important2 => 'a milk pan';

  @override
  String get kitchen1Important3 => 'a cushion for the chair';

  @override
  String get kitchen1Important4 => 'a little radio';

  @override
  String get kitchen2Important1 => 'a teapot';

  @override
  String get kitchen2Important2 => 'a rug';

  @override
  String get kitchen2Important3 => 'a wall clock';

  @override
  String get kitchen2Important4 => 'a bookshelf of cookbooks';

  @override
  String get kitchen3Important1 => 'a painted dresser';

  @override
  String get kitchen3Important2 => 'a rocking chair';

  @override
  String get kitchen3Important3 => 'a pantry door';

  @override
  String get kitchen3Important4 => 'a window seat';

  @override
  String get kitchen4Important1 => 'a bench by the door';

  @override
  String get kitchen4Important2 => 'a herb planter';

  @override
  String get kitchen4Important3 => 'an outdoor lamp';

  @override
  String get kitchen4Important4 => 'a little greenhouse';

  @override
  String get kitchen5Important1 => 'a long table';

  @override
  String get kitchen5Important2 => 'a range cooker';

  @override
  String get kitchen5Important3 => 'an armchair by the fire';

  @override
  String get kitchen5Important4 => 'a grandfather clock';

  @override
  String get littleExtra1 => 'another jam jar';

  @override
  String get littleExtra2 => 'a new tea towel';

  @override
  String get littleExtra3 => 'a fresh loaf';

  @override
  String get littleExtra4 => 'a pot of honey';

  @override
  String get littleExtra5 => 'a bag of marshmallows';

  @override
  String get littleExtra6 => 'a new candle';

  @override
  String get littleExtra7 => 'a postcard for the pinboard';

  @override
  String get littleExtra8 => 'a pair of slippers by the door';

  @override
  String get keepsake1 => 'a photo frame';

  @override
  String get keepsake2 => 'a patchwork quilt';

  @override
  String get keepsake3 => 'a music box';

  @override
  String get keepsake4 => 'a snow globe';

  @override
  String get keepsake5 => 'a hand-written recipe';

  @override
  String get keepsake6 => 'a vase of sunflowers';

  @override
  String get plant1 => 'Basil';

  @override
  String get plant2 => 'Mint';

  @override
  String get plant3 => 'Chives';

  @override
  String get plant4 => 'Parsley';

  @override
  String get plant5 => 'Thyme';

  @override
  String get plant6 => 'Rosemary';

  @override
  String get plant7 => 'Lavender';

  @override
  String get plant8 => 'Chamomile';

  @override
  String get plant9 => 'Geranium';

  @override
  String get plant10 => 'Sunflower';

  @override
  String get constellation1 => 'The Teaspoon';

  @override
  String get constellation2 => 'The Kettle';

  @override
  String get constellation3 => 'The Slipper';

  @override
  String get constellation4 => 'The Open Door';

  @override
  String get constellation5 => 'The Jam Jar';

  @override
  String get constellation6 => 'The Warm Hands';

  @override
  String get constellation7 => 'The Long Table';

  @override
  String get constellation8 => 'The Window Seat';

  @override
  String get constellation9 => 'The Lantern';

  @override
  String get constellation10 => 'The Bread Loaf';

  @override
  String get constellation11 => 'The Armchair';

  @override
  String get constellation12 => 'The Little Boat';

  @override
  String announceWithExpression(Object announcement, Object expression) {
    return '$announcement, $expression';
  }

  @override
  String get remindersPaused => 'Reminders paused while you were away';

  @override
  String get welcomeBack => 'There you are. Good to see you.';
}
