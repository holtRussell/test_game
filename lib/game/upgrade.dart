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
      (name: 'Reinforced index finger', description: 'The mouse and cursors are twice as efficient.', unlock: 1, cost: 100),
      (name: 'Carpal tunnel prevention cream', description: 'The mouse and cursors are twice as efficient.', unlock: 1, cost: 500),
      (name: 'Ambidextrous', description: 'The mouse and cursors are twice as efficient.', unlock: 10, cost: 10000),
      (name: 'Thousand fingers', description: 'The mouse and cursors gain +0.1 cookies for each non-cursor object owned.', unlock: 25, cost: 100000),
      (name: 'Million fingers', description: 'Multiplies the gain from Thousand fingers by 5.', unlock: 50, cost: 1e7),
      (name: 'Billion fingers', description: 'Multiplies the gain from Thousand fingers by 10.', unlock: 100, cost: 1e8),
      (name: 'Trillion fingers', description: 'Multiplies the gain from Thousand fingers by 20.', unlock: 150, cost: 1e9),
      (name: 'Quadrillion fingers', description: 'Multiplies the gain from Thousand fingers by 20.', unlock: 200, cost: 1e10),
      (name: 'Quintillion fingers', description: 'Multiplies the gain from Thousand fingers by 20.', unlock: 250, cost: 1e13),
      (name: 'Sextillion fingers', description: 'Multiplies the gain from Thousand fingers by 20.', unlock: 300, cost: 1e16),
      (name: 'Septillion fingers', description: 'Multiplies the gain from Thousand fingers by 20.', unlock: 350, cost: 1e19),
      (name: 'Octillion fingers', description: 'Multiplies the gain from Thousand fingers by 20.', unlock: 400, cost: 1e22),
      (name: 'Nonillion fingers', description: 'Multiplies the gain from Thousand fingers by 20.', unlock: 450, cost: 1e25),
      (name: 'Decillion fingers', description: 'Multiplies the gain from Thousand fingers by 20.', unlock: 500, cost: 1e28),
      (name: 'Undecillion fingers', description: 'Multiplies the gain from Thousand fingers by 20.', unlock: 550, cost: 1e31),
    ],
    'grandma': [
      (name: 'Forwards from grandma', description: 'Grandmas are twice as efficient.', unlock: 1, cost: 1000),
      (name: 'Steel-plated rolling pins', description: 'Grandmas are twice as efficient.', unlock: 5, cost: 5000),
      (name: 'Lubricated dentures', description: 'Grandmas are twice as efficient.', unlock: 25, cost: 50000),
      (name: 'Prune juice', description: 'Grandmas are twice as efficient.', unlock: 50, cost: 5e6),
      (name: 'Double-thick glasses', description: 'Grandmas are twice as efficient.', unlock: 100, cost: 5e8),
      (name: 'Aging agents', description: 'Grandmas are twice as efficient.', unlock: 150, cost: 5e10),
      (name: 'Xtreme walkers', description: 'Grandmas are twice as efficient.', unlock: 200, cost: 5e13),
      (name: 'The Unbridling', description: 'Grandmas are twice as efficient.', unlock: 250, cost: 5e16),
      (name: 'Reverse dementia', description: 'Grandmas are twice as efficient.', unlock: 300, cost: 5e19),
      (name: 'Timeproof hair dyes', description: 'Grandmas are twice as efficient.', unlock: 350, cost: 5e22),
      (name: 'Good manners', description: 'Grandmas are twice as efficient.', unlock: 400, cost: 5e26),
      (name: 'Generation degeneration', description: 'Grandmas are twice as efficient.', unlock: 450, cost: 5e30),
      (name: 'Visits', description: 'Grandmas are twice as efficient.', unlock: 500, cost: 5e31),
      (name: 'Kitchen cabinets', description: 'Grandmas are twice as efficient.', unlock: 550, cost: 5e32),
      (name: 'Foam-tipped canes', description: 'Grandmas are twice as efficient.', unlock: 600, cost: 5e36),
    ],
    'farm': [
      (name: 'Cheap hoes', description: 'Farms are twice as efficient.', unlock: 1, cost: 11000),
      (name: 'Fertilizer', description: 'Farms are twice as efficient.', unlock: 5, cost: 55000),
      (name: 'Cookie trees', description: 'Farms are twice as efficient.', unlock: 25, cost: 550000),
      (name: 'Genetically-modified cookies', description: 'Farms are twice as efficient.', unlock: 50, cost: 5.5e7),
      (name: 'Gingerbread scarecrows', description: 'Farms are twice as efficient.', unlock: 100, cost: 5.5e9),
      (name: 'Pulsar sprinklers', description: 'Farms are twice as efficient.', unlock: 150, cost: 5.5e11),
      (name: 'Fudge fungus', description: 'Farms are twice as efficient.', unlock: 200, cost: 5.5e14),
      (name: 'Wheat triffids', description: 'Farms are twice as efficient.', unlock: 250, cost: 5.5e17),
      (name: 'Humane pesticides', description: 'Farms are twice as efficient.', unlock: 300, cost: 5.5e20),
      (name: 'Barnstars', description: 'Farms are twice as efficient.', unlock: 350, cost: 5.5e23),
      (name: 'Lindworms', description: 'Farms are twice as efficient.', unlock: 400, cost: 5.5e27),
      (name: 'Global seed vault', description: 'Farms are twice as efficient.', unlock: 450, cost: 5.5e31),
      (name: 'Reverse-veganism', description: 'Farms are twice as efficient.', unlock: 500, cost: 5.5e32),
      (name: 'Cookie mulch', description: 'Farms are twice as efficient.', unlock: 550, cost: 5.5e36),
      (name: 'Self-driving tractors', description: 'Farms are twice as efficient.', unlock: 600, cost: 5.5e40),
    ],
    'mine': [
      (name: 'Sugar gas', description: 'Mines are twice as efficient.', unlock: 1, cost: 120000),
      (name: 'Megadrill', description: 'Mines are twice as efficient.', unlock: 5, cost: 600000),
      (name: 'Ultradrill', description: 'Mines are twice as efficient.', unlock: 25, cost: 6e6),
      (name: 'Ultimadrill', description: 'Mines are twice as efficient.', unlock: 50, cost: 6e8),
      (name: 'H-bomb mining', description: 'Mines are twice as efficient.', unlock: 100, cost: 6e10),
      (name: 'Coreforge', description: 'Mines are twice as efficient.', unlock: 150, cost: 6e12),
      (name: 'Planetsplitters', description: 'Mines are twice as efficient.', unlock: 200, cost: 6e15),
      (name: 'Canola oil wells', description: 'Mines are twice as efficient.', unlock: 250, cost: 6e18),
      (name: 'Mole people', description: 'Mines are twice as efficient.', unlock: 300, cost: 6e21),
      (name: 'Mine canaries', description: 'Mines are twice as efficient.', unlock: 350, cost: 6e24),
      (name: 'Bore again', description: 'Mines are twice as efficient.', unlock: 400, cost: 6e28),
      (name: 'Air mining', description: 'Mines are twice as efficient.', unlock: 450, cost: 6e32),
      (name: 'Caramel alloys', description: 'Mines are twice as efficient.', unlock: 500, cost: 6e33),
      (name: 'Delicious mineralogy', description: 'Mines are twice as efficient.', unlock: 550, cost: 6e34),
      (name: 'Mineshaft supports', description: 'Mines are twice as efficient.', unlock: 600, cost: 6e38),
    ],
    'factory': [
      (name: 'Sturdier conveyor belts', description: 'Factories are twice as efficient.', unlock: 1, cost: 1.3e6),
      (name: 'Child labor', description: 'Factories are twice as efficient.', unlock: 5, cost: 6.5e6),
      (name: 'Sweatshop', description: 'Factories are twice as efficient.', unlock: 25, cost: 6.5e7),
      (name: 'Radium reactors', description: 'Factories are twice as efficient.', unlock: 50, cost: 6.5e9),
      (name: 'Recombobulators', description: 'Factories are twice as efficient.', unlock: 100, cost: 6.5e11),
      (name: 'Deep-bake process', description: 'Factories are twice as efficient.', unlock: 150, cost: 6.5e13),
      (name: 'Cyborg workforce', description: 'Factories are twice as efficient.', unlock: 200, cost: 6.5e16),
      (name: '78-hour days', description: 'Factories are twice as efficient.', unlock: 250, cost: 6.5e19),
      (name: 'Machine learning', description: 'Factories are twice as efficient.', unlock: 300, cost: 6.5e22),
      (name: 'Brownie point system', description: 'Factories are twice as efficient.', unlock: 350, cost: 6.5e25),
      (name: '"Volunteer" interns', description: 'Factories are twice as efficient.', unlock: 400, cost: 6.5e29),
      (name: 'Behavioral reframing', description: 'Factories are twice as efficient.', unlock: 450, cost: 6.5e33),
      (name: 'The infinity engine', description: 'Factories are twice as efficient.', unlock: 500, cost: 6.5e34),
      (name: 'N-dimensional assembly lines', description: 'Factories are twice as efficient.', unlock: 550, cost: 6.5e35),
      (name: 'Universal automation', description: 'Factories are twice as efficient.', unlock: 600, cost: 6.5e42),
    ],
    'bank': [
      (name: 'Taller tellers', description: 'Banks are twice as efficient.', unlock: 1, cost: 14e6),
      (name: 'Scissor-resistant credit cards', description: 'Banks are twice as efficient.', unlock: 5, cost: 70e6),
      (name: 'Acid-proof vaults', description: 'Banks are twice as efficient.', unlock: 25, cost: 700e6),
      (name: 'Chocolate coins', description: 'Banks are twice as efficient.', unlock: 50, cost: 70e9),
      (name: 'Exponential interest rates', description: 'Banks are twice as efficient.', unlock: 100, cost: 7e12),
      (name: 'Financial zen', description: 'Banks are twice as efficient.', unlock: 150, cost: 700e12),
      (name: 'Way of the wallet', description: 'Banks are twice as efficient.', unlock: 200, cost: 700e15),
      (name: 'The stuff rationale', description: 'Banks are twice as efficient.', unlock: 250, cost: 700e18),
      (name: 'Edible money', description: 'Banks are twice as efficient.', unlock: 300, cost: 700e21),
      (name: 'Grand supercycle', description: 'Banks are twice as efficient.', unlock: 350, cost: 700e24),
      (name: 'Rules of acquisition', description: 'Banks are twice as efficient.', unlock: 400, cost: 7e30),
      (name: 'Altruistic loop', description: 'Banks are twice as efficient.', unlock: 450, cost: 70e30),
      (name: 'Diminishing tax returns', description: 'Banks are twice as efficient.', unlock: 500, cost: 700e30),
      (name: 'Cookie Points', description: 'Banks are twice as efficient.', unlock: 550, cost: 7e36),
      (name: 'The big shortcake', description: 'Banks are twice as efficient.', unlock: 600, cost: 70e39),
    ],
    'temple': [
      (name: 'Golden idols', description: 'Temples are twice as efficient.', unlock: 1, cost: 200e6),
      (name: 'Sacrifices', description: 'Temples are twice as efficient.', unlock: 5, cost: 1e9),
      (name: 'Delicious blessing', description: 'Temples are twice as efficient.', unlock: 25, cost: 10e9),
      (name: 'Sun festival', description: 'Temples are twice as efficient.', unlock: 50, cost: 1e12),
      (name: 'Enlarged pantheon', description: 'Temples are twice as efficient.', unlock: 100, cost: 100e12),
      (name: 'Great Baker in the sky', description: 'Temples are twice as efficient.', unlock: 150, cost: 10e15),
      (name: 'Creation myth', description: 'Temples are twice as efficient.', unlock: 200, cost: 10e18),
      (name: 'Theocracy', description: 'Temples are twice as efficient.', unlock: 250, cost: 10e21),
      (name: 'Sick rap prayers', description: 'Temples are twice as efficient.', unlock: 300, cost: 10e24),
      (name: 'Psalm-reading', description: 'Temples are twice as efficient.', unlock: 350, cost: 10e27),
      (name: 'War of the gods', description: 'Temples are twice as efficient.', unlock: 400, cost: 100e27),
      (name: 'A novel idea', description: 'Temples are twice as efficient.', unlock: 450, cost: 1e33),
      (name: 'Apparitions', description: 'Temples are twice as efficient.', unlock: 500, cost: 10e33),
      (name: 'Negatheism', description: 'Temples are twice as efficient.', unlock: 550, cost: 100e33),
      (name: 'Temple traps', description: 'Temples are twice as efficient.', unlock: 600, cost: 1e48),
    ],
    'wizard_tower': [
      (name: 'Pointier hats', description: 'Wizard towers are twice as efficient.', unlock: 1, cost: 3.3e9),
      (name: 'Beardlier beards', description: 'Wizard towers are twice as efficient.', unlock: 5, cost: 16.5e9),
      (name: 'Ancient grimoires', description: 'Wizard towers are twice as efficient.', unlock: 25, cost: 165e9),
      (name: 'Kitchen curses', description: 'Wizard towers are twice as efficient.', unlock: 50, cost: 16.5e12),
      (name: 'School of sorcery', description: 'Wizard towers are twice as efficient.', unlock: 100, cost: 1.65e15),
      (name: 'Dark formulas', description: 'Wizard towers are twice as efficient.', unlock: 150, cost: 165e15),
      (name: 'Cookiemancy', description: 'Wizard towers are twice as efficient.', unlock: 200, cost: 165e18),
      (name: 'Rabbit trick', description: 'Wizard towers are twice as efficient.', unlock: 250, cost: 165e21),
      (name: 'Deluxe tailored wands', description: 'Wizard towers are twice as efficient.', unlock: 300, cost: 165e24),
      (name: 'Immobile spellcasting', description: 'Wizard towers are twice as efficient.', unlock: 350, cost: 165e27),
      (name: 'Electricity', description: 'Wizard towers are twice as efficient.', unlock: 400, cost: 1.65e30),
      (name: 'Spelling bees', description: 'Wizard towers are twice as efficient.', unlock: 450, cost: 16.5e30),
      (name: 'Wizard basements', description: 'Wizard towers are twice as efficient.', unlock: 500, cost: 165e30),
      (name: 'Magical realism', description: 'Wizard towers are twice as efficient.', unlock: 550, cost: 1.65e45),
      (name: 'Polymorphism', description: 'Wizard towers are twice as efficient.', unlock: 600, cost: 16.5e48),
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
      const grandmaTypeNames = [
        'Farmer', 'Miner', 'Worker', 'Banker', 'Priestess', 'Witch', 'Cosmic',
        'Transmuted', 'Altered', 'Grandmas\' grandmas', 'Antigrandma', 'Rainbow',
        'Lucky', 'Metagrandma', 'Binary', 'Alternate', 'Brainy', 'Clone',
      ];
      for (var i = 0; i < otherBuildings.length && i < grandmaTypeNames.length; i++) {
        final target = otherBuildings[i];
        final divisor = i + 1;
        final cost = _grandmaTypeCost(target);
        list.add(Upgrade(
          id: 'grandma_type_${target.id}',
          buildingId: 'grandma',
          name: '${grandmaTypeNames[i]} grandmas',
          description: 'Grandmas are twice as efficient. ${target.displayName}s gain +1% CpS per $divisor grandma(s).',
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
