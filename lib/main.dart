import 'package:flutter/material.dart';

import 'game/game_persistence.dart';
import 'game/game_state.dart';
import 'game/sound_manager.dart';
import 'screens/game_screen.dart';

late GamePersistence gamePersistence;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SoundManager.instance.init();

  gamePersistence = GamePersistence();
  await gamePersistence.init();

  final savedData = await gamePersistence.loadGame();

  final gameState = GameState(persistence: gamePersistence);
  if (savedData != null) {
    await gameState.loadFromJson(savedData);
  }

  runApp(IdleClickerApp(gameState: gameState));
}

class IdleClickerApp extends StatefulWidget {
  const IdleClickerApp({super.key, required this.gameState});

  final GameState gameState;

  @override
  State<IdleClickerApp> createState() => _IdleClickerAppState();
}

class _IdleClickerAppState extends State<IdleClickerApp>
    with WidgetsBindingObserver {
  late final GameState _gameState;

  @override
  void initState() {
    super.initState();
    _gameState = widget.gameState;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _gameState.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _gameState.save();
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
