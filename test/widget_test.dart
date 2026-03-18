import 'package:flutter_test/flutter_test.dart';

import 'package:test_game/game/game_state.dart';
import 'package:test_game/game/building_type.dart';

void main() {
  test('GameState initializes with zero points', () {
    final gameState = GameState();
    expect(gameState.points, 0);
    gameState.dispose();
  });

  test('GameState tap increments points', () {
    final gameState = GameState();
    final initialPoints = gameState.points;
    gameState.tap();
    expect(gameState.points, greaterThan(initialPoints));
    gameState.dispose();
  });

  test('GameState building count starts at zero', () {
    final gameState = GameState();
    expect(gameState.buildingCount(BuildingType.all.first), 0);
    gameState.dispose();
  });
}
