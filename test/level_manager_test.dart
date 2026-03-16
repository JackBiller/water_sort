import 'package:flutter_test/flutter_test.dart';
import 'package:water_sort/models/level_manager.dart';
import 'package:water_sort/models/level_data.dart';

void main() {
  group('LevelManager Tests', () {
    test('Level 1 generation should have 3 colors', () {
      LevelData level = LevelManager.generateLevel(1);
      expect(level.id, 1);
      
      int colorCount = level.initialBottles.expand((b) => b).toSet().length;
      expect(colorCount, 3);
      expect(level.initialBottles.length, 5); // 3 colors + 2 empty
    });

    test('Level 10 generation should have 5 colors', () {
      LevelData level = LevelManager.generateLevel(10);
      expect(level.id, 10);
      
      int colorCount = level.initialBottles.expand((b) => b).toSet().length;
      expect(colorCount, 5);
      expect(level.initialBottles.length, 7); // 5 colors + 2 empty
    });

    test('Level 21 generation should have progressive difficulty', () {
      LevelData level = LevelManager.generateLevel(21);
      expect(level.id, 21);
      
      int colorCount = level.initialBottles.expand((b) => b).toSet().length;
      
      // Based on formula: min(10, 5 + (21-20)//10) = 5
      expect(colorCount, 5);
    });

    test('Generated level should not have any completed bottles', () {
      for (int i = 0; i < 50; i++) { // Test 50 random levels
        LevelData level = LevelManager.generateLevel(i + 1);
        for (var bottleColors in level.initialBottles) {
          if (bottleColors.length == 4 && bottleColors.every((c) => c == bottleColors.first)) {
            fail("Level ${i + 1} started with a completed bottle!");
          }
        }
      }
    });
  });
}
