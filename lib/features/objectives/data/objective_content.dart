import '../domain/objective.dart';

/// Task and quest definitions.
class ObjectiveContent {
  const ObjectiveContent._();

  static const daily = <Objective>[
    Objective(
      id: 'daily_walk',
      title: 'Roll the dice',
      description: 'Spend 20 travel rolls anywhere in the world.',
      kind: ObjectiveKind.travelRolls,
      cadence: ObjectiveCadence.daily,
      target: 20,
      reward: ObjectiveReward(xp: 120, gold: 90),
    ),
    Objective(
      id: 'daily_fights',
      title: 'Clear the road',
      description: 'Win 4 fights while travelling.',
      kind: ObjectiveKind.winFights,
      cadence: ObjectiveCadence.daily,
      target: 4,
      reward: ObjectiveReward(xp: 180, gold: 140),
    ),
    Objective(
      id: 'daily_gather',
      title: 'Fill the pack',
      description: 'Gather 8 materials.',
      kind: ObjectiveKind.gatherItems,
      cadence: ObjectiveCadence.daily,
      target: 8,
      reward: ObjectiveReward(xp: 150, gold: 110),
    ),
  ];

  static const weekly = <Objective>[
    Objective(
      id: 'weekly_dungeons',
      title: 'Delve',
      description: 'Clear 4 dungeons.',
      kind: ObjectiveKind.clearDungeon,
      cadence: ObjectiveCadence.weekly,
      target: 4,
      reward: ObjectiveReward(xp: 900, gold: 750, itemId: 'moonpetal', itemCount: 3),
    ),
    Objective(
      id: 'weekly_craft',
      title: 'Keep the forge warm',
      description: 'Craft 8 pieces of equipment.',
      kind: ObjectiveKind.craftItems,
      cadence: ObjectiveCadence.weekly,
      target: 8,
      reward: ObjectiveReward(xp: 800, gold: 600, itemId: 'moonpetal', itemCount: 2),
    ),
  ];

  /// A story chain gated on item level rather than character level.
  static const story = <Objective>[
    Objective(
      id: 'story_1',
      title: 'A Road Worth Walking',
      description: 'Spend your first 50 travel rolls and see what the roads hold.',
      kind: ObjectiveKind.travelRolls,
      cadence: ObjectiveCadence.story,
      target: 50,
      reward: ObjectiveReward(xp: 300, gold: 200),
      nextId: 'story_2',
    ),
    Objective(
      id: 'story_2',
      title: 'Something Worth Wearing',
      description: 'Reach item level 300 — gear is what makes you, not levels.',
      kind: ObjectiveKind.reachItemLevel,
      cadence: ObjectiveCadence.story,
      target: 300,
      reward: ObjectiveReward(xp: 700, gold: 500),
      requiresItemLevel: 100,
      nextId: 'story_3',
    ),
    Objective(
      id: 'story_3',
      title: 'The Warren Beneath',
      description: 'Clear a dungeon and bring something back.',
      kind: ObjectiveKind.clearDungeon,
      cadence: ObjectiveCadence.story,
      target: 1,
      reward: ObjectiveReward(xp: 900, gold: 700, itemId: 'greater_health_potion', itemCount: 3),
      requiresItemLevel: 250,
      nextId: 'story_4',
    ),
    Objective(
      id: 'story_4',
      title: 'Hands That Make',
      description: 'Craft 3 pieces of your own equipment.',
      kind: ObjectiveKind.craftItems,
      cadence: ObjectiveCadence.story,
      target: 3,
      reward: ObjectiveReward(xp: 1200, gold: 900),
      requiresItemLevel: 350,
      nextId: 'story_5',
    ),
    Objective(
      id: 'story_5',
      title: 'Enchanted',
      description: 'Reach item level 600. The Reach is waiting.',
      kind: ObjectiveKind.reachItemLevel,
      cadence: ObjectiveCadence.story,
      target: 600,
      reward: ObjectiveReward(xp: 2500, gold: 2000, itemId: 'wyrm_scale'),
      requiresItemLevel: 450,
    ),
  ];

  static List<Objective> get tasks => [...daily, ...weekly];

  static List<Objective> get all => [...daily, ...weekly, ...story];

  static Objective? byId(String id) {
    for (final objective in all) {
      if (objective.id == id) return objective;
    }
    return null;
  }
}
