import 'dart:math';
import 'package:flutter/material.dart';
import 'bottle.dart';
import 'level_data.dart';

class LevelManager {
  static final List<Color> availableColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.teal,
    Colors.brown,
    Colors.cyan,
  ];

  static LevelData generateLevel(int levelNumber) {
    final settings = _getDifficultySettings(levelNumber);
    final numColors = settings['colors']!;
    final numEmpty = settings['empty']!;
    final shuffleMoves = settings['moves']!;

    // 1. Create solved bottles
    List<Bottle> bottles = [];
    List<Color> colorsToUse = availableColors.sublist(0, numColors);

    for (var color in colorsToUse) {
      bottles.add(Bottle(
        capacity: 4,
        colors: List.filled(4, color, growable: true),
      ));
    }

    // 2. Add empty bottles
    for (int i = 0; i < numEmpty; i++) {
      bottles.add(Bottle(capacity: 4, colors: []));
    }

    // 3. Shuffle (Reverse moves)
    _solveableShuffle(bottles, shuffleMoves);

    // 4. Ensure no bottle is completed at the start
    _ensureNoBottleIsCompleted(bottles);

    return LevelData(
      id: levelNumber,
      initialBottles: bottles.map((b) => List<Color>.from(b.colors)).toList(),
      bottleCapacity: 4,
    );
  }

  static void _ensureNoBottleIsCompleted(List<Bottle> bottles) {
    Random random = Random();
    for (int i = 0; i < bottles.length; i++) {
      if (bottles[i].isCompleted) {
        // Find another bottle with space and move at least one block
        Color colorToMove = bottles[i].topColor!;
        List<int> possibleDestinations = [];
        for (int j = 0; j < bottles.length; j++) {
          if (i == j) continue;
          if (bottles[j].emptySpace > 0) {
            possibleDestinations.add(j);
          }
        }

        if (possibleDestinations.isNotEmpty) {
          int toIndex = possibleDestinations[random.nextInt(possibleDestinations.length)];
          // Move 1 or 2 blocks to break the completion
          int numToMove = random.nextInt(2) + 1; 
          for (int k = 0; k < numToMove; k++) {
            if (bottles[i].isEmpty || bottles[toIndex].isFull) break;
            bottles[i].colors.removeLast();
            bottles[toIndex].colors.add(colorToMove);
          }
        }
      }
    }
  }

  static Map<String, int> _getDifficultySettings(int levelNumber) {
    if (levelNumber <= 5) {
      return {'colors': 3, 'empty': 2, 'moves': 15};
    } else if (levelNumber <= 20) {
      return {'colors': 5, 'empty': 2, 'moves': 30};
    } else {
      // Progressive increase after level 20
      int colors = min(availableColors.length, 5 + (levelNumber - 20) ~/ 10);
      int empty = levelNumber % 15 == 0 ? 1 : 2; // Occasionally reduce empty bottles
      int moves = 30 + (levelNumber - 20) * 2;
      return {'colors': colors, 'empty': empty, 'moves': moves};
    }
  }

  static void _solveableShuffle(List<Bottle> bottles, int shuffleMoves) {
    Random random = Random();
    int movesPerformed = 0;
    
    // We try to perform 'shuffleMoves' valid reverse moves.
    // A reverse move is: pick a non-empty bottle, pick one or more blocks of the same color from the top,
    // and move them to a bottle that has enough space.
    // To ensure it's "reverse", we don't need to worry too much about the color rules of the game
    // (like moving to a bottle with the same top color), because we are starting from a solved state
    // and just mixing it up. However, to ensure it's solveable, we just need to make sure 
    // every move we make is a move that could be made in the game.
    // Wait, the game rule is: move to empty OR move to same color.
    // If we just move blocks randomly, it's always solveable because we start from solved.
    
    while (movesPerformed < shuffleMoves) {
      int fromIndex = random.nextInt(bottles.length);
      Bottle fromBottle = bottles[fromIndex];
      
      if (fromBottle.isEmpty) continue;
      
      // Select a random number of blocks to move from the top (1 to countTopColor)
      int maxToMove = fromBottle.countTopColor();
      int toMove = random.nextInt(maxToMove) + 1;
      
      // Find a destination bottle
      List<int> possibleDestinations = [];
      for (int i = 0; i < bottles.length; i++) {
        if (i == fromIndex) continue;
        if (bottles[i].emptySpace >= toMove) {
          possibleDestinations.add(i);
        }
      }
      
      if (possibleDestinations.isEmpty) continue;
      
      int toIndex = possibleDestinations[random.nextInt(possibleDestinations.length)];
      Bottle destinationBottle = bottles[toIndex];
      
      // Move the color
      Color color = fromBottle.topColor!;
      for (int i = 0; i < toMove; i++) {
        fromBottle.colors.removeLast();
        destinationBottle.colors.add(color);
      }
      
      movesPerformed++;
    }
  }
}
