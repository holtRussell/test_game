import 'package:flutter/material.dart';

/// Definition of a building type in the idle clicker.
/// Each type has an icon, base cost, production per second, cost multiplier, and a description.
/// Full progression matches Cookie Clicker (Cursor through You).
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

  /// All building types in unlock order (Cookie Clicker full progression).
  static const List<BuildingType> all = [
 BuildingType(
  id: 'cursor',
  displayName: 'Iron Pickaxe',
  description: 'A sturdy mining pick that chips away at rock and ore. '
      'Not glamorous, but every gold empire begins with the first swing.',
  icon: Icons.construction,
  baseCost: 15,
  productionPerSecond: 0.1,
),
BuildingType(
  id: 'grandma',
  displayName: 'Miner',
  description: 'Experienced miners who know where the gold veins hide. '
      'Their trained eyes and steady hands bring in reliable nuggets.',
  icon: Icons.person_search,
  baseCost: 100,
  productionPerSecond: 1,
),
BuildingType(
  id: 'farm',
  displayName: 'Blast Mining',
  description: 'Teams of miners blasting through stubborn rock formations. '
      'Explosions reveal rich veins of ore buried deep underground.',
  icon: Icons.whatshot,
  baseCost: 1100,
  productionPerSecond: 8,
),
BuildingType(
  id: 'mine',
  displayName: 'Deep-Core Drill',
  description: 'Massive drills bore deep into the earth where the richest '
      'gold deposits lie waiting beneath miles of stone.',
  icon: Icons.hardware,
  baseCost: 12000,
  productionPerSecond: 47,
),
BuildingType(
  id: 'factory',
  displayName: 'Industrial Acid Refinery',
  description: 'Ore is dissolved in powerful acids that separate gold '
      'from useless rock. Efficiency is everything.',
  icon: Icons.science,
  baseCost: 130000,
  productionPerSecond: 260,
),
BuildingType(
  id: 'bank',
  displayName: 'Lead Transmutation Workshop',
  description: 'Early alchemists attempt the impossible: turning common '
      'lead into gold through secret formulas and strange rituals.',
  icon: Icons.auto_fix_high,
  baseCost: 1.4e6,
  productionPerSecond: 1400,
),
BuildingType(
  id: 'temple',
  displayName: 'Subatomic Gold Synthesizer',
  description: 'Particle accelerators rearrange protons inside atoms, '
      'converting ordinary matter into precious gold.',
  icon: Icons.biotech,
  baseCost: 20e6,
  productionPerSecond: 7800,
),
BuildingType(
  id: 'wizard_tower',
  displayName: 'Quantum Ore Scanner',
  description: 'Advanced sensors read probability waves to locate gold '
      'veins before they even form.',
  icon: Icons.radar,
  baseCost: 330e6,
  productionPerSecond: 44000,
),
BuildingType(
  id: 'shipment',
  displayName: 'Localized Matter Converter',
  description: 'Experimental reactors that rewrite atomic structures, '
      'transmuting entire shipments of matter directly into gold.',
  icon: Icons.precision_manufacturing,
  baseCost: 5.1e9,
  productionPerSecond: 260000,
),
BuildingType(
  id: 'alchemy_lab',
  displayName: 'Stellar Gold Synthesizer',
  description: 'Massive orbital reactors harvest stellar matter and '
      'forge it into vast quantities of pure gold.',
  icon: Icons.wb_sunny,
  baseCost: 75e9,
  productionPerSecond: 1.6e6,
),
BuildingType(
  id: 'portal',
  displayName: 'Asteroid Mining Fleet',
  description: 'Automated ships scour asteroid belts for rare metals, '
      'delivering unimaginable wealth back to your empire.',
  icon: Icons.rocket_launch,
  baseCost: 1e12,
  productionPerSecond: 10e6,
),
BuildingType(
  id: 'time_machine',
  displayName: 'Temporal Mining Operation',
  description: 'Why wait for gold to form naturally? These machines mine '
      'the same deposits across thousands of years simultaneously.',
  icon: Icons.schedule,
  baseCost: 14e12,
  productionPerSecond: 65e6,
),
BuildingType(
  id: 'antimatter_condenser',
  displayName: 'Antimatter Transmutation Reactor',
  description: 'Matter and antimatter collisions release immense energy, '
      'allowing atoms to be rebuilt as gold.',
  icon: Icons.bolt,
  baseCost: 170e12,
  productionPerSecond: 430e6,
),
BuildingType(
  id: 'prism',
  displayName: 'Quantum Vacuum Harvester',
  description: 'Extracts gold atoms directly from quantum fluctuations '
      'in the fabric of empty space.',
  icon: Icons.blur_on,
  baseCost: 2.1e15,
  productionPerSecond: 2.9e9,
),
BuildingType(
  id: 'chancemaker',
  displayName: 'Probability Forge',
  description: 'Manipulates probability itself so that any random particle '
      'has a slightly higher chance of being gold.',
  icon: Icons.casino,
  baseCost: 26e15,
  productionPerSecond: 21e9,
),
BuildingType(
  id: 'fractal_engine',
  displayName: 'Fractal Gold Engine',
  description: 'Recursive machines that build smaller gold-producing '
      'machines inside themselves endlessly.',
  icon: Icons.hub,
  baseCost: 310e15,
  productionPerSecond: 150e9,
),
BuildingType(
  id: 'javascript_console',
  displayName: 'Reality Compiler',
  description: 'Advanced computation rewrites the laws of physics so that '
      'gold becomes the universe’s default element.',
  icon: Icons.memory,
  baseCost: 71e18,
  productionPerSecond: 1.1e12,
),
BuildingType(
  id: 'idleverse',
  displayName: 'Golden Microverse',
  description: 'Entire pocket universes are created where stars collapse '
      'into endless seas of gold.',
  icon: Icons.public,
  baseCost: 12e21,
  productionPerSecond: 8.3e12,
),
BuildingType(
  id: 'cortex_baker',
  displayName: 'Cosmic Transmutation Mind',
  description: 'A galaxy-spanning intelligence that understands matter '
      'so completely it can think gold into existence.',
  icon: Icons.psychology_alt,
  baseCost: 1.9e24,
  productionPerSecond: 64e12,
),
BuildingType(
  id: 'you',
  displayName: 'Universal Philosopher',
  description: 'You have mastered the ancient dream of alchemy. '
      'The universe itself now bends to your will, turning everything into gold.',
  icon: Icons.auto_awesome,
  baseCost: 540e24,
  productionPerSecond: 510e12,
),
    // ),
  ];
}
