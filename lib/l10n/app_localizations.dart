// Copyright the BizCath contributors.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// App name, About, licences
  ///
  /// In en, this message translates to:
  /// **'BizCath Bookends'**
  String get appName;

  /// Settings row opening About
  ///
  /// In en, this message translates to:
  /// **'About Bookends'**
  String get aboutAppRow;

  /// Label on Toast's figure (app)
  ///
  /// In en, this message translates to:
  /// **'TOAST'**
  String get toastBadge;

  /// Label on Cocoa's figure (app)
  ///
  /// In en, this message translates to:
  /// **'COCOA'**
  String get cocoaBadge;

  /// Screen reader: Toast's figure
  ///
  /// In en, this message translates to:
  /// **'Toast, the morning character'**
  String get toastAnnouncement;

  /// Screen reader: Cocoa's figure
  ///
  /// In en, this message translates to:
  /// **'Cocoa, the evening character'**
  String get cocoaAnnouncement;

  /// Buttons that go on
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Skip on screen I, Refocus and the breather
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// End of Ground and Breathe
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Breathe and Focus session
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// Breathe and Focus session
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// Breathe and Focus session
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// Dialogs
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Save a line; save an edited line
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// A line already saved
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// Share a line
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// Items not built yet
  ///
  /// In en, this message translates to:
  /// **'later'**
  String get later;

  /// Floating button and screen title
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get steady;

  /// End of Refocus and Focus session
  ///
  /// In en, this message translates to:
  /// **'Back to the kitchen'**
  String get backToToday;

  /// Today, while a focus session is under way
  ///
  /// In en, this message translates to:
  /// **'Back to your session'**
  String get backToSession;

  /// Bottom navigation; card and screen titles
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// Bottom navigation and title
  ///
  /// In en, this message translates to:
  /// **'Look back'**
  String get tabLookBack;

  /// Bottom navigation and title
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get tabLines;

  /// Bottom navigation and title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// First run title
  ///
  /// In en, this message translates to:
  /// **'Welcome · {step} of 3'**
  String welcomeStep(Object step);

  /// First run 1, Toast
  ///
  /// In en, this message translates to:
  /// **'Hi, I\'m Toast. I\'ll see you each morning to ask how you are, and hand you a line for the day. If you like, we\'ll pick one small thing together.'**
  String get introToast;

  /// First run 1, Cocoa
  ///
  /// In en, this message translates to:
  /// **'And I\'m Cocoa. I\'ll see you in the evening to ask how you are now. Whatever the day brings, we\'ll close it gently.'**
  String get introCocoa;

  /// First run 2
  ///
  /// In en, this message translates to:
  /// **'When would you like each moment?'**
  String get timesQuestion;

  /// First run time row; day detail heading
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// First run time row; day detail heading
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// First run 2 field
  ///
  /// In en, this message translates to:
  /// **'Your first name (optional)'**
  String get firstName;

  /// First run 3 and About
  ///
  /// In en, this message translates to:
  /// **'Bookends is not a medical or crisis service.'**
  String get notMedical;

  /// First run 3 button
  ///
  /// In en, this message translates to:
  /// **'Go to the kitchen'**
  String get goToToday;

  /// First run and Settings: evening not later than morning
  ///
  /// In en, this message translates to:
  /// **'Pick an evening time later than the morning reminder.'**
  String get timesOrder;

  /// A morning or evening that could not be saved
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get saveFailed;

  /// Today before the morning, before 12:00
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// Today before the morning, 12:00 to 16:59
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// Today before the morning, from 17:00
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// Screen A, rotating
  ///
  /// In en, this message translates to:
  /// **'Ready when you are. Today\'s going to go well.'**
  String get toastToday1;

  /// Screen A, rotating
  ///
  /// In en, this message translates to:
  /// **'Morning! Something good is on its way.'**
  String get toastToday2;

  /// Screen A, rotating
  ///
  /// In en, this message translates to:
  /// **'Here we go. A fresh day.'**
  String get toastToday3;

  /// Screen A, rotating
  ///
  /// In en, this message translates to:
  /// **'Good to see you. Let\'s start gently.'**
  String get toastToday4;

  /// Screen A, rotating
  ///
  /// In en, this message translates to:
  /// **'Today has room for you.'**
  String get toastToday5;

  /// Screen A button
  ///
  /// In en, this message translates to:
  /// **'Start the day with Toast'**
  String get startTheDay;

  /// Screens A and B
  ///
  /// In en, this message translates to:
  /// **'Cocoa left a note: “{note}”'**
  String cocoaLeftNote(Object note);

  /// Screen A
  ///
  /// In en, this message translates to:
  /// **'Last night you said: {feeling}'**
  String lastNight(Object feeling);

  /// Screen A card
  ///
  /// In en, this message translates to:
  /// **'Days you showed up: {count}'**
  String daysShownUp(Object count);

  /// Date line on Today
  ///
  /// In en, this message translates to:
  /// **'{time} · {date}'**
  String dateAndTime(Object time, Object date);

  /// Screen E card
  ///
  /// In en, this message translates to:
  /// **'Toast is carrying'**
  String get toastIsCarrying;

  /// Screen E card with no goal
  ///
  /// In en, this message translates to:
  /// **'No goal today'**
  String get noGoalTodayCard;

  /// Screen E card
  ///
  /// In en, this message translates to:
  /// **'{feeling} this morning'**
  String feelingThisMorning(Object feeling);

  /// Screen E, with a goal
  ///
  /// In en, this message translates to:
  /// **'Cocoa will ask how it went this evening.'**
  String get cocoaWillAsk;

  /// Screen E card and Steady widget
  ///
  /// In en, this message translates to:
  /// **'Need a moment?'**
  String get needAMoment;

  /// Screen E card
  ///
  /// In en, this message translates to:
  /// **'Breathe, ground yourself, or refocus'**
  String get needAMomentBody;

  /// Today in the evening
  ///
  /// In en, this message translates to:
  /// **'Cocoa\'s here. How are you now?'**
  String get cocoaEveningToday;

  /// Today and widget in the evening
  ///
  /// In en, this message translates to:
  /// **'Talk to Cocoa'**
  String get talkToCocoa;

  /// Night summary
  ///
  /// In en, this message translates to:
  /// **'Goal: {goal}'**
  String nightGoal(Object goal);

  /// Night summary
  ///
  /// In en, this message translates to:
  /// **'Good thing: {thing}'**
  String nightGoodThing(Object thing);

  /// Night summary
  ///
  /// In en, this message translates to:
  /// **'Note for Toast: {note}'**
  String nightNote(Object note);

  /// Night summary, screen D, Look back list
  ///
  /// In en, this message translates to:
  /// **'no check-in'**
  String get noCheckIn;

  /// Night summary and Look back list
  ///
  /// In en, this message translates to:
  /// **'{morning} → {evening}'**
  String fromTo(Object morning, Object evening);

  /// Screens B to D title
  ///
  /// In en, this message translates to:
  /// **'Morning · {step} of 5'**
  String morningStep(Object step);

  /// Screen B, rotating
  ///
  /// In en, this message translates to:
  /// **'Morning! How are you feeling?'**
  String get toastQuestion1;

  /// Screen B, rotating
  ///
  /// In en, this message translates to:
  /// **'How are you, this morning?'**
  String get toastQuestion2;

  /// Screen B, rotating
  ///
  /// In en, this message translates to:
  /// **'Before we start: how are you?'**
  String get toastQuestion3;

  /// Screen B, rotating
  ///
  /// In en, this message translates to:
  /// **'How\'s the start of your day?'**
  String get toastQuestion4;

  /// Screens B and H
  ///
  /// In en, this message translates to:
  /// **'How strongly? {strength}'**
  String howStrongly(Object strength);

  /// Screens B and H, no strength chosen
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get optionalMark;

  /// Screens B and H, clears the strength
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Screen reader: the same button
  ///
  /// In en, this message translates to:
  /// **'Clear strength'**
  String get clearStrength;

  /// Screens B and H field
  ///
  /// In en, this message translates to:
  /// **'A word about why (optional)'**
  String get whyField;

  /// Screen B
  ///
  /// In en, this message translates to:
  /// **'Skip for today'**
  String get skipForToday;

  /// Screen C card, no feeling
  ///
  /// In en, this message translates to:
  /// **'a suggestion'**
  String get suggestionPlain;

  /// Screen C card
  ///
  /// In en, this message translates to:
  /// **'suggested for {feeling} mornings'**
  String suggestionFor(Object feeling);

  /// Screen C chip
  ///
  /// In en, this message translates to:
  /// **'Another'**
  String get another;

  /// Screens C chip
  ///
  /// In en, this message translates to:
  /// **'Write my own'**
  String get writeMyOwn;

  /// Screen C field
  ///
  /// In en, this message translates to:
  /// **'One small thing'**
  String get oneSmallThing;

  /// Screen C button
  ///
  /// In en, this message translates to:
  /// **'No goal today — that\'s fine'**
  String get noGoalButton;

  /// Screen D, Toast
  ///
  /// In en, this message translates to:
  /// **'One for the road.'**
  String get oneForTheRoad;

  /// Screen D card with no goal
  ///
  /// In en, this message translates to:
  /// **'no goal'**
  String get noGoal;

  /// Screen D button
  ///
  /// In en, this message translates to:
  /// **'Have a good day'**
  String get haveAGoodDay;

  /// Screens H to J title
  ///
  /// In en, this message translates to:
  /// **'Evening · {step} of 5'**
  String eveningStep(Object step);

  /// Screen H, rotating
  ///
  /// In en, this message translates to:
  /// **'Evening. How are you feeling now?'**
  String get cocoaQuestion1;

  /// Screen H, rotating
  ///
  /// In en, this message translates to:
  /// **'There you are. How are you now?'**
  String get cocoaQuestion2;

  /// Screen H, rotating
  ///
  /// In en, this message translates to:
  /// **'The day\'s nearly done. How are you?'**
  String get cocoaQuestion3;

  /// Screen H, rotating
  ///
  /// In en, this message translates to:
  /// **'Come and sit. How are you feeling?'**
  String get cocoaQuestion4;

  /// Screen J, Today and widget at night, rotating
  ///
  /// In en, this message translates to:
  /// **'Everything is exactly where it needs to be. Goodnight.'**
  String get goodnight1;

  /// Screen J, Today and widget at night, rotating
  ///
  /// In en, this message translates to:
  /// **'The day is done, and that\'s enough. Goodnight.'**
  String get goodnight2;

  /// Screen J, Today and widget at night, rotating
  ///
  /// In en, this message translates to:
  /// **'Nothing left to do tonight. Rest well.'**
  String get goodnight3;

  /// Screen J, Today and widget at night, rotating
  ///
  /// In en, this message translates to:
  /// **'It all counts. Sleep well.'**
  String get goodnight4;

  /// Screen J, Today and widget at night, rotating
  ///
  /// In en, this message translates to:
  /// **'You can put the day down now. Goodnight.'**
  String get goodnight5;

  /// Screen H card
  ///
  /// In en, this message translates to:
  /// **'This morning'**
  String get thisMorning;

  /// Screen H card with no morning
  ///
  /// In en, this message translates to:
  /// **'No check-in this morning, and that\'s fine.'**
  String get noCheckInThisMorning;

  /// Screen H
  ///
  /// In en, this message translates to:
  /// **'Skip for tonight'**
  String get skipForTonight;

  /// Screen I, with a goal
  ///
  /// In en, this message translates to:
  /// **'Toast passed this on from this morning:'**
  String get toastPassedOn;

  /// Screen I
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get howDidItGo;

  /// Screen I chip, day detail
  ///
  /// In en, this message translates to:
  /// **'Did it'**
  String get outcomeDid;

  /// Screen I chip, day detail
  ///
  /// In en, this message translates to:
  /// **'Partly'**
  String get outcomePartly;

  /// Screen I chip, day detail
  ///
  /// In en, this message translates to:
  /// **'Not today'**
  String get outcomeNotToday;

  /// Screen I, after an answer
  ///
  /// In en, this message translates to:
  /// **'Whatever happened, the day is done. That\'s fine.'**
  String get dayIsDone;

  /// Screen I
  ///
  /// In en, this message translates to:
  /// **'One good thing from today?'**
  String get oneGoodThing;

  /// Screen I chip and notes
  ///
  /// In en, this message translates to:
  /// **'people'**
  String get goodPeople;

  /// Screen I chip and notes
  ///
  /// In en, this message translates to:
  /// **'rest'**
  String get goodRest;

  /// Screen I chip and notes
  ///
  /// In en, this message translates to:
  /// **'outside'**
  String get goodOutside;

  /// Screen I chip and notes
  ///
  /// In en, this message translates to:
  /// **'a small win'**
  String get goodSmallWin;

  /// Screen I chip and notes
  ///
  /// In en, this message translates to:
  /// **'work'**
  String get goodWork;

  /// Screen I chip
  ///
  /// In en, this message translates to:
  /// **'write my own'**
  String get goodOwn;

  /// Screen I field
  ///
  /// In en, this message translates to:
  /// **'Write it (optional)'**
  String get goodField;

  /// Screen J field
  ///
  /// In en, this message translates to:
  /// **'A note for Toast'**
  String get noteForToastField;

  /// Screen J button and the breath's title
  ///
  /// In en, this message translates to:
  /// **'One slow breath'**
  String get oneSlowBreath;

  /// Screen J
  ///
  /// In en, this message translates to:
  /// **'Bookends will stay quiet until morning.'**
  String get staysQuiet;

  /// Screen J button
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get closeTheDay;

  /// Notes: used when no first name was given
  ///
  /// In en, this message translates to:
  /// **'They'**
  String get noteNoName;

  /// Cocoa's note, no evening feeling
  ///
  /// In en, this message translates to:
  /// **'{name} stopped by tonight'**
  String noteStoppedBy(Object name);

  /// Cocoa's note with a first name
  ///
  /// In en, this message translates to:
  /// **'{name} was {feeling} tonight'**
  String noteWasTonight(Object name, Object feeling);

  /// Cocoa's note with no name
  ///
  /// In en, this message translates to:
  /// **'{name} were {feeling} tonight'**
  String noteWereTonight(Object name, Object feeling);

  /// Cocoa's note, goal done
  ///
  /// In en, this message translates to:
  /// **'{start} and did {goal}'**
  String noteAndDid(Object start, Object goal);

  /// Cocoa's note, goal partly done
  ///
  /// In en, this message translates to:
  /// **'{start} and partly did {goal}'**
  String noteAndPartly(Object start, Object goal);

  /// Cocoa's note, goal not today
  ///
  /// In en, this message translates to:
  /// **'{start} and didn\'t get to {goal}'**
  String noteAndNot(Object start, Object goal);

  /// Cocoa's note
  ///
  /// In en, this message translates to:
  /// **'Something good today: {thing}'**
  String noteGoodThing(Object thing);

  /// End of Cocoa's note
  ///
  /// In en, this message translates to:
  /// **'Be gentle with them in the morning.'**
  String get noteBeGentle;

  /// Toast's note with a first name
  ///
  /// In en, this message translates to:
  /// **'{name} started the day and is carrying {goal}'**
  String noteStartedIs(Object name, Object goal);

  /// Toast's note with a first name and feeling
  ///
  /// In en, this message translates to:
  /// **'{name} started the day {feeling} and is carrying {goal}'**
  String noteStartedFeelingIs(Object name, Object feeling, Object goal);

  /// Toast's note with no name
  ///
  /// In en, this message translates to:
  /// **'{name} started the day and are carrying {goal}'**
  String noteStartedAre(Object name, Object goal);

  /// Toast's note with no name, with feeling
  ///
  /// In en, this message translates to:
  /// **'{name} started the day {feeling} and are carrying {goal}'**
  String noteStartedFeelingAre(Object name, Object feeling, Object goal);

  /// Toast's note with no goal
  ///
  /// In en, this message translates to:
  /// **'nothing in particular'**
  String get noteNothing;

  /// End of Toast's note
  ///
  /// In en, this message translates to:
  /// **'Look after them tonight.'**
  String get noteLookAfter;

  /// Feeling chips and wherever a feeling is named
  ///
  /// In en, this message translates to:
  /// **'calm'**
  String get feelingCalm;

  /// Feeling
  ///
  /// In en, this message translates to:
  /// **'hopeful'**
  String get feelingHopeful;

  /// Feeling
  ///
  /// In en, this message translates to:
  /// **'content'**
  String get feelingContent;

  /// Feeling
  ///
  /// In en, this message translates to:
  /// **'tired'**
  String get feelingTired;

  /// Feeling
  ///
  /// In en, this message translates to:
  /// **'anxious'**
  String get feelingAnxious;

  /// Feeling
  ///
  /// In en, this message translates to:
  /// **'low'**
  String get feelingLow;

  /// Feeling
  ///
  /// In en, this message translates to:
  /// **'wired'**
  String get feelingWired;

  /// Feeling
  ///
  /// In en, this message translates to:
  /// **'not sure'**
  String get feelingNotSure;

  /// Strength slider
  ///
  /// In en, this message translates to:
  /// **'a little'**
  String get strengthLittle;

  /// Strength slider
  ///
  /// In en, this message translates to:
  /// **'some'**
  String get strengthSome;

  /// Strength slider
  ///
  /// In en, this message translates to:
  /// **'a lot'**
  String get strengthLot;

  /// Feeling with its strength
  ///
  /// In en, this message translates to:
  /// **'{feeling} · {strength}'**
  String feelingAndStrength(Object feeling, Object strength);

  /// Screen C: calm or content
  ///
  /// In en, this message translates to:
  /// **'Lovely. Let\'s keep it gentle.'**
  String get replyCalm;

  /// Suggestion: calm or content
  ///
  /// In en, this message translates to:
  /// **'a ten-minute walk'**
  String get suggestCalm1;

  /// Suggestion: calm or content
  ///
  /// In en, this message translates to:
  /// **'drink a glass of water now'**
  String get suggestCalm2;

  /// Suggestion: calm or content
  ///
  /// In en, this message translates to:
  /// **'tidy one small surface'**
  String get suggestCalm3;

  /// Screen C: hopeful
  ///
  /// In en, this message translates to:
  /// **'Feeling hopeful? Here\'s something small to carry that along.'**
  String get replyHopeful;

  /// Suggestion: hopeful
  ///
  /// In en, this message translates to:
  /// **'start the thing you\'ve been putting off, for five minutes'**
  String get suggestHopeful1;

  /// Suggestion: hopeful
  ///
  /// In en, this message translates to:
  /// **'message someone you like'**
  String get suggestHopeful2;

  /// Suggestion: hopeful
  ///
  /// In en, this message translates to:
  /// **'step outside at lunch'**
  String get suggestHopeful3;

  /// Screen C: tired
  ///
  /// In en, this message translates to:
  /// **'Tired is allowed. Let\'s keep it small.'**
  String get replyTired;

  /// Suggestion: tired
  ///
  /// In en, this message translates to:
  /// **'one early night'**
  String get suggestTired1;

  /// Suggestion: tired
  ///
  /// In en, this message translates to:
  /// **'a five-minute rest with eyes closed'**
  String get suggestTired2;

  /// Suggestion: tired
  ///
  /// In en, this message translates to:
  /// **'one easy meal'**
  String get suggestTired3;

  /// Screen C: anxious or wired
  ///
  /// In en, this message translates to:
  /// **'Let\'s give the day one steady thing.'**
  String get replyEdgy;

  /// Suggestion: anxious or wired
  ///
  /// In en, this message translates to:
  /// **'three slow breaths before each meeting'**
  String get suggestEdgy1;

  /// Suggestion: anxious or wired
  ///
  /// In en, this message translates to:
  /// **'write the worry down once'**
  String get suggestEdgy2;

  /// Suggestion: anxious or wired
  ///
  /// In en, this message translates to:
  /// **'a short walk'**
  String get suggestEdgy3;

  /// Screen C: low
  ///
  /// In en, this message translates to:
  /// **'Thanks for telling me. Something very small, then.'**
  String get replyLow;

  /// Suggestion: low
  ///
  /// In en, this message translates to:
  /// **'open a window'**
  String get suggestLow1;

  /// Suggestion: low
  ///
  /// In en, this message translates to:
  /// **'one shower'**
  String get suggestLow2;

  /// Suggestion: low
  ///
  /// In en, this message translates to:
  /// **'one kind message to yourself'**
  String get suggestLow3;

  /// Screen C: not sure or no feeling
  ///
  /// In en, this message translates to:
  /// **'That\'s fine. Here\'s an easy one.'**
  String get replyUnsure;

  /// Suggestion: not sure or no feeling
  ///
  /// In en, this message translates to:
  /// **'a glass of water'**
  String get suggestUnsure1;

  /// Suggestion: not sure or no feeling
  ///
  /// In en, this message translates to:
  /// **'a short walk'**
  String get suggestUnsure2;

  /// Suggestion: not sure or no feeling
  ///
  /// In en, this message translates to:
  /// **'one thing you\'d like to finish'**
  String get suggestUnsure3;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Here is a fine place to start.'**
  String get toastLine1;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Small steps still count.'**
  String get toastLine2;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Today doesn\'t have to be perfect to be good.'**
  String get toastLine3;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'You\'ve done hard days before.'**
  String get toastLine4;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'One thing at a time.'**
  String get toastLine5;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Kindness counts, especially to yourself.'**
  String get toastLine6;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'The day is still wide open.'**
  String get toastLine7;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Slow is still moving.'**
  String get toastLine8;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'You\'re allowed to take up space.'**
  String get toastLine9;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Good things can be small.'**
  String get toastLine10;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Rest is part of the work.'**
  String get toastLine11;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Notice one nice thing today.'**
  String get toastLine12;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'You don\'t have to carry it all at once.'**
  String get toastLine13;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Let today be simple.'**
  String get toastLine14;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Breathe first, then decide.'**
  String get toastLine15;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'You can start again at lunch.'**
  String get toastLine16;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'It\'s fine to ask for help.'**
  String get toastLine17;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Finished is good enough today.'**
  String get toastLine18;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Today, just show up.'**
  String get toastLine19;

  /// Toast's line
  ///
  /// In en, this message translates to:
  /// **'Something good is on its way.'**
  String get toastLine20;

  /// The found-quote placeholder
  ///
  /// In en, this message translates to:
  /// **'[found quote placeholder — to be sourced and checked]'**
  String get foundLine;

  /// Found-quote attribution
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get foundAuthor;

  /// Found-quote attribution
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get foundWork;

  /// Found-quote attribution
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get foundYear;

  /// Under a line
  ///
  /// In en, this message translates to:
  /// **'From Toast'**
  String get fromToast;

  /// Under a user's line
  ///
  /// In en, this message translates to:
  /// **'Your own line'**
  String get ownLine;

  /// Under a found quote
  ///
  /// In en, this message translates to:
  /// **'{author}, {work}, {year}'**
  String foundAttribution(Object author, Object work, Object year);

  /// Text handed to the share sheet
  ///
  /// In en, this message translates to:
  /// **'{text}\n— {attribution}'**
  String shareLine(Object text, Object attribution);

  /// Lines tabs
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get linesSavedTab;

  /// Lines tabs
  ///
  /// In en, this message translates to:
  /// **'My own'**
  String get linesOwnTab;

  /// Lines tabs
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get linesNotesTab;

  /// Saved tab, empty
  ///
  /// In en, this message translates to:
  /// **'Lines you save appear here.'**
  String get linesSavedEmpty;

  /// Notes tab, empty
  ///
  /// In en, this message translates to:
  /// **'Notes between Toast and Cocoa appear here.'**
  String get linesNotesEmpty;

  /// Screen reader and tooltip on a saved line
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get removeFromSaved;

  /// My own tab switch
  ///
  /// In en, this message translates to:
  /// **'Let Toast use my lines some mornings'**
  String get useMyLines;

  /// My own tab button
  ///
  /// In en, this message translates to:
  /// **'+ Write a line of my own'**
  String get writeALine;

  /// Writing dialog
  ///
  /// In en, this message translates to:
  /// **'A line of my own'**
  String get newLineTitle;

  /// Editing dialog
  ///
  /// In en, this message translates to:
  /// **'Edit my line'**
  String get editLineTitle;

  /// Writing dialog
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Own-line actions
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Own-line actions and Delete everything
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Confirm deleting a line
  ///
  /// In en, this message translates to:
  /// **'Delete this line?'**
  String get deleteLineTitle;

  /// Confirm deleting a line
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// Confirm deleting a line
  ///
  /// In en, this message translates to:
  /// **'Delete line'**
  String get deleteLine;

  /// A note's direction
  ///
  /// In en, this message translates to:
  /// **'Toast to Cocoa'**
  String get toastToCocoa;

  /// A note's direction
  ///
  /// In en, this message translates to:
  /// **'Cocoa to Toast'**
  String get cocoaToToast;

  /// Screen F
  ///
  /// In en, this message translates to:
  /// **'How long have you got?'**
  String get howLong;

  /// Length chips
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(Object count);

  /// Screen F row and day detail
  ///
  /// In en, this message translates to:
  /// **'Breathe'**
  String get breathe;

  /// Screen F row, title and day detail
  ///
  /// In en, this message translates to:
  /// **'Ground yourself'**
  String get ground;

  /// Screen F row, title and day detail
  ///
  /// In en, this message translates to:
  /// **'Refocus'**
  String get refocus;

  /// Screen F row, title and day detail
  ///
  /// In en, this message translates to:
  /// **'Focus session'**
  String get focusSession;

  /// Screen F row
  ///
  /// In en, this message translates to:
  /// **'slow, guided'**
  String get hintBreathe;

  /// Screen F row
  ///
  /// In en, this message translates to:
  /// **'notice five things'**
  String get hintGround;

  /// Screen F row
  ///
  /// In en, this message translates to:
  /// **'settle, then back to it'**
  String get hintRefocus;

  /// Screen F row
  ///
  /// In en, this message translates to:
  /// **'a stretch of work'**
  String get hintFocus;

  /// Screen F suggestion
  ///
  /// In en, this message translates to:
  /// **'{kind} is suggested first.'**
  String suggestedFirst(Object kind);

  /// Screen F suggestion with a morning feeling
  ///
  /// In en, this message translates to:
  /// **'Feeling {feeling} this morning? {suggestion}'**
  String feelingSuggested(Object feeling, Object suggestion);

  /// Screen F link
  ///
  /// In en, this message translates to:
  /// **'Need more help? Talk to someone now'**
  String get needHelp;

  /// A link that could not be opened
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get linkFailed;

  /// Ground, 1
  ///
  /// In en, this message translates to:
  /// **'Notice five things you can see.'**
  String get groundPrompt1;

  /// Ground, 2
  ///
  /// In en, this message translates to:
  /// **'Notice four things you can feel.'**
  String get groundPrompt2;

  /// Ground, 3
  ///
  /// In en, this message translates to:
  /// **'Notice three things you can hear.'**
  String get groundPrompt3;

  /// Ground, 4
  ///
  /// In en, this message translates to:
  /// **'Notice two things you can smell.'**
  String get groundPrompt4;

  /// Ground, 5
  ///
  /// In en, this message translates to:
  /// **'Notice one thing you can taste.'**
  String get groundPrompt5;

  /// Ground, end
  ///
  /// In en, this message translates to:
  /// **'That was all five.'**
  String get groundDone;

  /// Ground and Refocus step label
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String stepOf(Object step, Object total);

  /// Refocus question
  ///
  /// In en, this message translates to:
  /// **'What are you coming back to?'**
  String get comingBackTo;

  /// Refocus, with a goal
  ///
  /// In en, this message translates to:
  /// **'Toast is carrying: {goal}'**
  String toastCarrying(Object goal);

  /// Refocus field
  ///
  /// In en, this message translates to:
  /// **'Something else (optional)'**
  String get somethingElse;

  /// Refocus end
  ///
  /// In en, this message translates to:
  /// **'Off you go.'**
  String get offYouGo;

  /// Focus session setup
  ///
  /// In en, this message translates to:
  /// **'Choose a length'**
  String get chooseLength;

  /// Focus session switch
  ///
  /// In en, this message translates to:
  /// **'Background sound'**
  String get backgroundSound;

  /// Focus session field
  ///
  /// In en, this message translates to:
  /// **'What are you working on? (optional)'**
  String get workingOnField;

  /// Focus session button
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// Screen reader: focus session ring
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// Focus session end
  ///
  /// In en, this message translates to:
  /// **'Nice work. That\'s done.'**
  String get niceWork;

  /// Back during a running focus session
  ///
  /// In en, this message translates to:
  /// **'Stop the session?'**
  String get stopSessionQuestion;

  /// Back during a running focus session
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get keepGoing;

  /// Breathe title
  ///
  /// In en, this message translates to:
  /// **'Breathe · {count} min'**
  String breatheTitle(Object count);

  /// Breath words
  ///
  /// In en, this message translates to:
  /// **'breathe in'**
  String get breatheIn;

  /// Breath words
  ///
  /// In en, this message translates to:
  /// **'hold'**
  String get breatheHold;

  /// Breath words
  ///
  /// In en, this message translates to:
  /// **'breathe out'**
  String get breatheOut;

  /// Under the breath
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String timeLeft(Object time);

  /// Breathe pattern
  ///
  /// In en, this message translates to:
  /// **'Even'**
  String get patternEven;

  /// Breathe pattern
  ///
  /// In en, this message translates to:
  /// **'Longer out'**
  String get patternLongerOut;

  /// Breathe pattern
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get patternBox;

  /// Breathe switch
  ///
  /// In en, this message translates to:
  /// **'Gentle haptics'**
  String get gentleHaptics;

  /// Breathe, under the switch
  ///
  /// In en, this message translates to:
  /// **'Sound: off'**
  String get soundOff;

  /// Period chip
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// Period chip
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// Period chip
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// Title for the current week
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// Week title within a month
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} {month}'**
  String weekSameMonth(Object from, Object to, Object month);

  /// Week title across months
  ///
  /// In en, this message translates to:
  /// **'{from} {fromMonth} – {to} {toMonth}'**
  String weekTwoMonths(
    Object from,
    Object fromMonth,
    Object to,
    Object toMonth,
  );

  /// Title in another year
  ///
  /// In en, this message translates to:
  /// **'{title} {year}'**
  String titleAndYear(Object title, Object year);

  /// Screen reader: arrow
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// Screen reader: arrow
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// Screen reader: arrow
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get previousYear;

  /// Screen reader: arrow
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// Screen reader: arrow
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// Screen reader: arrow
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYear;

  /// Under the period chips
  ///
  /// In en, this message translates to:
  /// **'top: morning · bottom: evening'**
  String get calendarLegend;

  /// Heading of the list under the calendar
  ///
  /// In en, this message translates to:
  /// **'Recent days'**
  String get recentDays;

  /// Calendar column
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get dayLetterMon;

  /// Calendar column
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get dayLetterTue;

  /// Calendar column
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get dayLetterWed;

  /// Calendar column
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get dayLetterThu;

  /// Calendar column
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get dayLetterFri;

  /// Calendar column
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get dayLetterSat;

  /// Calendar column
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get dayLetterSun;

  /// Screen reader: a calendar day
  ///
  /// In en, this message translates to:
  /// **'{date}: morning {morning}, evening {evening}'**
  String daySummary(Object date, Object morning, Object evening);

  /// Screen reader: nothing recorded
  ///
  /// In en, this message translates to:
  /// **'blank'**
  String get blank;

  /// Patterns card
  ///
  /// In en, this message translates to:
  /// **'What we\'ve noticed'**
  String get noticedTitle;

  /// Pattern sentence
  ///
  /// In en, this message translates to:
  /// **'Evenings were calmer on days {what}.'**
  String eveningsCalmer(Object what);

  /// Pattern sentence
  ///
  /// In en, this message translates to:
  /// **'Mornings started brighter after {what}.'**
  String morningsBrighter(Object what);

  /// Pattern ending
  ///
  /// In en, this message translates to:
  /// **'you went outside'**
  String get patternOutside;

  /// Pattern ending
  ///
  /// In en, this message translates to:
  /// **'you stayed in'**
  String get patternStayedIn;

  /// Pattern ending
  ///
  /// In en, this message translates to:
  /// **'you got to your goal'**
  String get patternGoal;

  /// Pattern ending
  ///
  /// In en, this message translates to:
  /// **'without a goal'**
  String get patternNoGoal;

  /// Pattern ending
  ///
  /// In en, this message translates to:
  /// **'later evenings'**
  String get patternLater;

  /// Pattern ending
  ///
  /// In en, this message translates to:
  /// **'earlier evenings'**
  String get patternEarlier;

  /// Under the patterns
  ///
  /// In en, this message translates to:
  /// **'Based on all your days.'**
  String get basedOnAll;

  /// Day detail
  ///
  /// In en, this message translates to:
  /// **'no feeling recorded'**
  String get noFeeling;

  /// Day detail
  ///
  /// In en, this message translates to:
  /// **'Why: {why}'**
  String why(Object why);

  /// Day detail heading
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get detailGoal;

  /// Day detail heading
  ///
  /// In en, this message translates to:
  /// **'One good thing'**
  String get detailGoodThing;

  /// Day detail heading
  ///
  /// In en, this message translates to:
  /// **'The line'**
  String get detailLine;

  /// Day detail heading
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get detailNotes;

  /// Day detail: one note
  ///
  /// In en, this message translates to:
  /// **'{direction}: {note}'**
  String noteLabelled(Object direction, Object note);

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// Dates
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// A date with its weekday
  ///
  /// In en, this message translates to:
  /// **'{weekday} {day} {month}'**
  String fullDate(Object weekday, Object day, Object month);

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Morning reminder'**
  String get morningReminder;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Evening time and reminder'**
  String get eveningReminder;

  /// Settings, when notifications are off for the app
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Bookends'**
  String get notificationsOff;

  /// Button to the system setting
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openNotificationSettings;

  /// Under each reminder time when notifications are off
  ///
  /// In en, this message translates to:
  /// **'{time} · won\'t arrive'**
  String reminderWontArrive(Object time);

  /// Screen reader: a reminder's switch
  ///
  /// In en, this message translates to:
  /// **'{label} on'**
  String switchOn(Object label);

  /// Settings switch
  ///
  /// In en, this message translates to:
  /// **'Show feeling on widgets'**
  String get widgetPrivacy;

  /// Settings switch
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get haptics;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Reduced motion'**
  String get reducedMotion;

  /// Reduced motion choice
  ///
  /// In en, this message translates to:
  /// **'follow system'**
  String get motionSystem;

  /// Reduced motion choice
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get motionOn;

  /// Reduced motion choice
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get motionOff;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Feelings'**
  String get feelings;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Show or hide'**
  String get showOrHide;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportData;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteEverything;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Sync & backup'**
  String get syncAndBackup;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Help now'**
  String get helpNow;

  /// Settings row
  ///
  /// In en, this message translates to:
  /// **'Opens a helpline page'**
  String get helpNowHint;

  /// First confirmation
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get deleteAllTitle;

  /// First confirmation
  ///
  /// In en, this message translates to:
  /// **'Your days, lines, notes and settings on this phone will be removed.'**
  String get deleteAllBody;

  /// First confirmation
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// Second confirmation
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// Second confirmation
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get cannotBeUndone;

  /// About title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// About and licences
  ///
  /// In en, this message translates to:
  /// **'Version {version} (build {build})'**
  String version(Object version, Object build);

  /// Licences page
  ///
  /// In en, this message translates to:
  /// **'{version} (build {build})'**
  String versionShort(Object version, Object build);

  /// Build type
  ///
  /// In en, this message translates to:
  /// **'debug'**
  String get buildDebug;

  /// Build type
  ///
  /// In en, this message translates to:
  /// **'official'**
  String get buildOfficial;

  /// About link
  ///
  /// In en, this message translates to:
  /// **'Made by Gregory Allen Edwards'**
  String get madeBy;

  /// About
  ///
  /// In en, this message translates to:
  /// **'Free for life. No ads, no subscriptions. Open source.'**
  String get freeForLife;

  /// About link
  ///
  /// In en, this message translates to:
  /// **'Watch the channel'**
  String get watchChannel;

  /// About link
  ///
  /// In en, this message translates to:
  /// **'More free apps'**
  String get moreApps;

  /// About row
  ///
  /// In en, this message translates to:
  /// **'Tip the maker'**
  String get tipTheMaker;

  /// About row
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licences;

  /// About
  ///
  /// In en, this message translates to:
  /// **'Nothing leaves your phone.'**
  String get nothingLeaves;

  /// Widget before the morning
  ///
  /// In en, this message translates to:
  /// **'Tap to start'**
  String get widgetTapToStart;

  /// Widget label
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get widgetMorning;

  /// Widget footer, privacy switch on
  ///
  /// In en, this message translates to:
  /// **'no goal today'**
  String get widgetNoGoalToday;

  /// Widget in the evening
  ///
  /// In en, this message translates to:
  /// **'How are you now?'**
  String get widgetHowNow;

  /// Widget footer in the evening
  ///
  /// In en, this message translates to:
  /// **'This morning: {feeling}'**
  String widgetThisMorning(Object feeling);

  /// Widget footer in the evening
  ///
  /// In en, this message translates to:
  /// **'No check-in this morning'**
  String get widgetNoCheckIn;

  /// Bottom navigation
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get tabKitchen;

  /// Kitchen button, mornings
  ///
  /// In en, this message translates to:
  /// **'Make Toast'**
  String get makeToast;

  /// Kitchen button, evenings
  ///
  /// In en, this message translates to:
  /// **'Make Cocoa'**
  String get makeCocoa;

  /// Kitchen: character and expression
  ///
  /// In en, this message translates to:
  /// **'{name} · {expression}'**
  String characterLine(Object name, Object expression);

  /// Kitchen, morning window, visit done
  ///
  /// In en, this message translates to:
  /// **'Toast\'s done for today.'**
  String get toastDoneToday;

  /// Kitchen, evening window, visit done
  ///
  /// In en, this message translates to:
  /// **'Cocoa\'s done for today. Sleep well.'**
  String get cocoaDoneToday;

  /// Kitchen heading
  ///
  /// In en, this message translates to:
  /// **'YOUR KITCHEN'**
  String get sectionKitchen;

  /// Kitchen heading
  ///
  /// In en, this message translates to:
  /// **'TOAST\'S WINDOWSILL'**
  String get sectionWindowsill;

  /// Kitchen heading
  ///
  /// In en, this message translates to:
  /// **'COCOA\'S NIGHT SKY'**
  String get sectionSky;

  /// Kitchen heading
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK'**
  String get sectionWeek;

  /// Kitchen: which kitchen
  ///
  /// In en, this message translates to:
  /// **'{name} (kitchen {n} of {total})'**
  String kitchenOf(Object name, Object n, Object total);

  /// Kitchen: items in this kitchen
  ///
  /// In en, this message translates to:
  /// **'On the shelves: {items}'**
  String onTheShelves(Object items);

  /// Kitchen: items from earlier kitchens
  ///
  /// In en, this message translates to:
  /// **'Brought with you: {items}'**
  String broughtWithYou(Object items);

  /// Kitchen: an empty list
  ///
  /// In en, this message translates to:
  /// **'(none yet)'**
  String get noneYet;

  /// Kitchen: the plant growing
  ///
  /// In en, this message translates to:
  /// **'Growing now: {plant}, {stage} (stage {n} of {total})'**
  String growingNow(Object plant, Object stage, Object n, Object total);

  /// Kitchen: plants fully grown
  ///
  /// In en, this message translates to:
  /// **'On the windowsill: {plants}'**
  String onTheWindowsill(Object plants);

  /// Kitchen: the constellation being made
  ///
  /// In en, this message translates to:
  /// **'{name}: {n} of {total} stars'**
  String constellationStars(Object name, Object n, Object total);

  /// Kitchen: finished constellations
  ///
  /// In en, this message translates to:
  /// **'Constellations finished: {names}'**
  String constellationsFinished(Object names);

  /// Kitchen: days counted this week
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{A fresh week with Toast and Cocoa} =1{1 day with Toast and Cocoa} other{{count} days with Toast and Cocoa}}'**
  String daysThisWeek(int count);

  /// Kitchen: this week, fewer than 2 days
  ///
  /// In en, this message translates to:
  /// **'Next: something new on day 2 · a special week at day 5'**
  String get nextItemDay2;

  /// Kitchen: this week, 2 or 3 days
  ///
  /// In en, this message translates to:
  /// **'Next: something new on day 4 · a special week at day 5'**
  String get nextItemDay4;

  /// Kitchen: this week, 4 days
  ///
  /// In en, this message translates to:
  /// **'Next: a special week at day 5'**
  String get nextSpecial;

  /// Kitchen: this week, 5 days or more
  ///
  /// In en, this message translates to:
  /// **'A special week. Anything more is a bonus.'**
  String get weekSpecial;

  /// Kitchen button to the daytime moment
  ///
  /// In en, this message translates to:
  /// **'Breathe & focus'**
  String get breatheAndFocus;

  /// Expression of Toast or Cocoa, in words
  ///
  /// In en, this message translates to:
  /// **'sleepy'**
  String get expSleepy;

  /// Expression of Toast or Cocoa, in words
  ///
  /// In en, this message translates to:
  /// **'warm'**
  String get expWarm;

  /// Expression of Toast or Cocoa, in words
  ///
  /// In en, this message translates to:
  /// **'happy'**
  String get expHappy;

  /// Expression of Toast or Cocoa, in words
  ///
  /// In en, this message translates to:
  /// **'beaming'**
  String get expBeaming;

  /// Expression of Toast or Cocoa, in words
  ///
  /// In en, this message translates to:
  /// **'cool'**
  String get expCool;

  /// Expression of Toast or Cocoa, in words
  ///
  /// In en, this message translates to:
  /// **'warming'**
  String get expWarming;

  /// Expression of Toast or Cocoa, in words
  ///
  /// In en, this message translates to:
  /// **'cosy'**
  String get expCosy;

  /// Morning visit, first step button
  ///
  /// In en, this message translates to:
  /// **'Toast the bread'**
  String get toastTheBread;

  /// Morning visit, button
  ///
  /// In en, this message translates to:
  /// **'Add butter'**
  String get addButter;

  /// Morning visit, button
  ///
  /// In en, this message translates to:
  /// **'Add jam'**
  String get addJam;

  /// Morning visit, first step, Toast says
  ///
  /// In en, this message translates to:
  /// **'Good morning. Shall we get toasting?'**
  String get toastWakes;

  /// Evening visit, first step button
  ///
  /// In en, this message translates to:
  /// **'Warm the milk'**
  String get warmTheMilk;

  /// Evening visit, button
  ///
  /// In en, this message translates to:
  /// **'Stir it in'**
  String get stirItIn;

  /// Evening visit, button
  ///
  /// In en, this message translates to:
  /// **'Add cream and a marshmallow'**
  String get addCreamAndMarshmallow;

  /// Evening visit, first step, Cocoa says
  ///
  /// In en, this message translates to:
  /// **'Good evening. Shall we warm the milk?'**
  String get cocoaStarts;

  /// Evening rewards, button
  ///
  /// In en, this message translates to:
  /// **'Goodnight'**
  String get goodnightButton;

  /// Rewards screen title
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get whatHappened;

  /// Rewards after a morning
  ///
  /// In en, this message translates to:
  /// **'Your {plant} grew: now {stage} (stage {n} of {total}).'**
  String plantGrew(Object plant, Object stage, Object n, Object total);

  /// Rewards after a morning
  ///
  /// In en, this message translates to:
  /// **'Your {plant} is fully grown and joins the windowsill. A new {next} seed is planted.'**
  String plantDone(Object plant, Object next);

  /// Rewards: an item arrived
  ///
  /// In en, this message translates to:
  /// **'Something new in the kitchen: {item}.'**
  String newItem(Object item);

  /// Rewards after an evening
  ///
  /// In en, this message translates to:
  /// **'A new star in {constellation} ({n} of {total}).'**
  String newStar(Object constellation, Object n, Object total);

  /// Rewards after an evening, with a good thing
  ///
  /// In en, this message translates to:
  /// **'This star: {good}.'**
  String thisStar(Object good);

  /// Rewards after an evening
  ///
  /// In en, this message translates to:
  /// **'{name} is complete. A new constellation begins: {next}.'**
  String constellationComplete(Object name, Object next);

  /// Weekly celebration, Toast
  ///
  /// In en, this message translates to:
  /// **'Five days! Look at us.'**
  String get celebrationToast;

  /// Weekly celebration, Cocoa
  ///
  /// In en, this message translates to:
  /// **'What a lovely week. Thank you for coming.'**
  String get celebrationCocoa;

  /// Rewards: a move to the next kitchen
  ///
  /// In en, this message translates to:
  /// **'Time for a new kitchen: {name}. Everything comes with you.'**
  String newKitchen(Object name);

  /// A plant name used again
  ///
  /// In en, this message translates to:
  /// **'{name} {numeral}'**
  String plantRepeat(Object name, Object numeral);

  /// A constellation name used again
  ///
  /// In en, this message translates to:
  /// **'{name} {numeral}'**
  String constellationRepeat(Object name, Object numeral);

  /// Stage of a plant
  ///
  /// In en, this message translates to:
  /// **'seed'**
  String get stageSeed;

  /// Stage of a plant
  ///
  /// In en, this message translates to:
  /// **'sprout'**
  String get stageSprout;

  /// Stage of a plant
  ///
  /// In en, this message translates to:
  /// **'leafy'**
  String get stageLeafy;

  /// Stage of a plant
  ///
  /// In en, this message translates to:
  /// **'budding'**
  String get stageBudding;

  /// Stage of a plant
  ///
  /// In en, this message translates to:
  /// **'in flower'**
  String get stageInFlower;

  /// Name of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'The small kitchenette'**
  String get kitchen1Name;

  /// What kitchen 1 has
  ///
  /// In en, this message translates to:
  /// **'a two-ring hob, one window, one chair'**
  String get kitchen1Desc;

  /// Name of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'The bright kitchen'**
  String get kitchen2Name;

  /// What kitchen 2 has
  ///
  /// In en, this message translates to:
  /// **'a bigger window and a table for two'**
  String get kitchen2Desc;

  /// Name of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'The cottage kitchen'**
  String get kitchen3Name;

  /// What kitchen 3 has
  ///
  /// In en, this message translates to:
  /// **'a deep sink and a painted dresser'**
  String get kitchen3Desc;

  /// Name of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'The garden kitchen'**
  String get kitchen4Name;

  /// What kitchen 4 has
  ///
  /// In en, this message translates to:
  /// **'a door that opens onto a little garden'**
  String get kitchen4Desc;

  /// Name of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'The big warm kitchen'**
  String get kitchen5Name;

  /// What kitchen 5 has
  ///
  /// In en, this message translates to:
  /// **'a range cooker and a long table'**
  String get kitchen5Desc;

  /// Small item 1 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'kettle'**
  String get kitchen1Small1;

  /// Small item 2 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'tea towel'**
  String get kitchen1Small2;

  /// Small item 3 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'egg cup'**
  String get kitchen1Small3;

  /// Small item 4 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'jam jar'**
  String get kitchen1Small4;

  /// Small item 5 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'wooden spoon'**
  String get kitchen1Small5;

  /// Small item 6 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'sugar bowl'**
  String get kitchen1Small6;

  /// Small item 7 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'toast rack'**
  String get kitchen1Small7;

  /// Small item 8 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'salt and pepper'**
  String get kitchen1Small8;

  /// Small item 1 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'fruit bowl'**
  String get kitchen2Small1;

  /// Small item 2 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'honey pot'**
  String get kitchen2Small2;

  /// Small item 3 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'bread bin'**
  String get kitchen2Small3;

  /// Small item 4 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'measuring jug'**
  String get kitchen2Small4;

  /// Small item 5 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'oven gloves'**
  String get kitchen2Small5;

  /// Small item 6 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'a second mug'**
  String get kitchen2Small6;

  /// Small item 7 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'a spice rack'**
  String get kitchen2Small7;

  /// Small item 8 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'a biscuit tin'**
  String get kitchen2Small8;

  /// Small item 1 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'butter dish'**
  String get kitchen3Small1;

  /// Small item 2 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'cake stand'**
  String get kitchen3Small2;

  /// Small item 3 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'cheese board'**
  String get kitchen3Small3;

  /// Small item 4 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'a jug of flowers'**
  String get kitchen3Small4;

  /// Small item 5 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'a recipe card box'**
  String get kitchen3Small5;

  /// Small item 6 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'a tea caddy'**
  String get kitchen3Small6;

  /// Small item 7 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'a hook for aprons'**
  String get kitchen3Small7;

  /// Small item 8 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'a striped apron'**
  String get kitchen3Small8;

  /// Small item 1 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'watering can'**
  String get kitchen4Small1;

  /// Small item 2 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'flower pot'**
  String get kitchen4Small2;

  /// Small item 3 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'garden gloves'**
  String get kitchen4Small3;

  /// Small item 4 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'a basket'**
  String get kitchen4Small4;

  /// Small item 5 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'a bird feeder'**
  String get kitchen4Small5;

  /// Small item 6 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'a string of bunting'**
  String get kitchen4Small6;

  /// Small item 7 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'a pinboard'**
  String get kitchen4Small7;

  /// Small item 8 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'a doormat'**
  String get kitchen4Small8;

  /// Small item 1 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'candlesticks'**
  String get kitchen5Small1;

  /// Small item 2 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a fruit press'**
  String get kitchen5Small2;

  /// Small item 3 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a bread board'**
  String get kitchen5Small3;

  /// Small item 4 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a pie dish'**
  String get kitchen5Small4;

  /// Small item 5 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a gravy boat'**
  String get kitchen5Small5;

  /// Small item 6 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a soup tureen'**
  String get kitchen5Small6;

  /// Small item 7 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a big jug'**
  String get kitchen5Small7;

  /// Small item 8 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a cake tin'**
  String get kitchen5Small8;

  /// Important item 1 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'a proper toaster'**
  String get kitchen1Important1;

  /// Important item 2 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'a milk pan'**
  String get kitchen1Important2;

  /// Important item 3 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'a cushion for the chair'**
  String get kitchen1Important3;

  /// Important item 4 of kitchen 1
  ///
  /// In en, this message translates to:
  /// **'a little radio'**
  String get kitchen1Important4;

  /// Important item 1 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'a teapot'**
  String get kitchen2Important1;

  /// Important item 2 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'a rug'**
  String get kitchen2Important2;

  /// Important item 3 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'a wall clock'**
  String get kitchen2Important3;

  /// Important item 4 of kitchen 2
  ///
  /// In en, this message translates to:
  /// **'a bookshelf of cookbooks'**
  String get kitchen2Important4;

  /// Important item 1 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'a painted dresser'**
  String get kitchen3Important1;

  /// Important item 2 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'a rocking chair'**
  String get kitchen3Important2;

  /// Important item 3 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'a pantry door'**
  String get kitchen3Important3;

  /// Important item 4 of kitchen 3
  ///
  /// In en, this message translates to:
  /// **'a window seat'**
  String get kitchen3Important4;

  /// Important item 1 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'a bench by the door'**
  String get kitchen4Important1;

  /// Important item 2 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'a herb planter'**
  String get kitchen4Important2;

  /// Important item 3 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'an outdoor lamp'**
  String get kitchen4Important3;

  /// Important item 4 of kitchen 4
  ///
  /// In en, this message translates to:
  /// **'a little greenhouse'**
  String get kitchen4Important4;

  /// Important item 1 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a long table'**
  String get kitchen5Important1;

  /// Important item 2 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a range cooker'**
  String get kitchen5Important2;

  /// Important item 3 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'an armchair by the fire'**
  String get kitchen5Important3;

  /// Important item 4 of kitchen 5
  ///
  /// In en, this message translates to:
  /// **'a grandfather clock'**
  String get kitchen5Important4;

  /// Little extra 1
  ///
  /// In en, this message translates to:
  /// **'another jam jar'**
  String get littleExtra1;

  /// Little extra 2
  ///
  /// In en, this message translates to:
  /// **'a new tea towel'**
  String get littleExtra2;

  /// Little extra 3
  ///
  /// In en, this message translates to:
  /// **'a fresh loaf'**
  String get littleExtra3;

  /// Little extra 4
  ///
  /// In en, this message translates to:
  /// **'a pot of honey'**
  String get littleExtra4;

  /// Little extra 5
  ///
  /// In en, this message translates to:
  /// **'a bag of marshmallows'**
  String get littleExtra5;

  /// Little extra 6
  ///
  /// In en, this message translates to:
  /// **'a new candle'**
  String get littleExtra6;

  /// Little extra 7
  ///
  /// In en, this message translates to:
  /// **'a postcard for the pinboard'**
  String get littleExtra7;

  /// Little extra 8
  ///
  /// In en, this message translates to:
  /// **'a pair of slippers by the door'**
  String get littleExtra8;

  /// Keepsake 1
  ///
  /// In en, this message translates to:
  /// **'a photo frame'**
  String get keepsake1;

  /// Keepsake 2
  ///
  /// In en, this message translates to:
  /// **'a patchwork quilt'**
  String get keepsake2;

  /// Keepsake 3
  ///
  /// In en, this message translates to:
  /// **'a music box'**
  String get keepsake3;

  /// Keepsake 4
  ///
  /// In en, this message translates to:
  /// **'a snow globe'**
  String get keepsake4;

  /// Keepsake 5
  ///
  /// In en, this message translates to:
  /// **'a hand-written recipe'**
  String get keepsake5;

  /// Keepsake 6
  ///
  /// In en, this message translates to:
  /// **'a vase of sunflowers'**
  String get keepsake6;

  /// Plant 1
  ///
  /// In en, this message translates to:
  /// **'Basil'**
  String get plant1;

  /// Plant 2
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get plant2;

  /// Plant 3
  ///
  /// In en, this message translates to:
  /// **'Chives'**
  String get plant3;

  /// Plant 4
  ///
  /// In en, this message translates to:
  /// **'Parsley'**
  String get plant4;

  /// Plant 5
  ///
  /// In en, this message translates to:
  /// **'Thyme'**
  String get plant5;

  /// Plant 6
  ///
  /// In en, this message translates to:
  /// **'Rosemary'**
  String get plant6;

  /// Plant 7
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get plant7;

  /// Plant 8
  ///
  /// In en, this message translates to:
  /// **'Chamomile'**
  String get plant8;

  /// Plant 9
  ///
  /// In en, this message translates to:
  /// **'Geranium'**
  String get plant9;

  /// Plant 10
  ///
  /// In en, this message translates to:
  /// **'Sunflower'**
  String get plant10;

  /// Constellation 1
  ///
  /// In en, this message translates to:
  /// **'The Teaspoon'**
  String get constellation1;

  /// Constellation 2
  ///
  /// In en, this message translates to:
  /// **'The Kettle'**
  String get constellation2;

  /// Constellation 3
  ///
  /// In en, this message translates to:
  /// **'The Slipper'**
  String get constellation3;

  /// Constellation 4
  ///
  /// In en, this message translates to:
  /// **'The Open Door'**
  String get constellation4;

  /// Constellation 5
  ///
  /// In en, this message translates to:
  /// **'The Jam Jar'**
  String get constellation5;

  /// Constellation 6
  ///
  /// In en, this message translates to:
  /// **'The Warm Hands'**
  String get constellation6;

  /// Constellation 7
  ///
  /// In en, this message translates to:
  /// **'The Long Table'**
  String get constellation7;

  /// Constellation 8
  ///
  /// In en, this message translates to:
  /// **'The Window Seat'**
  String get constellation8;

  /// Constellation 9
  ///
  /// In en, this message translates to:
  /// **'The Lantern'**
  String get constellation9;

  /// Constellation 10
  ///
  /// In en, this message translates to:
  /// **'The Bread Loaf'**
  String get constellation10;

  /// Constellation 11
  ///
  /// In en, this message translates to:
  /// **'The Armchair'**
  String get constellation11;

  /// Constellation 12
  ///
  /// In en, this message translates to:
  /// **'The Little Boat'**
  String get constellation12;

  /// Screen reader: a character and how they look
  ///
  /// In en, this message translates to:
  /// **'{announcement}, {expression}'**
  String announceWithExpression(Object announcement, Object expression);

  /// Settings switch, after a week with no visit
  ///
  /// In en, this message translates to:
  /// **'Reminders paused while you were away'**
  String get remindersPaused;

  /// Kitchen, once, after a long time away
  ///
  /// In en, this message translates to:
  /// **'There you are. Good to see you.'**
  String get welcomeBack;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
