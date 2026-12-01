// Copyright the BizCath contributors.
import 'feeling.dart';

enum ReducedMotion { system, on, off }

/// Times are minutes after midnight.
class AppSettings {
  const AppSettings({
    this.morningMinutes = 7 * 60 + 30,
    this.eveningMinutes = 21 * 60 + 30,
    this.morningReminderOn = true,
    this.eveningReminderOn = true,
    this.haptics = true,
    this.reducedMotion = ReducedMotion.system,
    this.hiddenFeelings = const {},
    this.useMyLines = true,
    this.firstRunDone = false,
    this.firstName,
    this.backgroundSound = false,
    this.widgetFeelingAndGoal = false,
  });

  final int morningMinutes;
  final int eveningMinutes;
  final bool morningReminderOn;
  final bool eveningReminderOn;
  final bool haptics;
  final ReducedMotion reducedMotion;
  final Set<Feeling> hiddenFeelings;
  final bool useMyLines;
  final bool firstRunDone;
  final String? firstName;

  /// Focus session sound; the prototype plays nothing.
  final bool backgroundSound;

  /// Off, so that a home screen others can see shows nothing private.
  final bool widgetFeelingAndGoal;

  List<Feeling> get visibleFeelings => [
    for (final feeling in Feeling.values)
      if (!hiddenFeelings.contains(feeling)) feeling,
  ];

  /// A copy with the given values changed. A null leaves a value as it is.
  AppSettings copyWith({
    int? morningMinutes,
    int? eveningMinutes,
    bool? morningReminderOn,
    bool? eveningReminderOn,
    bool? haptics,
    ReducedMotion? reducedMotion,
    Set<Feeling>? hiddenFeelings,
    bool? useMyLines,
    bool? firstRunDone,
    String? firstName,
    bool? backgroundSound,
    bool? widgetFeelingAndGoal,
  }) => AppSettings(
    morningMinutes: morningMinutes ?? this.morningMinutes,
    eveningMinutes: eveningMinutes ?? this.eveningMinutes,
    morningReminderOn: morningReminderOn ?? this.morningReminderOn,
    eveningReminderOn: eveningReminderOn ?? this.eveningReminderOn,
    haptics: haptics ?? this.haptics,
    reducedMotion: reducedMotion ?? this.reducedMotion,
    hiddenFeelings: hiddenFeelings ?? this.hiddenFeelings,
    useMyLines: useMyLines ?? this.useMyLines,
    firstRunDone: firstRunDone ?? this.firstRunDone,
    firstName: firstName ?? this.firstName,
    backgroundSound: backgroundSound ?? this.backgroundSound,
    widgetFeelingAndGoal: widgetFeelingAndGoal ?? this.widgetFeelingAndGoal,
  );
}
