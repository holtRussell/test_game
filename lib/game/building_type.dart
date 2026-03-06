import 'package:flutter/material.dart';

/// Definition of a building type in the idle clicker.
/// Each type has an icon, base cost, production per second, cost multiplier, and a description.
class BuildingType {
  const BuildingType({
    required this.id,
    required this.displayName,
    required this.description,
    required this.icon,
    required this.baseCost,
    required this.productionPerSecond,
    this.costMultiplier = 1.15,
  });

  final String id;
  final String displayName;
  final String description;
  final IconData icon;
  final double baseCost;
  final double productionPerSecond;
  final double costMultiplier;

  /// All building types in unlock order (Cookie Clicker early-game progression).
  static const List<BuildingType> all = [
    BuildingType(
      id: 'cursor',
      displayName: 'Cursor',
      description: 'A simple automation that clicks for you. Not very efficient, '
          'but it\'s a start. Each cursor generates a small trickle of cookies.',
      icon: Icons.mouse,
      baseCost: 15,
      productionPerSecond: 0.1,
    ),
    BuildingType(
      id: 'grandma',
      displayName: 'Grandma',
      description: 'A nice grandma to bake more cookies. Grandmas are skilled at '
          'making cookies from scratch using time-tested recipes.',
      icon: Icons.elderly,
      baseCost: 100,
      productionPerSecond: 1,
    ),
    BuildingType(
      id: 'farm',
      displayName: 'Farm',
      description: 'Grows cookie ingredients. Wheat and sugar flourish here, '
          'feeding the cookie economy with raw materials.',
      icon: Icons.agriculture,
      baseCost: 500,
      productionPerSecond: 8,
    ),
    BuildingType(
      id: 'mine',
      displayName: 'Mine',
      description: 'Mines chocolate chips and other cookie minerals from the earth. '
          'Heavy machinery works around the clock to extract sweet resources.',
      icon: Icons.landscape,
      baseCost: 3000,
      productionPerSecond: 47,
    ),
    BuildingType(
      id: 'factory',
      displayName: 'Factory',
      description: 'Produces cookies in bulk. Automated assembly lines and '
          'conveyor belts ensure maximum output with minimal waste.',
      icon: Icons.factory,
      baseCost: 10000,
      productionPerSecond: 260,
    ),
  ];
}
