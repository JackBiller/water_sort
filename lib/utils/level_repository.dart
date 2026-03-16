import 'package:flutter/material.dart';
import '../models/level_data.dart';

class LevelRepository {
  static final List<LevelData> levels = [
    // Level 1: Easy (2 filled, 1 empty)
    LevelData(
      id: 1,
      initialBottles: [
        [Colors.red, Colors.blue, Colors.red, Colors.blue],
        [Colors.blue, Colors.red, Colors.blue, Colors.red],
        [],
      ],
    ),
    // Level 2: Medium (3 filled, 2 empty)
    LevelData(
      id: 2,
      initialBottles: [
        [Colors.red, Colors.green, Colors.blue, Colors.red],
        [Colors.green, Colors.blue, Colors.red, Colors.green],
        [Colors.blue, Colors.red, Colors.green, Colors.blue],
        [],
        [],
      ],
    ),
    // Level 3: Harder (4 filled, 2 empty)
    LevelData(
      id: 3,
      initialBottles: [
        [Colors.red, Colors.green, Colors.blue, Colors.amber],
        [Colors.green, Colors.amber, Colors.red, Colors.blue],
        [Colors.blue, Colors.red, Colors.amber, Colors.green],
        [Colors.amber, Colors.blue, Colors.green, Colors.red],
        [],
        [],
      ],
    ),
  ];
}
