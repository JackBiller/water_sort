import 'package:flutter/material.dart';

class Bottle {
  final int capacity;
  final List<Color> colors;

  Bottle({this.capacity = 4, List<Color>? colors})
      : colors = colors ?? [];

  bool get isFull => colors.length >= capacity;
  bool get isEmpty => colors.isEmpty;
  bool get isCompleted => isFull && colors.every((c) => c == colors.first);

  Color? get topColor => isEmpty ? null : colors.last;

  int get emptySpace => capacity - colors.length;

  /// Retorna as cores contíguas no topo do frasco, caso existam blocos da mesma cor
  int countTopColor() {
    if (isEmpty) return 0;
    int count = 0;
    Color top = colors.last;
    for (int i = colors.length - 1; i >= 0; i--) {
      if (colors[i] == top) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  bool canAddColor(Color color) {
    if (isFull) return false;
    if (isEmpty) return true;
    return topColor == color;
  }

  void addColor(Color color) {
    if (canAddColor(color)) {
      colors.add(color);
    }
  }

  Color? removeColor() {
    if (isEmpty) return null;
    return colors.removeLast();
  }

  Bottle clone() {
    return Bottle(capacity: capacity, colors: List.from(colors));
  }
}
