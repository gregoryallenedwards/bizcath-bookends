// Copyright the BizCath contributors.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Text on screen now that does not fit: ellipsised, or wider than its space.
Set<String> cutOffText(WidgetTester tester) {
  final found = <String>{};
  void visit(RenderObject object) {
    if (object is RenderParagraph && object.hasSize) {
      final text = object.text.toPlainText();
      final tooWide =
          !object.softWrap &&
          object.getMaxIntrinsicWidth(double.infinity) > object.size.width + 1;
      if (text.trim().isNotEmpty && (object.didExceedMaxLines || tooWide)) {
        found.add(text);
      }
    }
    object.visitChildrenForSemantics(visit);
  }

  for (final view in tester.binding.renderViews) {
    view.visitChildrenForSemantics(visit);
  }
  return found;
}
