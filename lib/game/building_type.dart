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
      baseCost: 1100,
      productionPerSecond: 8,
    ),
    BuildingType(
      id: 'mine',
      displayName: 'Mine',
      description: 'Mines chocolate chips and other cookie minerals from the earth. '
          'Heavy machinery works around the clock to extract sweet resources.',
      icon: Icons.landscape,
      baseCost: 12000,
      productionPerSecond: 47,
    ),
    BuildingType(
      id: 'factory',
      displayName: 'Factory',
      description: 'Produces cookies in bulk. Automated assembly lines and '
          'conveyor belts ensure maximum output with minimal waste.',
      icon: Icons.factory,
      baseCost: 130000,
      productionPerSecond: 260,
    ),
    BuildingType(
      id: 'bank',
      displayName: 'Bank',
      description: 'Generates cookies from cookie reserves and interest. '
          'Money might not grow on trees, but cookies do in the vault.',
      icon: Icons.account_balance,
      baseCost: 1.4e6,
      productionPerSecond: 1400,
    ),
    BuildingType(
      id: 'temple',
      displayName: 'Temple',
      description: 'The cookie gods demand tribute. Temples convert faith '
          'into cookies through ancient rituals and divine ovens.',
      icon: Icons.temple_hindu,
      baseCost: 20e6,
      productionPerSecond: 7800,
    ),
    BuildingType(
      id: 'wizard_tower',
      displayName: 'Wizard Tower',
      description: 'Wizards conjure cookies from thin air using magic. '
          'Each tower adds a steady stream of enchanted cookies.',
      icon: Icons.auto_awesome,
      baseCost: 330e6,
      productionPerSecond: 44000,
    ),
    // BuildingType(
    //   id: 'shipment',
    //   displayName: 'Shipment',
    //   description: 'Ships deliver cookies from distant bakeries. '
    //       'Global supply chains keep the cookie flow unstoppable.',
    //   icon: Icons.local_shipping,
    //   baseCost: 5.1e9,
    //   productionPerSecond: 260000,
    // ),
    // BuildingType(
    //   id: 'alchemy_lab',
    //   displayName: 'Alchemy Lab',
    //   description: 'Turn lead into cookies—or at least sugar into gold. '
    //       'Alchemists have perfected the cookie transmutation formula.',
    //   icon: Icons.science,
    //   baseCost: 75e9,
    //   productionPerSecond: 1.6e6,
    // ),
    // BuildingType(
    //   id: 'portal',
    //   displayName: 'Portal',
    //   description: 'Opens rifts to cookie-rich dimensions. '
    //       'Infinite parallel universes mean infinite cookie potential.',
    //   icon: Icons.public,
    //   baseCost: 1e12,
    //   productionPerSecond: 10e6,
    // ),
    // BuildingType(
    //   id: 'time_machine',
    //   displayName: 'Time Machine',
    //   description: 'Borrow cookies from the past and future. '
    //       'Temporal arbitrage keeps production flowing across the ages.',
    //   icon: Icons.access_time,
    //   baseCost: 14e12,
    //   productionPerSecond: 65e6,
    // ),
    // BuildingType(
    //   id: 'antimatter_condenser',
    //   displayName: 'Antimatter Condenser',
    //   description: 'Condenses antimatter into cookie matter. '
    //       'Particle physics has never been so delicious.',
    //   icon: Icons.precision_manufacturing,
    //   baseCost: 170e12,
    //   productionPerSecond: 430e6,
    // ),
    // BuildingType(
    //   id: 'prism',
    //   displayName: 'Prism',
    //   description: 'Bends light into cookies through crystallized sugar. '
    //       'Rainbow cookies flow from every spectrum.',
    //   icon: Icons.light_mode,
    //   baseCost: 2.1e15,
    //   productionPerSecond: 2.9e9,
    // ),
    // BuildingType(
    //   id: 'chancemaker',
    //   displayName: 'Chancemaker',
    //   description: 'Gambles with reality to summon cookies from possibility. '
    //       'Every quantum fluctuation might yield a cookie.',
    //   icon: Icons.casino,
    //   baseCost: 26e15,
    //   productionPerSecond: 21e9,
    // ),
    // BuildingType(
    //   id: 'fractal_engine',
    //   displayName: 'Fractal Engine',
    //   description: 'Recursive cookie generation at infinite scale. '
    //       'Each engine contains smaller engines, each producing cookies.',
    //   icon: Icons.extension,
    //   baseCost: 310e15,
    //   productionPerSecond: 150e9,
    // ),
    // BuildingType(
    //   id: 'javascript_console',
    //   displayName: 'Javascript Console',
    //   description: 'Runs cookie-generating scripts in the void. '
    //       'The original Cookie Clicker runs here, in spirit.',
    //   icon: Icons.code,
    //   baseCost: 71e18,
    //   productionPerSecond: 1.1e12,
    // ),
    // BuildingType(
    //   id: 'idleverse',
    //   displayName: 'Idleverse',
    //   description: 'A universe that exists only to bake cookies while you\'re away. '
    //       'Idle games within idle games.',
    //   icon: Icons.language,
    //   baseCost: 12e21,
    //   productionPerSecond: 8.3e12,
    // ),
    // BuildingType(
    //   id: 'cortex_baker',
    //   displayName: 'Cortex Baker',
    //   description: 'Neural networks that dream of cookies and bake them into reality. '
    //       'AI-powered pastry at its finest.',
    //   icon: Icons.psychology,
    //   baseCost: 1.9e24,
    //   productionPerSecond: 64e12,
    // ),
    // BuildingType(
    //   id: 'you',
    //   displayName: 'You',
    //   description: 'The final building: you, clicking and baking across time. '
    //       'The ultimate cookie producer is the one playing the game.',
    //   icon: Icons.person,
    //   baseCost: 540e24,
    //   productionPerSecond: 510e12,
    // ),
  ];
}
