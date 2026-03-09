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

class _IdleClickerAppState extends State<IdleClickerApp>
    with WidgetsBindingObserver {
  late final GameState _gameState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _gameState = GameState();
    _gameState.loadFromStorage();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _gameState.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _gameState.saveToStorage();
    }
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
