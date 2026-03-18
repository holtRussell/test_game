import 'package:flutter/material.dart';

import '../game/building_type.dart';
import '../game/game_state.dart';
import '../widgets/clicking_cursor.dart';
import '../widgets/shop_list.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.gameState});

  final GameState gameState;

  static const double _bonusCookieSize = 72;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Idle Clicker'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListenableBuilder(
        listenable: gameState,
        builder: (context, _) {
          final points = gameState.points;
          final perSecond = gameState.totalProductionPerSecond;
          final frenzyActive =
              gameState.frenzyExpiresAt != null &&
              DateTime.now().isBefore(gameState.frenzyExpiresAt!);
          final clickFrenzyActive =
              gameState.clickFrenzyExpiresAt != null &&
              DateTime.now().isBefore(gameState.clickFrenzyExpiresAt!);
          return LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            Text(
                              _formatPoints(points),
                              style: Theme.of(context).textTheme.headlineLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${_formatPoints(perSecond)} / sec',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                            ),
                            if (gameState.lastEffectName != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  gameState.lastEffectName!,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: Colors.amber.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            if (frenzyActive || clickFrenzyActive)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (frenzyActive)
                                      _EffectChip(
                                        label: 'Frenzy',
                                        expiresAt: gameState.frenzyExpiresAt!,
                                      ),
                                    if (frenzyActive && clickFrenzyActive)
                                      const SizedBox(width: 8),
                                    if (clickFrenzyActive)
                                      _EffectChip(
                                        label: 'Click frenzy',
                                        expiresAt:
                                            gameState.clickFrenzyExpiresAt!,
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final cursorType = BuildingType.all.firstWhere(
                              (b) => b.id == 'cursor',
                            );
                            final cursorCount = gameState.buildingCount(
                              cursorType,
                            );
                            final centerX = constraints.maxWidth / 2;
                            final centerY = constraints.maxHeight / 2;
                            const cursorSize = 28.0;
                            const cookieRadius = 80.0;

                            final slots = computeCursorSlots(
                              count: cursorCount,
                              centerX: centerX,
                              centerY: centerY,
                              cookieRadius: cookieRadius,
                              cursorSize: cursorSize,
                            );

                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Center(
                                  child: GestureDetector(
                                    onTap: () => gameState.tap(),
                                    child: Container(
                                      width: 160,
                                      height: 160,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primaryContainer,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .shadow
                                                .withValues(alpha: 0.2),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.diamond_sharp,
                                        size: 80,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ),
                                ...slots.asMap().entries.map((entry) {
                                  final i = entry.key;
                                  final slot = entry.value;
                                  return Positioned(
                                    left: slot.restLeft,
                                    top: slot.restTop,
                                    child: IgnorePointer(
                                      child: ClickingCursor(
                                        slot: slot,
                                        index: i,
                                        size: cursorSize,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Shop',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: SingleChildScrollView(
                          child: ShopList(gameState: gameState),
                        ),
                      ),
                    ],
                  ),
                  if (gameState.bonusCookieVisible)
                    Positioned(
                      left:
                          gameState.bonusCookieFractionX *
                          (constraints.maxWidth - _bonusCookieSize),
                      top:
                          gameState.bonusCookieFractionY *
                          (constraints.maxHeight - _bonusCookieSize - 100),
                      child: GestureDetector(
                        onTap: () => gameState.onBonusCookieTapped(),
                        child: Container(
                          width: _bonusCookieSize,
                          height: _bonusCookieSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.amber.shade300,
                                Colors.amber.shade700,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amber.withValues(alpha: 0.6),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.cookie,
                            size: 40,
                            color: Colors.amber.shade900,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  static String _formatPoints(double n) {
    if (n >= 1e24) return '${(n / 1e24).toStringAsFixed(1)}Sp';
    if (n >= 1e21) return '${(n / 1e21).toStringAsFixed(1)}Sx';
    if (n >= 1e18) return '${(n / 1e18).toStringAsFixed(1)}Qn';
    if (n >= 1e15) return '${(n / 1e15).toStringAsFixed(1)}Qd';
    if (n >= 1e12) return '${(n / 1e12).toStringAsFixed(1)}T';
    if (n >= 1e9) return '${(n / 1e9).toStringAsFixed(1)}B';
    if (n >= 1e6) return '${(n / 1e6).toStringAsFixed(1)}M';
    if (n >= 1e3) return '${(n / 1e3).toStringAsFixed(2)}K';
    return n >= 1 ? n.toStringAsFixed(0) : n.toStringAsFixed(1);
  }
}

class _EffectChip extends StatelessWidget {
  const _EffectChip({required this.label, required this.expiresAt});

  final String label;
  final DateTime expiresAt;

  @override
  Widget build(BuildContext context) {
    final remaining = expiresAt.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.shade700),
      ),
      child: Text(
        '$label ${remaining}s',
        style: TextStyle(
          fontSize: 12,
          color: Colors.amber.shade900,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
