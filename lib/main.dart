import 'package:flutter/material.dart';

import 'game/game_state.dart';
import 'screens/game_screen.dart';

void main() {
  runApp(const IdleClickerApp());
}



class IdleClickerApp extends StatefulWidget {
  const IdleClickerApp({super.key});

  @override
  State<IdleClickerApp> createState() => _IdleClickerAppState();
}

class _IdleClickerAppState extends State<IdleClickerApp> {
  late final GameState _gameState;

  @override
  void initState() {
    super.initState();
    _gameState = GameState();
  }

  @override
  void dispose() {
    _gameState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Idle Clicker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      home: GameScreen(gameState: _gameState),
    );
  }
}
