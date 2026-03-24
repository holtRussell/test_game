import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'bonus_effect.dart';
import 'building_type.dart';
import 'game_persistence.dart';
import 'upgrade.dart';

const int _tickIntervalMs = 100; // 10 FPS
const double _maxDeltaSeconds = 1.0;

/// Min/max seconds until next bonus cookie can spawn (Cookie Clicker–style).
const int _bonusCookieSpawnMinSeconds = 45;
const int _bonusCookieSpawnMaxSeconds = 105;

/// How long the bonus cookie stays on screen before disappearing.
const int _bonusCookieLifetimeSeconds = 12;

class GameState extends ChangeNotifier {
  GameState({GamePersistence? persistence}) : _persistence = persistence {
    _lastTick = DateTime.now();
    _timer = Timer.periodic(
      const Duration(milliseconds: _tickIntervalMs),
      (_) => _onTick(),
    );
    _scheduleNextBonusCookie();
    _startAutoSave();
  }

  final GamePersistence? _persistence;
  Timer? _autoSaveTimer;
  bool _isLoading = false;

  static const Duration _autoSaveInterval = Duration(seconds: 30);

  double _points = 0;
  final Map<BuildingType, int> _buildingCounts = {};
  final Set<String> _purchasedUpgradeIds = {};
  Timer? _timer;
  DateTime _lastTick = DateTime.now();

  // Bonus cookie (golden cookie) – position as fraction of screen (0–1) so UI can place it
  bool _bonusCookieVisible = false;
  double _bonusCookieFractionX = 0.5;
  double _bonusCookieFractionY = 0.5;
  Timer? _bonusCookieHideTimer;
  Timer? _bonusCookieSpawnTimer;

  // Active timed effects (Frenzy, Click frenzy)
  DateTime? _frenzyExpiresAt;
  DateTime? _clickFrenzyExpiresAt;
  String? _lastEffectName; // Shown briefly in UI after clicking bonus cookie
  Timer? _lastEffectClearTimer;

  // Purchase and unlock events for animations
  final Map<String, DateTime> _recentlyPurchased = {};
  final Map<String, DateTime> _recentlyUnlocked = {};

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

  bool wasRecentlyPurchased(String buildingId) {
    final purchaseTime = _recentlyPurchased[buildingId];
    if (purchaseTime == null) return false;
    return DateTime.now().difference(purchaseTime) <
        const Duration(milliseconds: 400);
  }

  bool wasRecentlyUnlocked(String buildingId) {
    final unlockTime = _recentlyUnlocked[buildingId];
    if (unlockTime == null) return false;
    return DateTime.now().difference(unlockTime) <
        const Duration(milliseconds: 800);
  }

  double get points => _points;

  bool hasUpgrade(String upgradeId) => _purchasedUpgradeIds.contains(upgradeId);

  bool canAffordUpgrade(Upgrade upgrade) => _points >= upgrade.cost;

  /// Whether this upgrade is available to buy (unlock conditions met). Cookie Clicker: must own enough buildings.
  bool isUpgradeUnlocked(Upgrade upgrade) {
    final building = BuildingType.all
        .where((b) => b.id == upgrade.buildingId)
        .firstOrNull;
    if (building == null) return false;
    if (buildingCount(building) < upgrade.minBuildingCount) return false;
    if (upgrade.minOtherBuildingId != null && upgrade.minOtherCount != null) {
      final other = BuildingType.all
          .where((b) => b.id == upgrade.minOtherBuildingId)
          .firstOrNull;
      if (other == null || buildingCount(other) < upgrade.minOtherCount!)
        return false;
    }
    return true;
  }

  void buyUpgrade(Upgrade upgrade) {
    if (_purchasedUpgradeIds.contains(upgrade.id)) return;
    if (_points < upgrade.cost) return;
    if (!isUpgradeUnlocked(upgrade)) return;
    final building = BuildingType.all
        .where((b) => b.id == upgrade.buildingId)
        .firstOrNull;
    if (building == null || buildingCount(building) < 1) return;
    _points -= upgrade.cost;
    _purchasedUpgradeIds.add(upgrade.id);
    notifyListeners();
  }

  /// Effective production per second from one building type (after self and cross upgrades).
  double productionFromBuilding(BuildingType type) {
    final count = buildingCount(type);
    if (count <= 0) return 0;
    double selfMult = 1.0;
    for (final u in Upgrade.all) {
      if (u.buildingId == type.id && _purchasedUpgradeIds.contains(u.id)) {
        selfMult *= u.selfMultiplier;
      }
    }
    double base = type.productionPerSecond * count * selfMult;
    for (final u in Upgrade.all) {
      if (!_purchasedUpgradeIds.contains(u.id)) continue;
      if (u.boostTargetBuildingId != type.id || u.boostPercentPerSource == null)
        continue;
      final source = BuildingType.all
          .where((b) => b.id == u.buildingId)
          .firstOrNull;
      if (source == null) continue;
      final sourceCount = buildingCount(source);
      base *= (1 + sourceCount * u.boostPercentPerSource!);
    }
    return base;
  }

  /// Total points per second from all owned buildings (with upgrades).
  double get totalProductionPerSecond {
    double total = 0;
    for (final type in BuildingType.all) {
      total += productionFromBuilding(type);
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

  /// Cookies gained per click (base + Cursor upgrades: first 3 double click, Thousand Fingers + later add per non-Cursor building).
  double get cookiesPerClick {
    double base = 1.0;
    for (var t = 1; t <= 3; t++) {
      if (_purchasedUpgradeIds.contains('cursor_tier_$t')) base *= 2.0;
    }
    int nonCursorBuildings = 0;
    final cursorType = BuildingType.all
        .where((b) => b.id == 'cursor')
        .firstOrNull;
    if (cursorType != null) {
      for (final type in BuildingType.all) {
        if (type.id != 'cursor') nonCursorBuildings += buildingCount(type);
      }
    }
    double fingerBonus = 0.0;
    if (_purchasedUpgradeIds.contains('cursor_tier_4')) {
      fingerBonus = 0.1 * nonCursorBuildings;
      if (_purchasedUpgradeIds.contains('cursor_tier_5')) fingerBonus *= 5;
      if (_purchasedUpgradeIds.contains('cursor_tier_6')) fingerBonus *= 10;
      for (var t = 7; t <= 15; t++) {
        if (_purchasedUpgradeIds.contains('cursor_tier_$t')) fingerBonus *= 20;
      }
    }
    return (base + fingerBonus) * tapMultiplier;
  }

  /// Add points from one tap. Uses cookiesPerClick (Cursor upgrades + Click frenzy).
  void tap() {
    _points += cookiesPerClick;
    notifyListeners();
  }

  /// Call when the user taps the bonus cookie. Applies a random effect and hides the cookie.
  void onBonusCookieTapped() {
    if (!_bonusCookieVisible) return;
    _bonusCookieVisible = false;
    _bonusCookieHideTimer?.cancel();
    _bonusCookieHideTimer = null;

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
        _frenzyExpiresAt = now.add(
          Duration(seconds: BonusEffect.frenzy.durationSeconds),
        );
        break;
      case BonusEffectType.clickFrenzy:
        _clickFrenzyExpiresAt = now.add(
          Duration(seconds: BonusEffect.clickFrenzy.durationSeconds),
        );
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
    return const BonusEffect(
      type: BonusEffectType.lucky,
      displayName: 'Lucky!',
    );
  }

  void _scheduleNextBonusCookie() {
    _bonusCookieSpawnTimer?.cancel();
    final seconds =
        _bonusCookieSpawnMinSeconds +
        Random().nextInt(
          _bonusCookieSpawnMaxSeconds - _bonusCookieSpawnMinSeconds + 1,
        );
    _bonusCookieSpawnTimer = Timer(Duration(seconds: seconds), () {
      if (!_bonusCookieVisible) {
        _bonusCookieVisible = true;
        _bonusCookieFractionX = 0.15 + Random().nextDouble() * 0.7;
        _bonusCookieFractionY = 0.15 + Random().nextDouble() * 0.5;
        _bonusCookieHideTimer = Timer(
          const Duration(seconds: _bonusCookieLifetimeSeconds),
          () {
            _bonusCookieVisible = false;
            _bonusCookieHideTimer = null;
            _scheduleNextBonusCookie();
            notifyListeners();
          },
        );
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

    // Track purchase for flash animation (individual timestamp per building)
    _recentlyPurchased[type.id] = DateTime.now();

    // Check if this purchase unlocks a new building
    final nextIndex = BuildingType.all.indexOf(type) + 1;
    if (nextIndex < BuildingType.all.length) {
      final nextBuilding = BuildingType.all[nextIndex];
      final willUnlock = !isUnlocked(nextBuilding) && buildingCount(type) == 1;
      if (willUnlock) {
        _recentlyUnlocked[nextBuilding.id] = DateTime.now();
      }
    }

    notifyListeners();
  }

  void _onTick() {
    final now = DateTime.now();
    double deltaSeconds = now.difference(_lastTick).inMilliseconds / 1000.0;
    _lastTick = now;
    if (deltaSeconds > _maxDeltaSeconds) deltaSeconds = _maxDeltaSeconds;
    final income =
        totalProductionPerSecond * productionMultiplier * deltaSeconds;
    if (income > 0) {
      _points += income;
      notifyListeners();
    }
  }

  void _startAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer.periodic(_autoSaveInterval, (_) => save());
  }

  Future<void> save() async {
    if (_persistence == null || _isLoading) return;
    final data = toJson();
    await _persistence!.saveGame(data);
  }

  Map<String, dynamic> toJson() {
    return {
      'points': _points,
      'buildingCounts': _buildingCounts.map(
        (key, value) => MapEntry(key.id, value),
      ),
      'purchasedUpgradeIds': _purchasedUpgradeIds.toList(),
      'frenzyExpiresAt': _frenzyExpiresAt?.millisecondsSinceEpoch,
      'clickFrenzyExpiresAt': _clickFrenzyExpiresAt?.millisecondsSinceEpoch,
      'lastTick': _lastTick.millisecondsSinceEpoch,
      'bonusCookieVisible': _bonusCookieVisible,
      'bonusCookieFractionX': _bonusCookieFractionX,
      'bonusCookieFractionY': _bonusCookieFractionY,
    };
  }

  Future<void> loadFromJson(Map<String, dynamic> data) async {
    _isLoading = true;
    try {
      _points = (data['points'] as num?)?.toDouble() ?? 0;
      _buildingCounts.clear();
      final buildingCountsData =
          data['buildingCounts'] as Map<String, dynamic>?;
      if (buildingCountsData != null) {
        for (final entry in buildingCountsData.entries) {
          final type = BuildingType.all
              .where((b) => b.id == entry.key)
              .firstOrNull;
          if (type != null) {
            _buildingCounts[type] = (entry.value as num).toInt();
          }
        }
      }
      _purchasedUpgradeIds.clear();
      final upgradeIds = data['purchasedUpgradeIds'] as List<dynamic>?;
      if (upgradeIds != null) {
        _purchasedUpgradeIds.addAll(upgradeIds.cast<String>());
      }
      final frenzyMs = data['frenzyExpiresAt'] as int?;
      _frenzyExpiresAt = frenzyMs != null
          ? DateTime.fromMillisecondsSinceEpoch(frenzyMs)
          : null;
      final clickFrenzyMs = data['clickFrenzyExpiresAt'] as int?;
      _clickFrenzyExpiresAt = clickFrenzyMs != null
          ? DateTime.fromMillisecondsSinceEpoch(clickFrenzyMs)
          : null;
      final lastTickMs = data['lastTick'] as int?;
      _lastTick = lastTickMs != null
          ? DateTime.fromMillisecondsSinceEpoch(lastTickMs)
          : DateTime.now();
      _bonusCookieVisible = data['bonusCookieVisible'] as bool? ?? false;
      _bonusCookieFractionX =
          (data['bonusCookieFractionX'] as num?)?.toDouble() ?? 0.5;
      _bonusCookieFractionY =
          (data['bonusCookieFractionY'] as num?)?.toDouble() ?? 0.5;

      final now = DateTime.now();
      if (_frenzyExpiresAt != null && now.isAfter(_frenzyExpiresAt!)) {
        _frenzyExpiresAt = null;
      }
      if (_clickFrenzyExpiresAt != null &&
          now.isAfter(_clickFrenzyExpiresAt!)) {
        _clickFrenzyExpiresAt = null;
      }

      notifyListeners();
    } finally {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bonusCookieHideTimer?.cancel();
    _bonusCookieSpawnTimer?.cancel();
    _lastEffectClearTimer?.cancel();
    _autoSaveTimer?.cancel();
    save();
    super.dispose();
  }
}
