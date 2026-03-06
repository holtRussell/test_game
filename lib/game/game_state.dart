import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'bonus_effect.dart';
import 'building_type.dart';

const int _tickIntervalMs = 100; // 10 FPS
const double _maxDeltaSeconds = 1.0;

/// Min/max seconds until next bonus cookie can spawn (Cookie Clicker–style).
const int _bonusCookieSpawnMinSeconds = 45;
const int _bonusCookieSpawnMaxSeconds = 105;
/// How long the bonus cookie stays on screen before disappearing.
const int _bonusCookieLifetimeSeconds = 12;

/// Single source of truth for points, building counts, and passive income.
/// Notifies listeners so UI stays in sync.
class GameState extends ChangeNotifier {
  GameState() {
    _lastTick = DateTime.now();
    _timer = Timer.periodic(
      const Duration(milliseconds: _tickIntervalMs),
      (_) => _onTick(),
    );
    _scheduleNextBonusCookie();
  }

  double _points = 0;
  final Map<BuildingType, int> _buildingCounts = {};
  Timer? _timer;
  DateTime _lastTick = DateTime.now();

  // Bonus cookie (golden cookie) – position as fraction of screen (0–1) so UI can place it
  bool _bonusCookieVisible = false;
  double _bonusCookieFractionX = 0.5;
  double _bonusCookieFractionY = 0.5;
  DateTime? _bonusCookieExpiresAt;
  Timer? _bonusCookieHideTimer;
  Timer? _bonusCookieSpawnTimer;

  // Active timed effects (Frenzy, Click frenzy)
  DateTime? _frenzyExpiresAt;
  DateTime? _clickFrenzyExpiresAt;
  String? _lastEffectName; // Shown briefly in UI after clicking bonus cookie
  Timer? _lastEffectClearTimer;

  bool get bonusCookieVisible => _bonusCookieVisible;
  double get bonusCookieFractionX => _bonusCookieFractionX;
  double get bonusCookieFractionY => _bonusCookieFractionY;

  /// Current production multiplier from active effects (e.g. Frenzy = 7).
  double get productionMultiplier {
    final now = DateTime.now();
    if (_frenzyExpiresAt != null && now.isBefore(_frenzyExpiresAt!)) {
      return 7.0;
    }
    return 1.0;
  }

  /// Current tap multiplier from active effects (e.g. Click frenzy = 77).
  double get tapMultiplier {
    final now = DateTime.now();
    if (_clickFrenzyExpiresAt != null && now.isBefore(_clickFrenzyExpiresAt!)) {
      return 77.0;
    }
    return 1.0;
  }

  DateTime? get frenzyExpiresAt => _frenzyExpiresAt;
  DateTime? get clickFrenzyExpiresAt => _clickFrenzyExpiresAt;
  String? get lastEffectName => _lastEffectName;

  double get points => _points;

  /// Total points per second from all owned buildings.
  double get totalProductionPerSecond {
    double total = 0;
    for (final entry in _buildingCounts.entries) {
      if (entry.value > 0) {
        total += entry.key.productionPerSecond * entry.value;
      }
    }
    return total;
  }

  int buildingCount(BuildingType type) => _buildingCounts[type] ?? 0;

  /// Cost of the next purchase: baseCost * multiplier^owned.
  double costOfNext(BuildingType type) {
    final count = buildingCount(type);
    return type.baseCost * pow(type.costMultiplier, count).toDouble();
  }

  bool canAfford(BuildingType type) => _points >= costOfNext(type);

  /// Whether this building type is unlocked (first is always unlocked;
  /// rest unlock when you own at least one of the previous type).
  bool isUnlocked(BuildingType type) {
    final index = BuildingType.all.indexOf(type);
    if (index <= 0) return true;
    final previous = BuildingType.all[index - 1];
    return buildingCount(previous) >= 1;
  }

  /// Add points from one tap. Base 1 per tap; multiplied by active effects (e.g. Click frenzy).
  void tap() {
    _points += 1 * tapMultiplier;
    notifyListeners();
  }

  /// Call when the user taps the bonus cookie. Applies a random effect and hides the cookie.
  void onBonusCookieTapped() {
    if (!_bonusCookieVisible) return;
    _bonusCookieVisible = false;
    _bonusCookieHideTimer?.cancel();
    _bonusCookieHideTimer = null;
    _bonusCookieExpiresAt = null;

    final effect = _pickRandomEffect();
    _lastEffectName = effect.displayName;
    _lastEffectClearTimer?.cancel();
    _lastEffectClearTimer = Timer(const Duration(seconds: 3), () {
      _lastEffectName = null;
      _lastEffectClearTimer = null;
      notifyListeners();
    });
    final now = DateTime.now();

    switch (effect.type) {
      case BonusEffectType.frenzy:
        _frenzyExpiresAt = now.add(Duration(seconds: BonusEffect.frenzy.durationSeconds));
        break;
      case BonusEffectType.clickFrenzy:
        _clickFrenzyExpiresAt = now.add(Duration(seconds: BonusEffect.clickFrenzy.durationSeconds));
        break;
      case BonusEffectType.lucky:
        final pps = totalProductionPerSecond;
        final factor = 0.13 + (Random().nextDouble() * 0.64); // 0.13–0.77
        final bonus = (pps * 60 * factor).clamp(13.0, double.infinity);
        _points += bonus;
        break;
    }
    _scheduleNextBonusCookie();
    notifyListeners();
  }

  BonusEffect _pickRandomEffect() {
    final roll = Random().nextDouble();
    if (roll < 0.33) return BonusEffect.frenzy;
    if (roll < 0.66) return BonusEffect.clickFrenzy;
    return const BonusEffect(type: BonusEffectType.lucky, displayName: 'Lucky!');
  }

  void _scheduleNextBonusCookie() {
    _bonusCookieSpawnTimer?.cancel();
    final seconds = _bonusCookieSpawnMinSeconds +
        Random().nextInt(_bonusCookieSpawnMaxSeconds - _bonusCookieSpawnMinSeconds + 1);
    _bonusCookieSpawnTimer = Timer(Duration(seconds: seconds), () {
      if (!_bonusCookieVisible) {
        _bonusCookieVisible = true;
        _bonusCookieFractionX = 0.15 + Random().nextDouble() * 0.7;
        _bonusCookieFractionY = 0.15 + Random().nextDouble() * 0.5;
        _bonusCookieExpiresAt = DateTime.now().add(const Duration(seconds: _bonusCookieLifetimeSeconds));
        _bonusCookieHideTimer = Timer(const Duration(seconds: _bonusCookieLifetimeSeconds), () {
          _bonusCookieVisible = false;
          _bonusCookieExpiresAt = null;
          _bonusCookieHideTimer = null;
          _scheduleNextBonusCookie();
          notifyListeners();
        });
        notifyListeners();
      }
    });
  }

  /// Spend points to buy one of the given building type.
  void buyBuilding(BuildingType type) {
    if (!canAfford(type) || !isUnlocked(type)) return;
    final cost = costOfNext(type);
    _points -= cost;
    _buildingCounts[type] = (buildingCount(type) + 1);
    notifyListeners();
  }

  void _onTick() {
    final now = DateTime.now();
    double deltaSeconds =
        now.difference(_lastTick).inMilliseconds / 1000.0;
    _lastTick = now;
    if (deltaSeconds > _maxDeltaSeconds) deltaSeconds = _maxDeltaSeconds;
    final income = totalProductionPerSecond * productionMultiplier * deltaSeconds;
    if (income > 0) {
      _points += income;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bonusCookieHideTimer?.cancel();
    _bonusCookieSpawnTimer?.cancel();
    _lastEffectClearTimer?.cancel();
    super.dispose();
  }
}
