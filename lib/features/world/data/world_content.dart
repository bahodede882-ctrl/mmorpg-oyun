import '../domain/zone.dart';

/// The world map. Zones gate by level, and each shifts the travel die by its
/// own danger rating, so where you roll is a real choice rather than a reskin.
class WorldContent {
  const WorldContent._();

  static const zones = <Zone>[
    Zone(
      id: 'greenfields',
      name: 'The Greenfields',
      description: 'Cart ruts, hedgerows, and the occasional bad-tempered goose.',
      minLevel: 1,
      lootTier: 1,
      enemyIds: ['cave_rat', 'bandit'],
      travelModifier: 0,
      ambience: [
        'A cart passes the other way. The driver does not look up.',
        'Wind moves through the barley in one long slow wave.',
        'You pass a milestone worn smooth enough to be unreadable.',
        'Somewhere behind the hedge, a dog is having a very serious argument.',
        'The road forks, rejoins itself, and pretends nothing happened.',
      ],
    ),
    Zone(
      id: 'kings_road',
      name: "The King's Road",
      description: 'Well-paved, well-patrolled, and not nearly as safe as that suggests.',
      minLevel: 5,
      lootTier: 2,
      enemyIds: ['bandit', 'cave_rat'],
      travelModifier: -1,
      ambience: [
        'A patrol nods at you and keeps walking. They look tired.',
        'Someone has scratched a rude drawing into the milestone.',
        'Two merchants argue about the price of salt for a full mile.',
        'The paving stones here are older than the kingdom that laid them.',
        'A crow keeps pace with you for a while, then loses interest.',
      ],
    ),
    Zone(
      id: 'sunken_mire',
      name: 'The Sunken Mire',
      description: 'The water is warm. That is the worst part.',
      minLevel: 12,
      lootTier: 4,
      enemyIds: ['bog_lurker', 'bandit'],
      travelModifier: -2,
      ambience: [
        'Something large moves under the surface and decides against it.',
        'The reeds close behind you a little faster than they parted.',
        'A drowned fencepost marks a field that is no longer there.',
        'Mist sits at exactly chest height for a quarter of an hour.',
        'You hear bells. There is no church within forty miles.',
      ],
    ),
    Zone(
      id: 'ashfall_reach',
      name: 'Ashfall Reach',
      description: 'Nothing grows. Everything watches.',
      minLevel: 20,
      lootTier: 6,
      enemyIds: ['ash_revenant', 'bog_lurker'],
      travelModifier: -3,
      ambience: [
        'Ash falls upward for a moment, then remembers itself.',
        'Your footprints fill in behind you before you have finished making them.',
        'A bell-tower leans out of the slope at an impossible angle.',
        'The ground is warm through your boots. It should not be.',
        'For a moment the ash makes a shape. Then it is only ash.',
      ],
    ),
  ];

  static Zone? zoneById(String id) {
    for (final zone in zones) {
      if (zone.id == id) return zone;
    }
    return null;
  }

  /// Traveller lines. Each is paired with a genuine payout by the roller, so
  /// an NPC that mentions a reward always actually hands one over.
  static const npcLines = <String>[
    'A pedlar sells you something you did not need, then gives you change you did not expect.',
    'A pilgrim shares bread and asks nothing for it.',
    'A tax collector eyes your gear, reconsiders, and moves along.',
    'A courier presses a sealed letter into your hands by mistake, then pays you to forget it.',
    'An old soldier tells you where not to walk. The advice is worth something.',
    'A child sells you a "treasure map". It is a drawing of a duck. You keep it.',
  ];

  static const hazardLines = <String>[
    'The verge gives way and you go down hard.',
    'Something bites through your boot before you see it.',
    'You misjudge the ford. The cold takes longer to leave than the water does.',
    'A deadfall shifts as you pass under it.',
    'The air here is wrong, and your lungs let you know.',
  ];

  static const shrineLines = <String>[
    'A wayside shrine, kept clean by someone who never signs their name.',
    'Cold water from a spring that has never once run dry.',
    'You sleep an hour under a hedge and wake up better than you have any right to be.',
    'A cairn with an offering bowl. You leave a coin and take a breath.',
  ];

  /// Gathering nodes found while walking, mapped to the material they yield.
  static const resourceNodes = <String, ResourceNode>{
    'river_trout': ResourceNode('A slow pool under the bank', 1),
    'wheat_sheaf': ResourceNode('A field going unharvested', 1),
    'oak_log': ResourceNode('A storm-felled oak, still sound', 1),
    'iron_ore': ResourceNode('Rust-red seam broken open by frost', 2),
    'boar_hide': ResourceNode('Fresh tracks in the mud', 3),
    'stag_antler': ResourceNode('A shed antler, still heavy', 6),
    'glass_eel': ResourceNode('Something pale coils in the shallows', 10),
    'moonpetal': ResourceNode('A pale bloom open at the wrong hour', 14),
    'wyrm_scale': ResourceNode('A scale the size of a dinner plate', 20),
    // Grade 2-5 lines. Level gates rise with grade so the rarer half of every
    // profession is something you travel toward, not something you trip over.
    'silt_perch': ResourceNode('Something roots about in the silt', 2),
    'flax_bundle': ResourceNode('Flax left standing past the harvest', 2),
    'silverseam_ore': ResourceNode('A bright thread in the rock face', 3),
    'ironbark_log': ResourceNode('Bark that has turned the last two axes', 4),
    'silver_pike': ResourceNode('A long shadow holding against the current', 8),
    'heartwood_bough': ResourceNode('A bough down in the winter storms', 9),
    'coldiron_ore': ResourceNode('Rock that stays cold in the sun', 11),
    'direwolf_pelt': ResourceNode('A kill someone else walked away from', 13),
    'silkroot': ResourceNode('Pale root splitting into thread', 15),
    'shadeoak_limb': ResourceNode('A limb from a tree the sun misses', 17),
    'gryphon_feather': ResourceNode('A feather longer than your forearm', 18),
    'starfall_iron': ResourceNode('A crater, and something still warm in it', 22),
    'sunbloom': ResourceNode('A bloom open at exactly noon', 26),
    'worldroot_stave': ResourceNode('Cut wood that is somehow still green', 30),
    'adamant_shard': ResourceNode('A shard that has scored the stone around it', 34),
  };

  /// Nodes a player of [level] is actually able to harvest.
  static List<MapEntry<String, ResourceNode>> nodesFor(int level) => [
        for (final entry in resourceNodes.entries)
          if (entry.value.levelRequired <= level) entry,
      ];
}

class ResourceNode {
  const ResourceNode(this.description, this.levelRequired);

  final String description;
  final int levelRequired;
}
