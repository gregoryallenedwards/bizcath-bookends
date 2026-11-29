// Copyright the BizCath contributors.
import 'package:bookends/domain/models/steady.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support.dart';

void main() {
  test('keeps sessions and finds them by their day', () async {
    final app = await TestApp.loaded();
    addTearDown(app.deps.close);
    await app.deps.steady.add(
      SteadySession(
        kind: SteadyKind.ground,
        lengthMinutes: 3,
        startedAt: DateTime(2026, 11, 27, 2),
        completed: false,
      ),
    );
    await app.deps.steady.load();
    expect(app.deps.steady.all.single.completed, isFalse);
    expect(app.deps.steady.on(DateTime(2026, 11, 26)), hasLength(1));
    expect(app.deps.steady.on(DateTime(2026, 11, 27)), isEmpty);
  });
}
