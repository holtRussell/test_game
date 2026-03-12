import 'building_type.dart';

/// A purchasable upgrade. Unlock is controlled by building counts (Cookie Clicker style).
class Upgrade {
  const Upgrade({
    required this.id,
    required this.buildingId,
    required this.name,
    required this.description,
    required this.cost,
    this.selfMultiplier = 1.0,
    this.boostTargetBuildingId,
    this.boostPercentPerSource,
    this.minBuildingCount = 1,
    this.minOtherBuildingId,
    this.minOtherCount,
  });

  final String id;
  final String buildingId;
  final String name;
  final String description;
  final double cost;
  final double selfMultiplier;
  final String? boostTargetBuildingId;
  final double? boostPercentPerSource;
  final int minBuildingCount;
  final String? minOtherBuildingId;
  final int? minOtherCount;

  /// Tiered upgrade names and (unlock count, cost) from Cookie Clicker wiki – Building Upgrades chart.
  /// Only buildings up to Wizard Tower; no tiered upgrades for Shipment, Portal, etc.
  static const Map<String, List<({String name, String description, int unlock, double cost})>> _tieredData = {
    'cursor': [
  (name: 'Reinforced Pick Handle', description: 'Pickaxes are twice as efficient.', unlock: 1, cost: 100),
  (name: 'Ergonomic Mining Gloves', description: 'Pickaxes are twice as efficient.', unlock: 1, cost: 500),
  (name: 'Dual-Wield Pickaxes', description: 'Pickaxes are twice as efficient.', unlock: 10, cost: 10000),
  (name: 'Thousand Pick Strikes', description: 'Pickaxes gain +0.1 gold for each non-pickaxe building owned.', unlock: 25, cost: 100000),
  (name: 'Million Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 5.', unlock: 50, cost: 1e7),
  (name: 'Billion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 10.', unlock: 100, cost: 1e8),
  (name: 'Trillion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 20.', unlock: 150, cost: 1e9),
  (name: 'Quadrillion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 20.', unlock: 200, cost: 1e10),
  (name: 'Quintillion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 20.', unlock: 250, cost: 1e13),
  (name: 'Sextillion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 20.', unlock: 300, cost: 1e16),
  (name: 'Septillion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 20.', unlock: 350, cost: 1e19),
  (name: 'Octillion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 20.', unlock: 400, cost: 1e22),
  (name: 'Nonillion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 20.', unlock: 450, cost: 1e25),
  (name: 'Decillion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 20.', unlock: 500, cost: 1e28),
  (name: 'Undecillion Pick Strikes', description: 'Multiplies the gain from Thousand Pick Strikes by 20.', unlock: 550, cost: 1e31),
],

'grandma': [
  (name: 'Gold Prospecting Manuals', description: 'Prospectors are twice as efficient.', unlock: 1, cost: 1000),
  (name: 'Hardened Steel Pans', description: 'Prospectors are twice as efficient.', unlock: 5, cost: 5000),
  (name: 'Lucky Mining Charms', description: 'Prospectors are twice as efficient.', unlock: 25, cost: 50000),
  (name: 'Extra Strong Coffee', description: 'Prospectors are twice as efficient.', unlock: 50, cost: 5e6),
  (name: 'High-Powered Survey Lenses', description: 'Prospectors are twice as efficient.', unlock: 100, cost: 5e8),
  (name: 'Veteran Mining Instincts', description: 'Prospectors are twice as efficient.', unlock: 150, cost: 5e10),
  (name: 'All-Terrain Mining Boots', description: 'Prospectors are twice as efficient.', unlock: 200, cost: 5e13),
  (name: 'Prospector’s Guild', description: 'Prospectors are twice as efficient.', unlock: 250, cost: 5e16),
  (name: 'Quantum Prospecting', description: 'Prospectors are twice as efficient.', unlock: 300, cost: 5e19),
  (name: 'Temporal Prospectors', description: 'Prospectors are twice as efficient.', unlock: 350, cost: 5e22),
  (name: 'Legendary Gold Sense', description: 'Prospectors are twice as efficient.', unlock: 400, cost: 5e26),
  (name: 'Intergenerational Mining', description: 'Prospectors are twice as efficient.', unlock: 450, cost: 5e30),
  (name: 'Prospector Expeditions', description: 'Prospectors are twice as efficient.', unlock: 500, cost: 5e31),
  (name: 'Deep Core Exploration', description: 'Prospectors are twice as efficient.', unlock: 550, cost: 5e32),
  (name: 'Diamond-Tipped Tools', description: 'Prospectors are twice as efficient.', unlock: 600, cost: 5e36),
],

'farm': [
  (name: 'Industrial Dynamite', description: 'Dynamite Crews are twice as efficient.', unlock: 1, cost: 11000),
  (name: 'Seismic Detonators', description: 'Dynamite Crews are twice as efficient.', unlock: 5, cost: 55000),
  (name: 'Controlled Cave-Ins', description: 'Dynamite Crews are twice as efficient.', unlock: 25, cost: 550000),
  (name: 'Precision Blast Mapping', description: 'Dynamite Crews are twice as efficient.', unlock: 50, cost: 5.5e7),
  (name: 'Thermal Explosives', description: 'Dynamite Crews are twice as efficient.', unlock: 100, cost: 5.5e9),
  (name: 'Seismic Resonance Blasting', description: 'Dynamite Crews are twice as efficient.', unlock: 150, cost: 5.5e11),
  (name: 'Subterranean Shockwaves', description: 'Dynamite Crews are twice as efficient.', unlock: 200, cost: 5.5e14),
  (name: 'Planetary Fracturing', description: 'Dynamite Crews are twice as efficient.', unlock: 250, cost: 5.5e17),
  (name: 'Quantum Detonations', description: 'Dynamite Crews are twice as efficient.', unlock: 300, cost: 5.5e20),
  (name: 'Asteroid Blasting', description: 'Dynamite Crews are twice as efficient.', unlock: 350, cost: 5.5e23),
  (name: 'Core Destabilizers', description: 'Dynamite Crews are twice as efficient.', unlock: 400, cost: 5.5e27),
  (name: 'Vacuum Implosions', description: 'Dynamite Crews are twice as efficient.', unlock: 450, cost: 5.5e31),
  (name: 'Hypernova Charges', description: 'Dynamite Crews are twice as efficient.', unlock: 500, cost: 5.5e32),
  (name: 'Reality Fractures', description: 'Dynamite Crews are twice as efficient.', unlock: 550, cost: 5.5e36),
  (name: 'Dimensional Explosives', description: 'Dynamite Crews are twice as efficient.', unlock: 600, cost: 5.5e40),
],

'mine': [
  (name: 'Hydraulic Drill Heads', description: 'Deep-Core Drills are twice as efficient.', unlock: 1, cost: 120000),
  (name: 'Mega Drill Bits', description: 'Deep-Core Drills are twice as efficient.', unlock: 5, cost: 600000),
  (name: 'Ultradrill Systems', description: 'Deep-Core Drills are twice as efficient.', unlock: 25, cost: 6e6),
  (name: 'Ultimadrill Engines', description: 'Deep-Core Drills are twice as efficient.', unlock: 50, cost: 6e8),
  (name: 'Thermonuclear Drilling', description: 'Deep-Core Drills are twice as efficient.', unlock: 100, cost: 6e10),
  (name: 'Coreforge Reactors', description: 'Deep-Core Drills are twice as efficient.', unlock: 150, cost: 6e12),
  (name: 'Planet-Piercing Drills', description: 'Deep-Core Drills are twice as efficient.', unlock: 200, cost: 6e15),
  (name: 'Mantle Boreholes', description: 'Deep-Core Drills are twice as efficient.', unlock: 250, cost: 6e18),
  (name: 'Magma Extraction', description: 'Deep-Core Drills are twice as efficient.', unlock: 300, cost: 6e21),
  (name: 'Seismic Stabilizers', description: 'Deep-Core Drills are twice as efficient.', unlock: 350, cost: 6e24),
  (name: 'Quantum Drill Heads', description: 'Deep-Core Drills are twice as efficient.', unlock: 400, cost: 6e28),
  (name: 'Vacuum Drilling', description: 'Deep-Core Drills are twice as efficient.', unlock: 450, cost: 6e32),
  (name: 'Antimatter Boreholes', description: 'Deep-Core Drills are twice as efficient.', unlock: 500, cost: 6e33),
  (name: 'Exotic Mineral Physics', description: 'Deep-Core Drills are twice as efficient.', unlock: 550, cost: 6e34),
  (name: 'Planetary Core Stabilizers', description: 'Deep-Core Drills are twice as efficient.', unlock: 600, cost: 6e38),
],
    'factory': [
  (name: 'Corrosion-Resistant Tanks', description: 'Acid Refineries are twice as efficient.', unlock: 1, cost: 1.3e6),
  (name: 'Industrial Solvents', description: 'Acid Refineries are twice as efficient.', unlock: 5, cost: 6.5e6),
  (name: 'High-Pressure Dissolution', description: 'Acid Refineries are twice as efficient.', unlock: 25, cost: 6.5e7),
  (name: 'Molecular Separation', description: 'Acid Refineries are twice as efficient.', unlock: 50, cost: 6.5e9),
  (name: 'Atomic Refinement', description: 'Acid Refineries are twice as efficient.', unlock: 100, cost: 6.5e11),
  (name: 'Subatomic Catalysts', description: 'Acid Refineries are twice as efficient.', unlock: 150, cost: 6.5e13),
  (name: 'Self-Optimizing Reactors', description: 'Acid Refineries are twice as efficient.', unlock: 200, cost: 6.5e16),
  (name: 'Continuous Transmutation Lines', description: 'Acid Refineries are twice as efficient.', unlock: 250, cost: 6.5e19),
  (name: 'Machine Learning Chemistry', description: 'Acid Refineries are twice as efficient.', unlock: 300, cost: 6.5e22),
  (name: 'Autonomous Nanorefineries', description: 'Acid Refineries are twice as efficient.', unlock: 350, cost: 6.5e25),
  (name: 'Matter Recombination', description: 'Acid Refineries are twice as efficient.', unlock: 400, cost: 6.5e29),
  (name: 'Quantum Chemical Plants', description: 'Acid Refineries are twice as efficient.', unlock: 450, cost: 6.5e33),
  (name: 'Infinite Refinement Loop', description: 'Acid Refineries are twice as efficient.', unlock: 500, cost: 6.5e34),
  (name: 'N-Dimensional Reactors', description: 'Acid Refineries are twice as efficient.', unlock: 550, cost: 6.5e35),
  (name: 'Universal Matter Processing', description: 'Acid Refineries are twice as efficient.', unlock: 600, cost: 6.5e42),
],

'bank': [
  (name: 'Alchemist Ledgers', description: 'Transmutation Workshops are twice as efficient.', unlock: 1, cost: 14e6),
  (name: 'Lead-to-Gold Formula', description: 'Transmutation Workshops are twice as efficient.', unlock: 5, cost: 70e6),
  (name: 'Philosopher Stone Fragments', description: 'Transmutation Workshops are twice as efficient.', unlock: 25, cost: 700e6),
  (name: 'Transmutation Circles', description: 'Transmutation Workshops are twice as efficient.', unlock: 50, cost: 70e9),
  (name: 'Arcane Metallurgy', description: 'Transmutation Workshops are twice as efficient.', unlock: 100, cost: 7e12),
  (name: 'Alchemical Enlightenment', description: 'Transmutation Workshops are twice as efficient.', unlock: 150, cost: 700e12),
  (name: 'Guild of Master Alchemists', description: 'Transmutation Workshops are twice as efficient.', unlock: 200, cost: 700e15),
  (name: 'Perfect Philosopher Stone', description: 'Transmutation Workshops are twice as efficient.', unlock: 250, cost: 700e18),
  (name: 'Reality Transmutation', description: 'Transmutation Workshops are twice as efficient.', unlock: 300, cost: 700e21),
  (name: 'Alchemical Infinity', description: 'Transmutation Workshops are twice as efficient.', unlock: 350, cost: 700e24),
  (name: 'Universal Metallurgy', description: 'Transmutation Workshops are twice as efficient.', unlock: 400, cost: 7e30),
  (name: 'Self-Transmuting Matter', description: 'Transmutation Workshops are twice as efficient.', unlock: 450, cost: 70e30),
  (name: 'Gold Singularity', description: 'Transmutation Workshops are twice as efficient.', unlock: 500, cost: 700e30),
  (name: 'Philosopher Multiverse', description: 'Transmutation Workshops are twice as efficient.', unlock: 550, cost: 7e36),
  (name: 'Infinite Alchemy', description: 'Transmutation Workshops are twice as efficient.', unlock: 600, cost: 70e39),
],

'temple': [
  (name: 'Particle Stabilizers', description: 'Gold Synthesizers are twice as efficient.', unlock: 1, cost: 200e6),
  (name: 'Proton Rearrangement', description: 'Gold Synthesizers are twice as efficient.', unlock: 5, cost: 1e9),
  (name: 'Atomic Reconfiguration', description: 'Gold Synthesizers are twice as efficient.', unlock: 25, cost: 10e9),
  (name: 'Nuclear Precision', description: 'Gold Synthesizers are twice as efficient.', unlock: 50, cost: 1e12),
  (name: 'Collider Networks', description: 'Gold Synthesizers are twice as efficient.', unlock: 100, cost: 100e12),
  (name: 'Particle Supercolliders', description: 'Gold Synthesizers are twice as efficient.', unlock: 150, cost: 10e15),
  (name: 'Stellar Particle Beams', description: 'Gold Synthesizers are twice as efficient.', unlock: 200, cost: 10e18),
  (name: 'Planetary Atom Forges', description: 'Gold Synthesizers are twice as efficient.', unlock: 250, cost: 10e21),
  (name: 'Quantum Matter Conversion', description: 'Gold Synthesizers are twice as efficient.', unlock: 300, cost: 10e24),
  (name: 'Subspace Particle Streams', description: 'Gold Synthesizers are twice as efficient.', unlock: 350, cost: 10e27),
  (name: 'Universal Atom Engines', description: 'Gold Synthesizers are twice as efficient.', unlock: 400, cost: 100e27),
  (name: 'Reality Particle Physics', description: 'Gold Synthesizers are twice as efficient.', unlock: 450, cost: 1e33),
  (name: 'Cosmic Element Factories', description: 'Gold Synthesizers are twice as efficient.', unlock: 500, cost: 10e33),
  (name: 'Multiversal Matter Synthesis', description: 'Gold Synthesizers are twice as efficient.', unlock: 550, cost: 100e33),
  (name: 'Primordial Element Creation', description: 'Gold Synthesizers are twice as efficient.', unlock: 600, cost: 1e48),
],

'wizard_tower': [
  (name: 'Quantum Sensors', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 1, cost: 3.3e9),
  (name: 'Probability Mapping', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 5, cost: 16.5e9),
  (name: 'Wavefunction Surveying', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 25, cost: 165e9),
  (name: 'Parallel Ore Detection', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 50, cost: 16.5e12),
  (name: 'Superposition Prospecting', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 100, cost: 1.65e15),
  (name: 'Multiverse Scanning', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 150, cost: 165e15),
  (name: 'Probability Collapse Mining', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 200, cost: 165e18),
  (name: 'Quantum Reality Surveying', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 250, cost: 165e21),
  (name: 'Probability Engines', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 300, cost: 165e24),
  (name: 'Infinite Scan Arrays', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 350, cost: 165e27),
  (name: 'Quantum Lensing', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 400, cost: 1.65e30),
  (name: 'Dimensional Prospecting', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 450, cost: 16.5e30),
  (name: 'Hyperdimensional Surveys', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 500, cost: 165e30),
  (name: 'Reality Wave Detection', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 550, cost: 1.65e45),
  (name: 'Omniscient Ore Mapping', description: 'Quantum Ore Scanners are twice as efficient.', unlock: 600, cost: 16.5e48),
],
  };

  static const int _grandmaTypeOtherCount = 15;

  static List<Upgrade>? _allCache;

  static List<Upgrade> get all {
    _allCache ??= _buildAll();
    return _allCache!;
  }

  static List<Upgrade> _buildAll() {
    final list = <Upgrade>[];
    final buildings = BuildingType.all;

    for (var b = 0; b < buildings.length; b++) {
      final type = buildings[b];
      final tierList = _tieredData[type.id];
      if (tierList != null) {
        for (var t = 0; t < tierList.length; t++) {
          final row = tierList[t];
          list.add(Upgrade(
            id: '${type.id}_tier_${t + 1}',
            buildingId: type.id,
            name: row.name,
            description: 'Lv. ${t + 1}: ${row.name}: ${row.description}',
            cost: row.cost,
            selfMultiplier: 2.0,
            minBuildingCount: row.unlock,
          ));
        }
      }
      // No tiered upgrades for buildings after Wizard Tower (Shipment, Portal, etc.)
    }

    final grandma = buildings.where((x) => x.id == 'grandma').firstOrNull;
    if (grandma != null) {
      final otherBuildings = buildings.where((x) => x.id != 'grandma' && x.id != 'cursor').toList();
      // Mining-themed roles: each Miner specialty boosts the corresponding building.
      const grandmaTypeNames = [
        'Pyromaniac Miners',      // Blast Mining
        'Core Driller Miners',    // Deep-Core Drill
        'Refinery Crew',          // Industrial Acid Refinery
        'Alchemist Miners',       // Lead Transmutation Workshop
        'Particle Miners',        // Subatomic Gold Synthesizer
        'Quantum Prospectors',    // Quantum Ore Scanner
        'Matter Converter Crew',  // Localized Matter Converter
        'Stellar Miners',        // Stellar Gold Synthesizer
        'Asteroid Miners',       // Asteroid Mining Fleet
        'Temporal Miners',       // Temporal Mining Operation
        'Antimatter Miners',     // Antimatter Transmutation Reactor
        'Vacuum Miners',         // Quantum Vacuum Harvester
        'Probability Miners',    // Probability Forge
        'Fractal Miners',        // Fractal Gold Engine
        'Reality Compiler Crew', // Reality Compiler
        'Microverse Miners',     // Golden Microverse
        'Cosmic Mind Miners',    // Cosmic Transmutation Mind
        'Philosopher Miners',    // Universal Philosopher
      ];
      for (var i = 0; i < otherBuildings.length && i < grandmaTypeNames.length; i++) {
        final target = otherBuildings[i];
        final divisor = i + 2;
        final cost = _grandmaTypeCost(target);
        list.add(Upgrade(
          id: 'grandma_type_${target.id}',
          buildingId: 'grandma',
          name: grandmaTypeNames[i],
          description: 'Miners are twice as efficient. ${target.displayName} gains +1% production per $divisor Miners.',
          cost: cost,
          selfMultiplier: 2.0,
          boostTargetBuildingId: target.id,
          boostPercentPerSource: 0.01 / divisor,
          minBuildingCount: 1,
          minOtherBuildingId: target.id,
          minOtherCount: _grandmaTypeOtherCount,
        ));
      }
    }

    return list;
  }

  static double _grandmaTypeCost(BuildingType target) {
    if (target.id == 'farm') return 55000;
    if (target.id == 'mine') return 600000;
    if (target.id == 'factory') return 6.5e6;
    if (target.id == 'bank') return 70e6;
    if (target.id == 'temple') return 1e9;
    if (target.id == 'wizard_tower') return 16.5e9;
    if (target.id == 'shipment') return 255e9;
    if (target.id == 'alchemy_lab') return 3.75e12;
    if (target.id == 'portal') return 50e12;
    if (target.id == 'time_machine') return 700e12;
    if (target.id == 'antimatter_condenser') return 8.5e15;
    if (target.id == 'prism') return 105e15;
    if (target.id == 'chancemaker') return 1.3e18;
    if (target.id == 'fractal_engine') return 15.5e18;
    if (target.id == 'javascript_console') return 3.55e21;
    if (target.id == 'idleverse') return 600e21;
    if (target.id == 'cortex_baker') return 95e24;
    if (target.id == 'you') return 27e27;
    return target.baseCost * 50;
  }

  static List<Upgrade> forBuilding(String buildingId) {
    return all.where((u) => u.buildingId == buildingId).toList();
  }
}
