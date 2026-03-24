import 'package:flutter/material.dart';

import '../game/building_type.dart';
import '../game/game_state.dart';
import '../widgets/clicking_cursor.dart';
import '../widgets/floating_number.dart';
import '../widgets/shop_list.dart';
import '../widgets/tappable_diamond.dart';
import '../widgets/unlock_celebration.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.gameState});

  final GameState gameState;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final FloatingNumberController _floatingNumberController =
      FloatingNumberController();
  String? _celebratingBuildingId;
  final Set<String> _celebratedBuildings = {};

  @override
  void initState() {
    super.initState();
    for (final type in BuildingType.all) {
      if (widget.gameState.wasRecentlyUnlocked(type.id) &&
          !_celebratedBuildings.contains(type.id)) {
        _celebratedBuildings.add(type.id);
        _celebratingBuildingId = type.id;
        _showUnlockSnackBar(context, type);
        setState(() {});

        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted && _celebratingBuildingId == type.id) {
            setState(() {
              _celebratingBuildingId = null;
            });
          }
        });
        break;
      }
    }
  }

  void _showUnlockSnackBar(BuildContext context, BuildingType type) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.star, color: Colors.amber.shade300),
            const SizedBox(width: 8),
            Icon(type.icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              'Unlocked: ${type.displayName}!',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: Colors.amber.shade800,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: SnackBarAction(
          label: 'DISMISS',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Idle Clicker'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListenableBuilder(
        listenable: widget.gameState,
        builder: (context, _) {
          final points = widget.gameState.points;
          final perSecond = widget.gameState.totalProductionPerSecond;
          final frenzyActive =
              widget.gameState.frenzyExpiresAt != null &&
              DateTime.now().isBefore(widget.gameState.frenzyExpiresAt!);
          final clickFrenzyActive =
              widget.gameState.clickFrenzyExpiresAt != null &&
              DateTime.now().isBefore(widget.gameState.clickFrenzyExpiresAt!);

          return LayoutBuilder(
            builder: (context, constraints) {
              return FloatingNumbersOverlay(
                controller: _floatingNumberController,
                child: Stack(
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
                              if (widget.gameState.lastEffectName != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    widget.gameState.lastEffectName!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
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
                                          expiresAt:
                                              widget.gameState.frenzyExpiresAt!,
                                        ),
                                      if (frenzyActive && clickFrenzyActive)
                                        const SizedBox(width: 8),
                                      if (clickFrenzyActive)
                                        _EffectChip(
                                          label: 'Click frenzy',
                                          expiresAt: widget
                                              .gameState
                                              .clickFrenzyExpiresAt!,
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
                              final cursorCount = widget.gameState
                                  .buildingCount(cursorType);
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
                                    child: TappableDiamond(
                                      onTap: () {
                                        final value =
                                            widget.gameState.cookiesPerClick;
                                        final renderBox =
                                            context.findRenderObject()
                                                as RenderBox?;
                                        if (renderBox != null) {
                                          final center = renderBox
                                              .localToGlobal(
                                                Offset(centerX, centerY),
                                              );
                                          _floatingNumberController.addNumber(
                                            value,
                                            center,
                                          );
                                        }
                                        widget.gameState.tap();
                                      },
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
                          child: Stack(
                            children: [
                              SingleChildScrollView(
                                child: ShopList(gameState: widget.gameState),
                              ),
                              if (_celebratingBuildingId != null)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 8,
                                  child: Center(
                                    child: Builder(
                                      builder: (context) {
                                        final type = BuildingType.all
                                            .firstWhere(
                                              (t) =>
                                                  t.id ==
                                                  _celebratingBuildingId,
                                              orElse: () =>
                                                  BuildingType.all.first,
                                            );
                                        return UnlockCelebration(
                                          isCelebrating: true,
                                          buildingName: type.displayName,
                                          icon: type.icon,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (widget.gameState.bonusCookieVisible)
                      Positioned(
                        left:
                            widget.gameState.bonusCookieFractionX *
                            (constraints.maxWidth - _bonusCookieSize),
                        top:
                            widget.gameState.bonusCookieFractionY *
                            (constraints.maxHeight - _bonusCookieSize - 100),
                        child: GestureDetector(
                          onTap: () => widget.gameState.onBonusCookieTapped(),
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
                ),
              );
            },
          );
        },
      ),
    );
  }

  static const double _bonusCookieSize = 72;

  static String _formatPoints(double n) {
    if (n >= 1e24) return '${(n / 1e24).toStringAsFixed(2)}Sp';
    if (n >= 1e21) return '${(n / 1e21).toStringAsFixed(2)}Sx';
    if (n >= 1e18) return '${(n / 1e18).toStringAsFixed(2)}Qn';
    if (n >= 1e15) return '${(n / 1e15).toStringAsFixed(2)}Qd';
    if (n >= 1e12) return '${(n / 1e12).toStringAsFixed(2)}T';
    if (n >= 1e9) return '${(n / 1e9).toStringAsFixed(2)}B';
    if (n >= 1e6) return '${(n / 1e6).toStringAsFixed(2)}M';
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
