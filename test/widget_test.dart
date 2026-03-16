import 'package:flutter_test/flutter_test.dart';
import 'package:water_sort/main.dart';
import 'package:water_sort/services/audio_manager.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    final audioManager = AudioManager();
    await tester.pumpWidget(WaterSortApp(audioManager: audioManager));

    // Verify that the title is present (or at least game screen renders)
    expect(find.byType(WaterSortApp), findsOneWidget);
  });
}
