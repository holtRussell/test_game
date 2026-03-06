import 'package:flutter/foundation.dart';

/// Type of bonus effect from clicking a golden cookie.
enum BonusEffectType {
  /// 7× production for 26 seconds (Cookie Clicker "Frenzy").
  frenzy,
  /// Instant bonus: 13%–77% of 60 seconds of production (Cookie Clicker "Lucky").
  lucky,
  /// 77× tap power for 26 seconds (Cookie Clicker "Click frenzy").
  clickFrenzy,
}

/// Describes an active or possible bonus effect.
class BonusEffect {
  const BonusEffect({
    required this.type,
    required this.displayName,
    this.productionMultiplier = 1.0,
    this.tapMultiplier = 1.0,
    this.durationSeconds = 0,
  });

  final BonusEffectType type;
  final String displayName;
  final double productionMultiplier;
  final double tapMultiplier;
  final int durationSeconds;

  static const frenzy = BonusEffect(
    type: BonusEffectType.frenzy,
    displayName: 'Frenzy!',
    productionMultiplier: 7.0,
    durationSeconds: 26,
  );
  static const clickFrenzy = BonusEffect(
    type: BonusEffectType.clickFrenzy,
    displayName: 'Click frenzy!',
    tapMultiplier: 77.0,
    durationSeconds: 26,
  );
  // Lucky is instant, no duration
}
