import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bottle.dart';
import 'level_manager.dart';
import 'level_data.dart';

class GameEngine extends ChangeNotifier {
  List<Bottle> bottles = [];
  int? selectedBottleIndex;
  int currentLevelIndex = 1; // Start from level 1
  int extraBottlesAdded = 0;
  
  // To store the initial state of the current level for restart
  LevelData? _currentLevelData;

  GameEngine() {
    _loadProgress().catchError((e) {
      debugPrint("Erro ao carregar progresso: $e");
    }).whenComplete(() {
      _initLevel();
    });
  }

  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      currentLevelIndex = prefs.getInt('current_level') ?? 1;
    } catch (e) {
      debugPrint("SharedPreferences não disponível: $e");
      currentLevelIndex = 1;
    }
    notifyListeners();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('current_level', currentLevelIndex);
  }

  void restartLevel() {
    selectedBottleIndex = null;
    if (_currentLevelData != null) {
      _applyLevelData(_currentLevelData!);
    }
    notifyListeners();
  }

  void nextLevel() {
    currentLevelIndex++;
    _saveProgress();
    _initLevel();
    notifyListeners();
  }

  bool get isLevelCompleted {
    if (bottles.isEmpty) return false;
    for (var bottle in bottles) {
      if (!bottle.isEmpty && !bottle.isCompleted) return false;
    }
    return true;
  }

  bool get canAddExtraBottle => extraBottlesAdded < 1;

  void addExtraBottle() {
    if (canAddExtraBottle) {
      bottles.add(Bottle(colors: []));
      extraBottlesAdded++;
      notifyListeners();
    }
  }

  void _initLevel() {
    extraBottlesAdded = 0;
    selectedBottleIndex = null;
    _currentLevelData = LevelManager.generateLevel(currentLevelIndex);
    _applyLevelData(_currentLevelData!);
    notifyListeners();
  }

  void _applyLevelData(LevelData levelData) {
    bottles = levelData.initialBottles.map((colors) {
      return Bottle(
        capacity: levelData.bottleCapacity,
        colors: List<Color>.from(colors),
      );
    }).toList();
  }

  // Returns true if a move should be initiated from the UI
  bool selectBottle(int index) {
    if (selectedBottleIndex == null) {
      if (bottles[index].isEmpty) return false;
      selectedBottleIndex = index;
      notifyListeners();
      return false;
    } else {
      if (selectedBottleIndex == index) {
        selectedBottleIndex = null;
        notifyListeners();
        return false;
      } else {
        bool canMove = canMoveLiquid(selectedBottleIndex!, index);
        if (!canMove) {
            // Se tentou mover para um lugar inválido, apenas desseleciona
            selectedBottleIndex = null;
            notifyListeners();
            return false;
        }
        return true; // The UI should initiate the animation now
      }
    }
  }

  void executeMove(int fromIndex, int toIndex) {
      _moveLiquid(fromIndex, toIndex);
  }

  void clearSelection() {
      selectedBottleIndex = null;
      notifyListeners();
  }

  bool canMoveLiquid(int fromIndex, int toIndex) {
    Bottle fromBottle = bottles[fromIndex];
    Bottle toBottle = bottles[toIndex];

    if (fromBottle.isEmpty || toBottle.isFull) return false;

    Color colorToMove = fromBottle.topColor!;

    // Regra: Só pode mover para frasco vazio ou se a cor do topo for igual
    if (!toBottle.isEmpty && toBottle.topColor != colorToMove) return false;

    return true;
  }

  int calculateMovingBlocks(int fromIndex, int toIndex) {
    if (!canMoveLiquid(fromIndex, toIndex)) return 0;

    Bottle fromBottle = bottles[fromIndex];
    Bottle toBottle = bottles[toIndex];
    
    int blocksToMove = fromBottle.countTopColor();
    int spaceAvailable = toBottle.emptySpace;
    return blocksToMove < spaceAvailable ? blocksToMove : spaceAvailable;
  }

  void _moveLiquid(int fromIndex, int toIndex) {
    if (!canMoveLiquid(fromIndex, toIndex)) return;

    Bottle fromBottle = bottles[fromIndex];
    Bottle toBottle = bottles[toIndex];

    int blocksToMove = fromBottle.countTopColor();
    int spaceAvailable = toBottle.emptySpace;
    int movingBlocks = blocksToMove < spaceAvailable ? blocksToMove : spaceAvailable;

    for (int i = 0; i < movingBlocks; i++) {
        Color? movedColor = fromBottle.removeColor();
        if (movedColor != null) {
            toBottle.addColor(movedColor);
        }
    }

    if (toBottle.isCompleted) {
      HapticFeedback.heavyImpact();
      debugPrint("Frasco concluído!");
    }

    notifyListeners();
  }
}
