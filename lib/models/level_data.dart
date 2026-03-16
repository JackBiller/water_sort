import 'package:flutter/material.dart';

class LevelData {
  final int id;
  final List<List<Color>> initialBottles;
  final int bottleCapacity;

  LevelData({
    required this.id,
    required this.initialBottles,
    this.bottleCapacity = 4,
  });
}
