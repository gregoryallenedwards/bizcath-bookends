// Copyright the BizCath contributors.
import 'package:bookends/domain/models/visit.dart';
import 'package:bookends/ui/kitchen/kitchen_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  late TestApp app;
  late KitchenViewModel viewModel;

  setUp(() async {
    app = await TestApp.loaded(now: DateTime(2026, 11, 26, 9));
    viewModel = KitchenViewModel(
      clock: app.deps.clock,
      days: app.deps.days,
      visits: app.deps.visits,
      away: app.deps.away,
      settings: app.deps.settings,
      focus: app.deps.focus,
    );
  });
  tearDown(() async {
    viewModel.dispose();
    await app.deps.close();
  });

  Visit visit(int day, VisitKind kind) => Visit(
    day: DateTime(2026, 11, day),
    kind: kind,
    completedAt: DateTime(2026, 11, day, kind == VisitKind.morning ? 8 : 21),
  );

  test('greets by the time of day', () {
    String at(int hour, int minute) {
      app.time = DateTime(2026, 11, 26, hour, minute);
      return viewModel.greeting;
    }

    expect(at(11, 59), 'Good morning');
    expect(at(12, 0), 'Good afternoon');
    expect(at(16, 59), 'Good afternoon');
    expect(at(17, 0), 'Good evening');
  });

  test('offers Toast in the morning window and Cocoa in the evening', () async {
    expect(viewModel.makeToastOffered, isTrue);
    expect(viewModel.makeCocoaOffered, isFalse);
    expect(viewModel.isDark, isFalse);

    await app.deps.visits.record(visit(26, VisitKind.morning));
    expect(viewModel.makeToastOffered, isFalse);
    expect(viewModel.makeCocoaOffered, isFalse);

    app.time = DateTime(2026, 11, 26, 21, 30);
    expect(viewModel.makeCocoaOffered, isTrue);
    expect(viewModel.isDark, isTrue);

    await app.deps.visits.record(visit(26, VisitKind.evening));
    expect(viewModel.makeCocoaOffered, isFalse);
  });

  test('a morning not made by the evening time is not offered', () {
    app.time = DateTime(2026, 11, 26, 21, 30);
    expect(viewModel.makeToastOffered, isFalse);
    expect(viewModel.makeCocoaOffered, isTrue);
  });

  test('after midnight it is still the evening, until 04:00', () {
    app.time = DateTime(2026, 11, 27, 1);
    expect(viewModel.makeCocoaOffered, isTrue);
    app.time = DateTime(2026, 11, 27, 4);
    expect(viewModel.makeToastOffered, isTrue);
  });

  test('a new kitchen shows its first lines', () {
    expect(viewModel.kitchenLine, 'The small kitchenette (kitchen 1 of 5)');
    expect(
      viewModel.kitchenDescriptionLine,
      'a two-ring hob, one window, one chair',
    );
    expect(viewModel.shelvesLine, 'On the shelves: (none yet)');
    expect(viewModel.broughtLine, 'Brought with you: (none yet)');
    expect(viewModel.growingLine, 'Growing now: Basil, seed (stage 1 of 5)');
    expect(viewModel.windowsillLine, 'On the windowsill: (none yet)');
    expect(viewModel.skyLine, 'The Teaspoon: 0 of 7 stars');
    expect(viewModel.finishedLine, 'Constellations finished: (none yet)');
    expect(viewModel.daysLine, 'A fresh week with Toast and Cocoa');
    expect(
      viewModel.nextLine,
      'Next: something new on day 2 · a special week at day 5',
    );
  });

  test('the lines follow what has been earned', () async {
    // Thursday 26 November: Monday to Thursday, mornings and evenings.
    for (var day = 23; day <= 26; day++) {
      await app.deps.visits.record(visit(day, VisitKind.morning));
      if (day < 26) await app.deps.visits.record(visit(day, VisitKind.evening));
    }
    expect(viewModel.daysLine, '4 days with Toast and Cocoa');
    expect(viewModel.nextLine, 'Next: a special week at day 5');
    expect(viewModel.shelvesLine, 'On the shelves: kettle, tea towel');
    expect(viewModel.growingLine, 'Growing now: Mint, seed (stage 1 of 5)');
    expect(viewModel.windowsillLine, 'On the windowsill: Basil');
    expect(viewModel.skyLine, 'The Teaspoon: 3 of 7 stars');

    await app.deps.visits.record(visit(27, VisitKind.morning));
    app.time = DateTime(2026, 11, 27, 9);
    expect(viewModel.daysLine, '5 days with Toast and Cocoa');
    expect(viewModel.nextLine, 'A special week. Anything more is a bonus.');
  });

  test('never speaks of days not visited', () async {
    for (var day = 23; day <= 27; day += 2) {
      await app.deps.visits.record(visit(day, VisitKind.morning));
    }
    final all = [
      viewModel.daysLine,
      viewModel.nextLine,
      viewModel.kitchenLine,
      viewModel.growingLine,
    ].join(' ').toLowerCase();
    for (final word in ['missed', 'lost', 'broke', 'streak', 'catch up']) {
      expect(all, isNot(contains(word)));
    }
  });

  test('says hello once after a long time away', () async {
    expect(viewModel.welcomeBack, isFalse);
    await app.deps.visits.record(visit(10, VisitKind.morning));
    expect(viewModel.welcomeBack, isTrue);
    await viewModel.welcomed();
    expect(viewModel.welcomeBack, isFalse);
  });
}
