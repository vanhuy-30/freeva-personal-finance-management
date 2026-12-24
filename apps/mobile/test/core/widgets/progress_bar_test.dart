import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/widgets/progress_bar.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('MOB-P6-022 the track keeps its full width at any value', (
    t,
  ) async {
    for (final value in [0.0, 0.78]) {
      await t.pumpWidget(
        testApp(
          SizedBox(
            width: 200,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [FreevaProgressBar(value: value)],
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(FreevaProgressBar)).width, 200);
    }
  });
}
