import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krishe_mrv_courier/core/theme/app_theme.dart';
import 'package:krishe_mrv_courier/features/courier/domain/models/courier_visual_state.dart';
import 'package:krishe_mrv_courier/features/courier/presentation/widgets/courier_state_display.dart';

void main() {
  testWidgets('CourierStateDisplay renders all four visual states', (tester) async {
    for (final state in CourierVisualState.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.deepEarth,
          home: Scaffold(
            body: CourierStateDisplay(state: state),
          ),
        ),
      );

      final title = switch (state) {
        CourierVisualState.scanning => 'Scanning',
        CourierVisualState.syncing => 'Syncing',
        CourierVisualState.buffered => 'Buffered',
        CourierVisualState.uploading => 'Uploading',
      };

      expect(find.text(title), findsOneWidget);
    }
  });
}
