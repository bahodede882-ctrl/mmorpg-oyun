// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_models.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedPlayerCollection on Isar {
  IsarCollection<CachedPlayer> get cachedPlayers => this.collection();
}

const CachedPlayerSchema = CollectionSchema(
  name: r'CachedPlayer',
  id: -8118771665716759509,
  properties: {
    r'attack': PropertySchema(id: 0, name: r'attack', type: IsarType.long),
    r'avatarUrl': PropertySchema(
      id: 1,
      name: r'avatarUrl',
      type: IsarType.string,
    ),
    r'cachedAt': PropertySchema(
      id: 2,
      name: r'cachedAt',
      type: IsarType.dateTime,
    ),
    r'defense': PropertySchema(id: 3, name: r'defense', type: IsarType.long),
    r'energy': PropertySchema(id: 4, name: r'energy', type: IsarType.long),
    r'energyUpdatedAt': PropertySchema(
      id: 5,
      name: r'energyUpdatedAt',
      type: IsarType.dateTime,
    ),
    r'gems': PropertySchema(id: 6, name: r'gems', type: IsarType.long),
    r'gold': PropertySchema(id: 7, name: r'gold', type: IsarType.long),
    r'guildId': PropertySchema(id: 8, name: r'guildId', type: IsarType.string),
    r'hp': PropertySchema(id: 9, name: r'hp', type: IsarType.long),
    r'level': PropertySchema(id: 10, name: r'level', type: IsarType.long),
    r'playerId': PropertySchema(
      id: 11,
      name: r'playerId',
      type: IsarType.string,
    ),
    r'pvpRating': PropertySchema(
      id: 12,
      name: r'pvpRating',
      type: IsarType.long,
    ),
    r'rolls': PropertySchema(id: 13, name: r'rolls', type: IsarType.long),
    r'rollsUpdatedAt': PropertySchema(
      id: 14,
      name: r'rollsUpdatedAt',
      type: IsarType.dateTime,
    ),
    r'speed': PropertySchema(id: 15, name: r'speed', type: IsarType.long),
    r'totalRolls': PropertySchema(
      id: 16,
      name: r'totalRolls',
      type: IsarType.long,
    ),
    r'username': PropertySchema(
      id: 17,
      name: r'username',
      type: IsarType.string,
    ),
    r'xp': PropertySchema(id: 18, name: r'xp', type: IsarType.long),
  },

  estimateSize: _cachedPlayerEstimateSize,
  serialize: _cachedPlayerSerialize,
  deserialize: _cachedPlayerDeserialize,
  deserializeProp: _cachedPlayerDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'playerId': IndexSchema(
      id: 8338580293383144444,
      name: r'playerId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'playerId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cachedPlayerGetId,
  getLinks: _cachedPlayerGetLinks,
  attach: _cachedPlayerAttach,
  version: '3.3.2',
);

int _cachedPlayerEstimateSize(
  CachedPlayer object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.avatarUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.guildId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.playerId.length * 3;
  bytesCount += 3 + object.username.length * 3;
  return bytesCount;
}

void _cachedPlayerSerialize(
  CachedPlayer object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.attack);
  writer.writeString(offsets[1], object.avatarUrl);
  writer.writeDateTime(offsets[2], object.cachedAt);
  writer.writeLong(offsets[3], object.defense);
  writer.writeLong(offsets[4], object.energy);
  writer.writeDateTime(offsets[5], object.energyUpdatedAt);
  writer.writeLong(offsets[6], object.gems);
  writer.writeLong(offsets[7], object.gold);
  writer.writeString(offsets[8], object.guildId);
  writer.writeLong(offsets[9], object.hp);
  writer.writeLong(offsets[10], object.level);
  writer.writeString(offsets[11], object.playerId);
  writer.writeLong(offsets[12], object.pvpRating);
  writer.writeLong(offsets[13], object.rolls);
  writer.writeDateTime(offsets[14], object.rollsUpdatedAt);
  writer.writeLong(offsets[15], object.speed);
  writer.writeLong(offsets[16], object.totalRolls);
  writer.writeString(offsets[17], object.username);
  writer.writeLong(offsets[18], object.xp);
}

CachedPlayer _cachedPlayerDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedPlayer();
  object.attack = reader.readLong(offsets[0]);
  object.avatarUrl = reader.readStringOrNull(offsets[1]);
  object.cachedAt = reader.readDateTime(offsets[2]);
  object.defense = reader.readLong(offsets[3]);
  object.energy = reader.readLong(offsets[4]);
  object.energyUpdatedAt = reader.readDateTime(offsets[5]);
  object.gems = reader.readLong(offsets[6]);
  object.gold = reader.readLong(offsets[7]);
  object.guildId = reader.readStringOrNull(offsets[8]);
  object.hp = reader.readLong(offsets[9]);
  object.isarId = id;
  object.level = reader.readLong(offsets[10]);
  object.playerId = reader.readString(offsets[11]);
  object.pvpRating = reader.readLong(offsets[12]);
  object.rolls = reader.readLong(offsets[13]);
  object.rollsUpdatedAt = reader.readDateTime(offsets[14]);
  object.speed = reader.readLong(offsets[15]);
  object.totalRolls = reader.readLong(offsets[16]);
  object.username = reader.readString(offsets[17]);
  object.xp = reader.readLong(offsets[18]);
  return object;
}

P _cachedPlayerDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    case 7:
      return (reader.readLong(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readLong(offset)) as P;
    case 11:
      return (reader.readString(offset)) as P;
    case 12:
      return (reader.readLong(offset)) as P;
    case 13:
      return (reader.readLong(offset)) as P;
    case 14:
      return (reader.readDateTime(offset)) as P;
    case 15:
      return (reader.readLong(offset)) as P;
    case 16:
      return (reader.readLong(offset)) as P;
    case 17:
      return (reader.readString(offset)) as P;
    case 18:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cachedPlayerGetId(CachedPlayer object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _cachedPlayerGetLinks(CachedPlayer object) {
  return [];
}

void _cachedPlayerAttach(
  IsarCollection<dynamic> col,
  Id id,
  CachedPlayer object,
) {
  object.isarId = id;
}

extension CachedPlayerByIndex on IsarCollection<CachedPlayer> {
  Future<CachedPlayer?> getByPlayerId(String playerId) {
    return getByIndex(r'playerId', [playerId]);
  }

  CachedPlayer? getByPlayerIdSync(String playerId) {
    return getByIndexSync(r'playerId', [playerId]);
  }

  Future<bool> deleteByPlayerId(String playerId) {
    return deleteByIndex(r'playerId', [playerId]);
  }

  bool deleteByPlayerIdSync(String playerId) {
    return deleteByIndexSync(r'playerId', [playerId]);
  }

  Future<List<CachedPlayer?>> getAllByPlayerId(List<String> playerIdValues) {
    final values = playerIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'playerId', values);
  }

  List<CachedPlayer?> getAllByPlayerIdSync(List<String> playerIdValues) {
    final values = playerIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'playerId', values);
  }

  Future<int> deleteAllByPlayerId(List<String> playerIdValues) {
    final values = playerIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'playerId', values);
  }

  int deleteAllByPlayerIdSync(List<String> playerIdValues) {
    final values = playerIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'playerId', values);
  }

  Future<Id> putByPlayerId(CachedPlayer object) {
    return putByIndex(r'playerId', object);
  }

  Id putByPlayerIdSync(CachedPlayer object, {bool saveLinks = true}) {
    return putByIndexSync(r'playerId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByPlayerId(List<CachedPlayer> objects) {
    return putAllByIndex(r'playerId', objects);
  }

  List<Id> putAllByPlayerIdSync(
    List<CachedPlayer> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'playerId', objects, saveLinks: saveLinks);
  }
}

extension CachedPlayerQueryWhereSort
    on QueryBuilder<CachedPlayer, CachedPlayer, QWhere> {
  QueryBuilder<CachedPlayer, CachedPlayer, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CachedPlayerQueryWhere
    on QueryBuilder<CachedPlayer, CachedPlayer, QWhereClause> {
  QueryBuilder<CachedPlayer, CachedPlayer, QAfterWhereClause> isarIdEqualTo(
    Id isarId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: isarId, upper: isarId),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterWhereClause> isarIdNotEqualTo(
    Id isarId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterWhereClause> isarIdGreaterThan(
    Id isarId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterWhereClause> isarIdLessThan(
    Id isarId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterWhereClause> isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterWhereClause> playerIdEqualTo(
    String playerId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'playerId', value: [playerId]),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterWhereClause>
  playerIdNotEqualTo(String playerId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'playerId',
                lower: [],
                upper: [playerId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'playerId',
                lower: [playerId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'playerId',
                lower: [playerId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'playerId',
                lower: [],
                upper: [playerId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CachedPlayerQueryFilter
    on QueryBuilder<CachedPlayer, CachedPlayer, QFilterCondition> {
  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> attackEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'attack', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  attackGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'attack',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  attackLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'attack',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> attackBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'attack',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'avatarUrl'),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'avatarUrl'),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'avatarUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'avatarUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'avatarUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'avatarUrl',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'avatarUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'avatarUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'avatarUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'avatarUrl',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'avatarUrl', value: ''),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  avatarUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'avatarUrl', value: ''),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  cachedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cachedAt', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  cachedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cachedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  cachedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cachedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  cachedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cachedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  defenseEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'defense', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  defenseGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'defense',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  defenseLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'defense',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  defenseBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'defense',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> energyEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'energy', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  energyGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'energy',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  energyLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'energy',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> energyBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'energy',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  energyUpdatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'energyUpdatedAt', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  energyUpdatedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'energyUpdatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  energyUpdatedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'energyUpdatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  energyUpdatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'energyUpdatedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> gemsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'gems', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  gemsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'gems',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> gemsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'gems',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> gemsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'gems',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> goldEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'gold', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  goldGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'gold',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> goldLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'gold',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> goldBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'gold',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'guildId'),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'guildId'),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'guildId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'guildId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'guildId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'guildId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'guildId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'guildId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'guildId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'guildId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'guildId', value: ''),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  guildIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'guildId', value: ''),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> hpEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hp', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> hpGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'hp',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> hpLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'hp',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> hpBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'hp',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> isarIdEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isarId', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  isarIdGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  isarIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> levelEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'level', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  levelGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'level',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> levelLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'level',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> levelBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'level',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'playerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'playerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'playerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'playerId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'playerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'playerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'playerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'playerId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'playerId', value: ''),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  playerIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'playerId', value: ''),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  pvpRatingEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pvpRating', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  pvpRatingGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'pvpRating',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  pvpRatingLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'pvpRating',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  pvpRatingBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'pvpRating',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> rollsEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rolls', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  rollsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'rolls',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> rollsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'rolls',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> rollsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rolls',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  rollsUpdatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rollsUpdatedAt', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  rollsUpdatedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'rollsUpdatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  rollsUpdatedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'rollsUpdatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  rollsUpdatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rollsUpdatedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> speedEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'speed', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  speedGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'speed',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> speedLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'speed',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> speedBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'speed',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  totalRollsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'totalRolls', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  totalRollsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'totalRolls',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  totalRollsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'totalRolls',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  totalRollsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'totalRolls',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'username',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'username',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'username',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'username',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'username',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'username',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'username',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'username',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'username', value: ''),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition>
  usernameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'username', value: ''),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> xpEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'xp', value: value),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> xpGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'xp',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> xpLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'xp',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterFilterCondition> xpBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'xp',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension CachedPlayerQueryObject
    on QueryBuilder<CachedPlayer, CachedPlayer, QFilterCondition> {}

extension CachedPlayerQueryLinks
    on QueryBuilder<CachedPlayer, CachedPlayer, QFilterCondition> {}

extension CachedPlayerQuerySortBy
    on QueryBuilder<CachedPlayer, CachedPlayer, QSortBy> {
  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByAttack() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attack', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByAttackDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attack', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByAvatarUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avatarUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByAvatarUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avatarUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByCachedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByCachedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByDefense() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defense', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByDefenseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defense', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByEnergy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'energy', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByEnergyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'energy', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  sortByEnergyUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'energyUpdatedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  sortByEnergyUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'energyUpdatedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByGems() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gems', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByGemsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gems', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByGold() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gold', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByGoldDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gold', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByGuildId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'guildId', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByGuildIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'guildId', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByHp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hp', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByHpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hp', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'level', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'level', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByPlayerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerId', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByPlayerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerId', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByPvpRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pvpRating', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByPvpRatingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pvpRating', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByRolls() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rolls', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByRollsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rolls', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  sortByRollsUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rollsUpdatedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  sortByRollsUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rollsUpdatedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortBySpeed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'speed', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortBySpeedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'speed', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByTotalRolls() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalRolls', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  sortByTotalRollsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalRolls', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByUsername() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'username', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByUsernameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'username', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> sortByXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.desc);
    });
  }
}

extension CachedPlayerQuerySortThenBy
    on QueryBuilder<CachedPlayer, CachedPlayer, QSortThenBy> {
  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByAttack() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attack', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByAttackDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attack', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByAvatarUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avatarUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByAvatarUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avatarUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByCachedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByCachedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByDefense() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defense', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByDefenseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defense', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByEnergy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'energy', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByEnergyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'energy', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  thenByEnergyUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'energyUpdatedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  thenByEnergyUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'energyUpdatedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByGems() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gems', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByGemsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gems', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByGold() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gold', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByGoldDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gold', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByGuildId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'guildId', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByGuildIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'guildId', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByHp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hp', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByHpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hp', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'level', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'level', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByPlayerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerId', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByPlayerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerId', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByPvpRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pvpRating', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByPvpRatingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pvpRating', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByRolls() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rolls', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByRollsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rolls', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  thenByRollsUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rollsUpdatedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  thenByRollsUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rollsUpdatedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenBySpeed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'speed', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenBySpeedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'speed', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByTotalRolls() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalRolls', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy>
  thenByTotalRollsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalRolls', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByUsername() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'username', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByUsernameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'username', Sort.desc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.asc);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QAfterSortBy> thenByXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.desc);
    });
  }
}

extension CachedPlayerQueryWhereDistinct
    on QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> {
  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByAttack() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'attack');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByAvatarUrl({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'avatarUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByCachedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cachedAt');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByDefense() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'defense');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByEnergy() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'energy');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct>
  distinctByEnergyUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'energyUpdatedAt');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByGems() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'gems');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByGold() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'gold');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByGuildId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'guildId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByHp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hp');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'level');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByPlayerId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playerId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByPvpRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pvpRating');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByRolls() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rolls');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct>
  distinctByRollsUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rollsUpdatedAt');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctBySpeed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'speed');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByTotalRolls() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalRolls');
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByUsername({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'username', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedPlayer, CachedPlayer, QDistinct> distinctByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'xp');
    });
  }
}

extension CachedPlayerQueryProperty
    on QueryBuilder<CachedPlayer, CachedPlayer, QQueryProperty> {
  QueryBuilder<CachedPlayer, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> attackProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'attack');
    });
  }

  QueryBuilder<CachedPlayer, String?, QQueryOperations> avatarUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'avatarUrl');
    });
  }

  QueryBuilder<CachedPlayer, DateTime, QQueryOperations> cachedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cachedAt');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> defenseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'defense');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> energyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'energy');
    });
  }

  QueryBuilder<CachedPlayer, DateTime, QQueryOperations>
  energyUpdatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'energyUpdatedAt');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> gemsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'gems');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> goldProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'gold');
    });
  }

  QueryBuilder<CachedPlayer, String?, QQueryOperations> guildIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'guildId');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> hpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hp');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> levelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'level');
    });
  }

  QueryBuilder<CachedPlayer, String, QQueryOperations> playerIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerId');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> pvpRatingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pvpRating');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> rollsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rolls');
    });
  }

  QueryBuilder<CachedPlayer, DateTime, QQueryOperations>
  rollsUpdatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rollsUpdatedAt');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> speedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'speed');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> totalRollsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalRolls');
    });
  }

  QueryBuilder<CachedPlayer, String, QQueryOperations> usernameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'username');
    });
  }

  QueryBuilder<CachedPlayer, int, QQueryOperations> xpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'xp');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedInventoryEntryCollection on Isar {
  IsarCollection<CachedInventoryEntry> get cachedInventoryEntrys =>
      this.collection();
}

const CachedInventoryEntrySchema = CollectionSchema(
  name: r'CachedInventoryEntry',
  id: -6650743871210893683,
  properties: {
    r'isEquipped': PropertySchema(
      id: 0,
      name: r'isEquipped',
      type: IsarType.bool,
    ),
    r'itemId': PropertySchema(id: 1, name: r'itemId', type: IsarType.string),
    r'key': PropertySchema(id: 2, name: r'key', type: IsarType.string),
    r'ownerId': PropertySchema(id: 3, name: r'ownerId', type: IsarType.string),
    r'quantity': PropertySchema(id: 4, name: r'quantity', type: IsarType.long),
  },

  estimateSize: _cachedInventoryEntryEstimateSize,
  serialize: _cachedInventoryEntrySerialize,
  deserialize: _cachedInventoryEntryDeserialize,
  deserializeProp: _cachedInventoryEntryDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'key': IndexSchema(
      id: -4906094122524121629,
      name: r'key',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'key',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cachedInventoryEntryGetId,
  getLinks: _cachedInventoryEntryGetLinks,
  attach: _cachedInventoryEntryAttach,
  version: '3.3.2',
);

int _cachedInventoryEntryEstimateSize(
  CachedInventoryEntry object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.itemId.length * 3;
  bytesCount += 3 + object.key.length * 3;
  bytesCount += 3 + object.ownerId.length * 3;
  return bytesCount;
}

void _cachedInventoryEntrySerialize(
  CachedInventoryEntry object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.isEquipped);
  writer.writeString(offsets[1], object.itemId);
  writer.writeString(offsets[2], object.key);
  writer.writeString(offsets[3], object.ownerId);
  writer.writeLong(offsets[4], object.quantity);
}

CachedInventoryEntry _cachedInventoryEntryDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedInventoryEntry();
  object.isEquipped = reader.readBool(offsets[0]);
  object.isarId = id;
  object.itemId = reader.readString(offsets[1]);
  object.key = reader.readString(offsets[2]);
  object.ownerId = reader.readString(offsets[3]);
  object.quantity = reader.readLong(offsets[4]);
  return object;
}

P _cachedInventoryEntryDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cachedInventoryEntryGetId(CachedInventoryEntry object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _cachedInventoryEntryGetLinks(
  CachedInventoryEntry object,
) {
  return [];
}

void _cachedInventoryEntryAttach(
  IsarCollection<dynamic> col,
  Id id,
  CachedInventoryEntry object,
) {
  object.isarId = id;
}

extension CachedInventoryEntryByIndex on IsarCollection<CachedInventoryEntry> {
  Future<CachedInventoryEntry?> getByKey(String key) {
    return getByIndex(r'key', [key]);
  }

  CachedInventoryEntry? getByKeySync(String key) {
    return getByIndexSync(r'key', [key]);
  }

  Future<bool> deleteByKey(String key) {
    return deleteByIndex(r'key', [key]);
  }

  bool deleteByKeySync(String key) {
    return deleteByIndexSync(r'key', [key]);
  }

  Future<List<CachedInventoryEntry?>> getAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndex(r'key', values);
  }

  List<CachedInventoryEntry?> getAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'key', values);
  }

  Future<int> deleteAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'key', values);
  }

  int deleteAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'key', values);
  }

  Future<Id> putByKey(CachedInventoryEntry object) {
    return putByIndex(r'key', object);
  }

  Id putByKeySync(CachedInventoryEntry object, {bool saveLinks = true}) {
    return putByIndexSync(r'key', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByKey(List<CachedInventoryEntry> objects) {
    return putAllByIndex(r'key', objects);
  }

  List<Id> putAllByKeySync(
    List<CachedInventoryEntry> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'key', objects, saveLinks: saveLinks);
  }
}

extension CachedInventoryEntryQueryWhereSort
    on QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QWhere> {
  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterWhere>
  anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CachedInventoryEntryQueryWhere
    on QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QWhereClause> {
  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterWhereClause>
  isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: isarId, upper: isarId),
      );
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterWhereClause>
  isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterWhereClause>
  isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterWhereClause>
  isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterWhereClause>
  isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterWhereClause>
  keyEqualTo(String key) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'key', value: [key]),
      );
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterWhereClause>
  keyNotEqualTo(String key) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [],
                upper: [key],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [key],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [key],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [],
                upper: [key],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CachedInventoryEntryQueryFilter
    on
        QueryBuilder<
          CachedInventoryEntry,
          CachedInventoryEntry,
          QFilterCondition
        > {
  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  isEquippedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isEquipped', value: value),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isarId', value: value),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  isarIdGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  isarIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'itemId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'itemId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'itemId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  itemIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'itemId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyLessThan(String value, {bool include = false, bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'key',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'key',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'key', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  keyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'key', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ownerId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ownerId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ownerId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  ownerIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ownerId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  quantityEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'quantity', value: value),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  quantityGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'quantity',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  quantityLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'quantity',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedInventoryEntry,
    CachedInventoryEntry,
    QAfterFilterCondition
  >
  quantityBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'quantity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension CachedInventoryEntryQueryObject
    on
        QueryBuilder<
          CachedInventoryEntry,
          CachedInventoryEntry,
          QFilterCondition
        > {}

extension CachedInventoryEntryQueryLinks
    on
        QueryBuilder<
          CachedInventoryEntry,
          CachedInventoryEntry,
          QFilterCondition
        > {}

extension CachedInventoryEntryQuerySortBy
    on QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QSortBy> {
  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByIsEquipped() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEquipped', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByIsEquippedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEquipped', Sort.desc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByItemId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemId', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByItemIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemId', Sort.desc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByOwnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByOwnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.desc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByQuantity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantity', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  sortByQuantityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantity', Sort.desc);
    });
  }
}

extension CachedInventoryEntryQuerySortThenBy
    on QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QSortThenBy> {
  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByIsEquipped() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEquipped', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByIsEquippedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEquipped', Sort.desc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByItemId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemId', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByItemIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemId', Sort.desc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByOwnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByOwnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.desc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByQuantity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantity', Sort.asc);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QAfterSortBy>
  thenByQuantityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantity', Sort.desc);
    });
  }
}

extension CachedInventoryEntryQueryWhereDistinct
    on QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QDistinct> {
  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QDistinct>
  distinctByIsEquipped() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isEquipped');
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QDistinct>
  distinctByItemId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'itemId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QDistinct>
  distinctByKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'key', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QDistinct>
  distinctByOwnerId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownerId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedInventoryEntry, CachedInventoryEntry, QDistinct>
  distinctByQuantity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'quantity');
    });
  }
}

extension CachedInventoryEntryQueryProperty
    on
        QueryBuilder<
          CachedInventoryEntry,
          CachedInventoryEntry,
          QQueryProperty
        > {
  QueryBuilder<CachedInventoryEntry, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<CachedInventoryEntry, bool, QQueryOperations>
  isEquippedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isEquipped');
    });
  }

  QueryBuilder<CachedInventoryEntry, String, QQueryOperations>
  itemIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'itemId');
    });
  }

  QueryBuilder<CachedInventoryEntry, String, QQueryOperations> keyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'key');
    });
  }

  QueryBuilder<CachedInventoryEntry, String, QQueryOperations>
  ownerIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownerId');
    });
  }

  QueryBuilder<CachedInventoryEntry, int, QQueryOperations> quantityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'quantity');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPendingActionCollection on Isar {
  IsarCollection<PendingAction> get pendingActions => this.collection();
}

const PendingActionSchema = CollectionSchema(
  name: r'PendingAction',
  id: 4776148611406905690,
  properties: {
    r'actionType': PropertySchema(
      id: 0,
      name: r'actionType',
      type: IsarType.string,
    ),
    r'attempts': PropertySchema(id: 1, name: r'attempts', type: IsarType.long),
    r'payload': PropertySchema(id: 2, name: r'payload', type: IsarType.string),
    r'queuedAt': PropertySchema(
      id: 3,
      name: r'queuedAt',
      type: IsarType.dateTime,
    ),
  },

  estimateSize: _pendingActionEstimateSize,
  serialize: _pendingActionSerialize,
  deserialize: _pendingActionDeserialize,
  deserializeProp: _pendingActionDeserializeProp,
  idName: r'isarId',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _pendingActionGetId,
  getLinks: _pendingActionGetLinks,
  attach: _pendingActionAttach,
  version: '3.3.2',
);

int _pendingActionEstimateSize(
  PendingAction object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.actionType.length * 3;
  bytesCount += 3 + object.payload.length * 3;
  return bytesCount;
}

void _pendingActionSerialize(
  PendingAction object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.actionType);
  writer.writeLong(offsets[1], object.attempts);
  writer.writeString(offsets[2], object.payload);
  writer.writeDateTime(offsets[3], object.queuedAt);
}

PendingAction _pendingActionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PendingAction();
  object.actionType = reader.readString(offsets[0]);
  object.attempts = reader.readLong(offsets[1]);
  object.isarId = id;
  object.payload = reader.readString(offsets[2]);
  object.queuedAt = reader.readDateTime(offsets[3]);
  return object;
}

P _pendingActionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _pendingActionGetId(PendingAction object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _pendingActionGetLinks(PendingAction object) {
  return [];
}

void _pendingActionAttach(
  IsarCollection<dynamic> col,
  Id id,
  PendingAction object,
) {
  object.isarId = id;
}

extension PendingActionQueryWhereSort
    on QueryBuilder<PendingAction, PendingAction, QWhere> {
  QueryBuilder<PendingAction, PendingAction, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PendingActionQueryWhere
    on QueryBuilder<PendingAction, PendingAction, QWhereClause> {
  QueryBuilder<PendingAction, PendingAction, QAfterWhereClause> isarIdEqualTo(
    Id isarId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: isarId, upper: isarId),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterWhereClause>
  isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterWhereClause>
  isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterWhereClause> isarIdLessThan(
    Id isarId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterWhereClause> isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension PendingActionQueryFilter
    on QueryBuilder<PendingAction, PendingAction, QFilterCondition> {
  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'actionType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'actionType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'actionType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'actionType',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'actionType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'actionType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'actionType',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'actionType',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'actionType', value: ''),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  actionTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'actionType', value: ''),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  attemptsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'attempts', value: value),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  attemptsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'attempts',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  attemptsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'attempts',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  attemptsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'attempts',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isarId', value: value),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  isarIdGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  isarIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'payload',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'payload',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'payload',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'payload', value: ''),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  payloadIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'payload', value: ''),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  queuedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'queuedAt', value: value),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  queuedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'queuedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  queuedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'queuedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterFilterCondition>
  queuedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'queuedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension PendingActionQueryObject
    on QueryBuilder<PendingAction, PendingAction, QFilterCondition> {}

extension PendingActionQueryLinks
    on QueryBuilder<PendingAction, PendingAction, QFilterCondition> {}

extension PendingActionQuerySortBy
    on QueryBuilder<PendingAction, PendingAction, QSortBy> {
  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> sortByActionType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actionType', Sort.asc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy>
  sortByActionTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actionType', Sort.desc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> sortByAttempts() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attempts', Sort.asc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy>
  sortByAttemptsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attempts', Sort.desc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> sortByPayload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payload', Sort.asc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> sortByPayloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payload', Sort.desc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> sortByQueuedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'queuedAt', Sort.asc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy>
  sortByQueuedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'queuedAt', Sort.desc);
    });
  }
}

extension PendingActionQuerySortThenBy
    on QueryBuilder<PendingAction, PendingAction, QSortThenBy> {
  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> thenByActionType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actionType', Sort.asc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy>
  thenByActionTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'actionType', Sort.desc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> thenByAttempts() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attempts', Sort.asc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy>
  thenByAttemptsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attempts', Sort.desc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> thenByPayload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payload', Sort.asc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> thenByPayloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payload', Sort.desc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy> thenByQueuedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'queuedAt', Sort.asc);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QAfterSortBy>
  thenByQueuedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'queuedAt', Sort.desc);
    });
  }
}

extension PendingActionQueryWhereDistinct
    on QueryBuilder<PendingAction, PendingAction, QDistinct> {
  QueryBuilder<PendingAction, PendingAction, QDistinct> distinctByActionType({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'actionType', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QDistinct> distinctByAttempts() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'attempts');
    });
  }

  QueryBuilder<PendingAction, PendingAction, QDistinct> distinctByPayload({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'payload', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PendingAction, PendingAction, QDistinct> distinctByQueuedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'queuedAt');
    });
  }
}

extension PendingActionQueryProperty
    on QueryBuilder<PendingAction, PendingAction, QQueryProperty> {
  QueryBuilder<PendingAction, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<PendingAction, String, QQueryOperations> actionTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'actionType');
    });
  }

  QueryBuilder<PendingAction, int, QQueryOperations> attemptsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'attempts');
    });
  }

  QueryBuilder<PendingAction, String, QQueryOperations> payloadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'payload');
    });
  }

  QueryBuilder<PendingAction, DateTime, QQueryOperations> queuedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'queuedAt');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedActivitySessionCollection on Isar {
  IsarCollection<CachedActivitySession> get cachedActivitySessions =>
      this.collection();
}

const CachedActivitySessionSchema = CollectionSchema(
  name: r'CachedActivitySession',
  id: -889796104359989975,
  properties: {
    r'claimed': PropertySchema(id: 0, name: r'claimed', type: IsarType.bool),
    r'endsAt': PropertySchema(id: 1, name: r'endsAt', type: IsarType.dateTime),
    r'ownerId': PropertySchema(id: 2, name: r'ownerId', type: IsarType.string),
    r'sessionId': PropertySchema(
      id: 3,
      name: r'sessionId',
      type: IsarType.string,
    ),
    r'startedAt': PropertySchema(
      id: 4,
      name: r'startedAt',
      type: IsarType.dateTime,
    ),
    r'type': PropertySchema(
      id: 5,
      name: r'type',
      type: IsarType.byte,
      enumMap: _CachedActivitySessiontypeEnumValueMap,
    ),
  },

  estimateSize: _cachedActivitySessionEstimateSize,
  serialize: _cachedActivitySessionSerialize,
  deserialize: _cachedActivitySessionDeserialize,
  deserializeProp: _cachedActivitySessionDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'sessionId': IndexSchema(
      id: 6949518585047923839,
      name: r'sessionId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'sessionId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cachedActivitySessionGetId,
  getLinks: _cachedActivitySessionGetLinks,
  attach: _cachedActivitySessionAttach,
  version: '3.3.2',
);

int _cachedActivitySessionEstimateSize(
  CachedActivitySession object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.ownerId.length * 3;
  bytesCount += 3 + object.sessionId.length * 3;
  return bytesCount;
}

void _cachedActivitySessionSerialize(
  CachedActivitySession object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.claimed);
  writer.writeDateTime(offsets[1], object.endsAt);
  writer.writeString(offsets[2], object.ownerId);
  writer.writeString(offsets[3], object.sessionId);
  writer.writeDateTime(offsets[4], object.startedAt);
  writer.writeByte(offsets[5], object.type.index);
}

CachedActivitySession _cachedActivitySessionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedActivitySession();
  object.claimed = reader.readBool(offsets[0]);
  object.endsAt = reader.readDateTime(offsets[1]);
  object.isarId = id;
  object.ownerId = reader.readString(offsets[2]);
  object.sessionId = reader.readString(offsets[3]);
  object.startedAt = reader.readDateTime(offsets[4]);
  object.type =
      _CachedActivitySessiontypeValueEnumMap[reader.readByteOrNull(
        offsets[5],
      )] ??
      ActivityTypeStore.fishing;
  return object;
}

P _cachedActivitySessionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    case 5:
      return (_CachedActivitySessiontypeValueEnumMap[reader.readByteOrNull(
                offset,
              )] ??
              ActivityTypeStore.fishing)
          as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _CachedActivitySessiontypeEnumValueMap = {
  'fishing': 0,
  'farming': 1,
  'hunting': 2,
};
const _CachedActivitySessiontypeValueEnumMap = {
  0: ActivityTypeStore.fishing,
  1: ActivityTypeStore.farming,
  2: ActivityTypeStore.hunting,
};

Id _cachedActivitySessionGetId(CachedActivitySession object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _cachedActivitySessionGetLinks(
  CachedActivitySession object,
) {
  return [];
}

void _cachedActivitySessionAttach(
  IsarCollection<dynamic> col,
  Id id,
  CachedActivitySession object,
) {
  object.isarId = id;
}

extension CachedActivitySessionByIndex
    on IsarCollection<CachedActivitySession> {
  Future<CachedActivitySession?> getBySessionId(String sessionId) {
    return getByIndex(r'sessionId', [sessionId]);
  }

  CachedActivitySession? getBySessionIdSync(String sessionId) {
    return getByIndexSync(r'sessionId', [sessionId]);
  }

  Future<bool> deleteBySessionId(String sessionId) {
    return deleteByIndex(r'sessionId', [sessionId]);
  }

  bool deleteBySessionIdSync(String sessionId) {
    return deleteByIndexSync(r'sessionId', [sessionId]);
  }

  Future<List<CachedActivitySession?>> getAllBySessionId(
    List<String> sessionIdValues,
  ) {
    final values = sessionIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'sessionId', values);
  }

  List<CachedActivitySession?> getAllBySessionIdSync(
    List<String> sessionIdValues,
  ) {
    final values = sessionIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'sessionId', values);
  }

  Future<int> deleteAllBySessionId(List<String> sessionIdValues) {
    final values = sessionIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'sessionId', values);
  }

  int deleteAllBySessionIdSync(List<String> sessionIdValues) {
    final values = sessionIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'sessionId', values);
  }

  Future<Id> putBySessionId(CachedActivitySession object) {
    return putByIndex(r'sessionId', object);
  }

  Id putBySessionIdSync(CachedActivitySession object, {bool saveLinks = true}) {
    return putByIndexSync(r'sessionId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllBySessionId(List<CachedActivitySession> objects) {
    return putAllByIndex(r'sessionId', objects);
  }

  List<Id> putAllBySessionIdSync(
    List<CachedActivitySession> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'sessionId', objects, saveLinks: saveLinks);
  }
}

extension CachedActivitySessionQueryWhereSort
    on QueryBuilder<CachedActivitySession, CachedActivitySession, QWhere> {
  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterWhere>
  anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CachedActivitySessionQueryWhere
    on
        QueryBuilder<
          CachedActivitySession,
          CachedActivitySession,
          QWhereClause
        > {
  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterWhereClause>
  isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: isarId, upper: isarId),
      );
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterWhereClause>
  isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterWhereClause>
  isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterWhereClause>
  isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterWhereClause>
  isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterWhereClause>
  sessionIdEqualTo(String sessionId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'sessionId', value: [sessionId]),
      );
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterWhereClause>
  sessionIdNotEqualTo(String sessionId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'sessionId',
                lower: [],
                upper: [sessionId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'sessionId',
                lower: [sessionId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'sessionId',
                lower: [sessionId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'sessionId',
                lower: [],
                upper: [sessionId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CachedActivitySessionQueryFilter
    on
        QueryBuilder<
          CachedActivitySession,
          CachedActivitySession,
          QFilterCondition
        > {
  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  claimedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'claimed', value: value),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  endsAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'endsAt', value: value),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  endsAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'endsAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  endsAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'endsAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  endsAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'endsAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isarId', value: value),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  isarIdGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  isarIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ownerId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ownerId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ownerId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  ownerIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ownerId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'sessionId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'sessionId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'sessionId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sessionId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'sessionId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'sessionId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'sessionId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'sessionId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sessionId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  sessionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'sessionId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  startedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'startedAt', value: value),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  startedAtGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'startedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  startedAtLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'startedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  startedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'startedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  typeEqualTo(ActivityTypeStore value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'type', value: value),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  typeGreaterThan(ActivityTypeStore value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'type',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  typeLessThan(ActivityTypeStore value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'type',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedActivitySession,
    CachedActivitySession,
    QAfterFilterCondition
  >
  typeBetween(
    ActivityTypeStore lower,
    ActivityTypeStore upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'type',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension CachedActivitySessionQueryObject
    on
        QueryBuilder<
          CachedActivitySession,
          CachedActivitySession,
          QFilterCondition
        > {}

extension CachedActivitySessionQueryLinks
    on
        QueryBuilder<
          CachedActivitySession,
          CachedActivitySession,
          QFilterCondition
        > {}

extension CachedActivitySessionQuerySortBy
    on QueryBuilder<CachedActivitySession, CachedActivitySession, QSortBy> {
  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByClaimed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'claimed', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByClaimedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'claimed', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByEndsAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endsAt', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByEndsAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endsAt', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByOwnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByOwnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByStartedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByStartedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  sortByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension CachedActivitySessionQuerySortThenBy
    on QueryBuilder<CachedActivitySession, CachedActivitySession, QSortThenBy> {
  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByClaimed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'claimed', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByClaimedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'claimed', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByEndsAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endsAt', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByEndsAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endsAt', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByOwnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByOwnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByStartedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAt', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByStartedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAt', Sort.desc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QAfterSortBy>
  thenByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension CachedActivitySessionQueryWhereDistinct
    on QueryBuilder<CachedActivitySession, CachedActivitySession, QDistinct> {
  QueryBuilder<CachedActivitySession, CachedActivitySession, QDistinct>
  distinctByClaimed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'claimed');
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QDistinct>
  distinctByEndsAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'endsAt');
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QDistinct>
  distinctByOwnerId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownerId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QDistinct>
  distinctBySessionId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sessionId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QDistinct>
  distinctByStartedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startedAt');
    });
  }

  QueryBuilder<CachedActivitySession, CachedActivitySession, QDistinct>
  distinctByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'type');
    });
  }
}

extension CachedActivitySessionQueryProperty
    on
        QueryBuilder<
          CachedActivitySession,
          CachedActivitySession,
          QQueryProperty
        > {
  QueryBuilder<CachedActivitySession, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<CachedActivitySession, bool, QQueryOperations>
  claimedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'claimed');
    });
  }

  QueryBuilder<CachedActivitySession, DateTime, QQueryOperations>
  endsAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'endsAt');
    });
  }

  QueryBuilder<CachedActivitySession, String, QQueryOperations>
  ownerIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownerId');
    });
  }

  QueryBuilder<CachedActivitySession, String, QQueryOperations>
  sessionIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sessionId');
    });
  }

  QueryBuilder<CachedActivitySession, DateTime, QQueryOperations>
  startedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startedAt');
    });
  }

  QueryBuilder<CachedActivitySession, ActivityTypeStore, QQueryOperations>
  typeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'type');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedProfessionCollection on Isar {
  IsarCollection<CachedProfession> get cachedProfessions => this.collection();
}

const CachedProfessionSchema = CollectionSchema(
  name: r'CachedProfession',
  id: 9196434345001847887,
  properties: {
    r'key': PropertySchema(id: 0, name: r'key', type: IsarType.string),
    r'kind': PropertySchema(id: 1, name: r'kind', type: IsarType.string),
    r'ownerId': PropertySchema(id: 2, name: r'ownerId', type: IsarType.string),
    r'xp': PropertySchema(id: 3, name: r'xp', type: IsarType.long),
  },

  estimateSize: _cachedProfessionEstimateSize,
  serialize: _cachedProfessionSerialize,
  deserialize: _cachedProfessionDeserialize,
  deserializeProp: _cachedProfessionDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'key': IndexSchema(
      id: -4906094122524121629,
      name: r'key',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'key',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cachedProfessionGetId,
  getLinks: _cachedProfessionGetLinks,
  attach: _cachedProfessionAttach,
  version: '3.3.2',
);

int _cachedProfessionEstimateSize(
  CachedProfession object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.key.length * 3;
  bytesCount += 3 + object.kind.length * 3;
  bytesCount += 3 + object.ownerId.length * 3;
  return bytesCount;
}

void _cachedProfessionSerialize(
  CachedProfession object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.key);
  writer.writeString(offsets[1], object.kind);
  writer.writeString(offsets[2], object.ownerId);
  writer.writeLong(offsets[3], object.xp);
}

CachedProfession _cachedProfessionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedProfession();
  object.isarId = id;
  object.key = reader.readString(offsets[0]);
  object.kind = reader.readString(offsets[1]);
  object.ownerId = reader.readString(offsets[2]);
  object.xp = reader.readLong(offsets[3]);
  return object;
}

P _cachedProfessionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cachedProfessionGetId(CachedProfession object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _cachedProfessionGetLinks(CachedProfession object) {
  return [];
}

void _cachedProfessionAttach(
  IsarCollection<dynamic> col,
  Id id,
  CachedProfession object,
) {
  object.isarId = id;
}

extension CachedProfessionByIndex on IsarCollection<CachedProfession> {
  Future<CachedProfession?> getByKey(String key) {
    return getByIndex(r'key', [key]);
  }

  CachedProfession? getByKeySync(String key) {
    return getByIndexSync(r'key', [key]);
  }

  Future<bool> deleteByKey(String key) {
    return deleteByIndex(r'key', [key]);
  }

  bool deleteByKeySync(String key) {
    return deleteByIndexSync(r'key', [key]);
  }

  Future<List<CachedProfession?>> getAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndex(r'key', values);
  }

  List<CachedProfession?> getAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'key', values);
  }

  Future<int> deleteAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'key', values);
  }

  int deleteAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'key', values);
  }

  Future<Id> putByKey(CachedProfession object) {
    return putByIndex(r'key', object);
  }

  Id putByKeySync(CachedProfession object, {bool saveLinks = true}) {
    return putByIndexSync(r'key', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByKey(List<CachedProfession> objects) {
    return putAllByIndex(r'key', objects);
  }

  List<Id> putAllByKeySync(
    List<CachedProfession> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'key', objects, saveLinks: saveLinks);
  }
}

extension CachedProfessionQueryWhereSort
    on QueryBuilder<CachedProfession, CachedProfession, QWhere> {
  QueryBuilder<CachedProfession, CachedProfession, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CachedProfessionQueryWhere
    on QueryBuilder<CachedProfession, CachedProfession, QWhereClause> {
  QueryBuilder<CachedProfession, CachedProfession, QAfterWhereClause>
  isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: isarId, upper: isarId),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterWhereClause>
  isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterWhereClause>
  isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterWhereClause>
  isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterWhereClause>
  isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterWhereClause>
  keyEqualTo(String key) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'key', value: [key]),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterWhereClause>
  keyNotEqualTo(String key) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [],
                upper: [key],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [key],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [key],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [],
                upper: [key],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CachedProfessionQueryFilter
    on QueryBuilder<CachedProfession, CachedProfession, QFilterCondition> {
  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isarId', value: value),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  isarIdGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  isarIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyLessThan(String value, {bool include = false, bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'key',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'key',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'key', value: ''),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  keyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'key', value: ''),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'kind',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'kind',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'kind',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'kind', value: ''),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  kindIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'kind', value: ''),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ownerId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ownerId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ownerId', value: ''),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  ownerIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ownerId', value: ''),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  xpEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'xp', value: value),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  xpGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'xp',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  xpLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'xp',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterFilterCondition>
  xpBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'xp',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension CachedProfessionQueryObject
    on QueryBuilder<CachedProfession, CachedProfession, QFilterCondition> {}

extension CachedProfessionQueryLinks
    on QueryBuilder<CachedProfession, CachedProfession, QFilterCondition> {}

extension CachedProfessionQuerySortBy
    on QueryBuilder<CachedProfession, CachedProfession, QSortBy> {
  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy> sortByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  sortByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy> sortByKind() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.asc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  sortByKindDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.desc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  sortByOwnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.asc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  sortByOwnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.desc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy> sortByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.asc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  sortByXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.desc);
    });
  }
}

extension CachedProfessionQuerySortThenBy
    on QueryBuilder<CachedProfession, CachedProfession, QSortThenBy> {
  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy> thenByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  thenByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy> thenByKind() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.asc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  thenByKindDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.desc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  thenByOwnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.asc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  thenByOwnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.desc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy> thenByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.asc);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QAfterSortBy>
  thenByXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.desc);
    });
  }
}

extension CachedProfessionQueryWhereDistinct
    on QueryBuilder<CachedProfession, CachedProfession, QDistinct> {
  QueryBuilder<CachedProfession, CachedProfession, QDistinct> distinctByKey({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'key', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QDistinct> distinctByKind({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'kind', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QDistinct>
  distinctByOwnerId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownerId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedProfession, CachedProfession, QDistinct> distinctByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'xp');
    });
  }
}

extension CachedProfessionQueryProperty
    on QueryBuilder<CachedProfession, CachedProfession, QQueryProperty> {
  QueryBuilder<CachedProfession, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<CachedProfession, String, QQueryOperations> keyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'key');
    });
  }

  QueryBuilder<CachedProfession, String, QQueryOperations> kindProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'kind');
    });
  }

  QueryBuilder<CachedProfession, String, QQueryOperations> ownerIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownerId');
    });
  }

  QueryBuilder<CachedProfession, int, QQueryOperations> xpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'xp');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedObjectiveCollection on Isar {
  IsarCollection<CachedObjective> get cachedObjectives => this.collection();
}

const CachedObjectiveSchema = CollectionSchema(
  name: r'CachedObjective',
  id: -5271546002325826675,
  properties: {
    r'claimed': PropertySchema(id: 0, name: r'claimed', type: IsarType.bool),
    r'key': PropertySchema(id: 1, name: r'key', type: IsarType.string),
    r'objectiveId': PropertySchema(
      id: 2,
      name: r'objectiveId',
      type: IsarType.string,
    ),
    r'ownerId': PropertySchema(id: 3, name: r'ownerId', type: IsarType.string),
    r'periodStart': PropertySchema(
      id: 4,
      name: r'periodStart',
      type: IsarType.dateTime,
    ),
    r'progress': PropertySchema(id: 5, name: r'progress', type: IsarType.long),
  },

  estimateSize: _cachedObjectiveEstimateSize,
  serialize: _cachedObjectiveSerialize,
  deserialize: _cachedObjectiveDeserialize,
  deserializeProp: _cachedObjectiveDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'key': IndexSchema(
      id: -4906094122524121629,
      name: r'key',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'key',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cachedObjectiveGetId,
  getLinks: _cachedObjectiveGetLinks,
  attach: _cachedObjectiveAttach,
  version: '3.3.2',
);

int _cachedObjectiveEstimateSize(
  CachedObjective object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.key.length * 3;
  bytesCount += 3 + object.objectiveId.length * 3;
  bytesCount += 3 + object.ownerId.length * 3;
  return bytesCount;
}

void _cachedObjectiveSerialize(
  CachedObjective object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.claimed);
  writer.writeString(offsets[1], object.key);
  writer.writeString(offsets[2], object.objectiveId);
  writer.writeString(offsets[3], object.ownerId);
  writer.writeDateTime(offsets[4], object.periodStart);
  writer.writeLong(offsets[5], object.progress);
}

CachedObjective _cachedObjectiveDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedObjective();
  object.claimed = reader.readBool(offsets[0]);
  object.isarId = id;
  object.key = reader.readString(offsets[1]);
  object.objectiveId = reader.readString(offsets[2]);
  object.ownerId = reader.readString(offsets[3]);
  object.periodStart = reader.readDateTimeOrNull(offsets[4]);
  object.progress = reader.readLong(offsets[5]);
  return object;
}

P _cachedObjectiveDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cachedObjectiveGetId(CachedObjective object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _cachedObjectiveGetLinks(CachedObjective object) {
  return [];
}

void _cachedObjectiveAttach(
  IsarCollection<dynamic> col,
  Id id,
  CachedObjective object,
) {
  object.isarId = id;
}

extension CachedObjectiveByIndex on IsarCollection<CachedObjective> {
  Future<CachedObjective?> getByKey(String key) {
    return getByIndex(r'key', [key]);
  }

  CachedObjective? getByKeySync(String key) {
    return getByIndexSync(r'key', [key]);
  }

  Future<bool> deleteByKey(String key) {
    return deleteByIndex(r'key', [key]);
  }

  bool deleteByKeySync(String key) {
    return deleteByIndexSync(r'key', [key]);
  }

  Future<List<CachedObjective?>> getAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndex(r'key', values);
  }

  List<CachedObjective?> getAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'key', values);
  }

  Future<int> deleteAllByKey(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'key', values);
  }

  int deleteAllByKeySync(List<String> keyValues) {
    final values = keyValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'key', values);
  }

  Future<Id> putByKey(CachedObjective object) {
    return putByIndex(r'key', object);
  }

  Id putByKeySync(CachedObjective object, {bool saveLinks = true}) {
    return putByIndexSync(r'key', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByKey(List<CachedObjective> objects) {
    return putAllByIndex(r'key', objects);
  }

  List<Id> putAllByKeySync(
    List<CachedObjective> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'key', objects, saveLinks: saveLinks);
  }
}

extension CachedObjectiveQueryWhereSort
    on QueryBuilder<CachedObjective, CachedObjective, QWhere> {
  QueryBuilder<CachedObjective, CachedObjective, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CachedObjectiveQueryWhere
    on QueryBuilder<CachedObjective, CachedObjective, QWhereClause> {
  QueryBuilder<CachedObjective, CachedObjective, QAfterWhereClause>
  isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: isarId, upper: isarId),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterWhereClause>
  isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterWhereClause>
  isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterWhereClause>
  isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterWhereClause>
  isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterWhereClause> keyEqualTo(
    String key,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'key', value: [key]),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterWhereClause>
  keyNotEqualTo(String key) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [],
                upper: [key],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [key],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [key],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'key',
                lower: [],
                upper: [key],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CachedObjectiveQueryFilter
    on QueryBuilder<CachedObjective, CachedObjective, QFilterCondition> {
  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  claimedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'claimed', value: value),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isarId', value: value),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  isarIdGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  isarIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyLessThan(String value, {bool include = false, bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'key',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'key',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'key',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'key', value: ''),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  keyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'key', value: ''),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'objectiveId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'objectiveId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'objectiveId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'objectiveId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'objectiveId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'objectiveId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'objectiveId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'objectiveId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'objectiveId', value: ''),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  objectiveIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'objectiveId', value: ''),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ownerId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ownerId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ownerId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ownerId', value: ''),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  ownerIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ownerId', value: ''),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  periodStartIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'periodStart'),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  periodStartIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'periodStart'),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  periodStartEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'periodStart', value: value),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  periodStartGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'periodStart',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  periodStartLessThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'periodStart',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  periodStartBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'periodStart',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  progressEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'progress', value: value),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  progressGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'progress',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  progressLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'progress',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterFilterCondition>
  progressBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'progress',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension CachedObjectiveQueryObject
    on QueryBuilder<CachedObjective, CachedObjective, QFilterCondition> {}

extension CachedObjectiveQueryLinks
    on QueryBuilder<CachedObjective, CachedObjective, QFilterCondition> {}

extension CachedObjectiveQuerySortBy
    on QueryBuilder<CachedObjective, CachedObjective, QSortBy> {
  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy> sortByClaimed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'claimed', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  sortByClaimedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'claimed', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy> sortByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy> sortByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  sortByObjectiveId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'objectiveId', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  sortByObjectiveIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'objectiveId', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy> sortByOwnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  sortByOwnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  sortByPeriodStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'periodStart', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  sortByPeriodStartDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'periodStart', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  sortByProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progress', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  sortByProgressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progress', Sort.desc);
    });
  }
}

extension CachedObjectiveQuerySortThenBy
    on QueryBuilder<CachedObjective, CachedObjective, QSortThenBy> {
  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy> thenByClaimed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'claimed', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  thenByClaimedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'claimed', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy> thenByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy> thenByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  thenByObjectiveId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'objectiveId', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  thenByObjectiveIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'objectiveId', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy> thenByOwnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  thenByOwnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerId', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  thenByPeriodStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'periodStart', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  thenByPeriodStartDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'periodStart', Sort.desc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  thenByProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progress', Sort.asc);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QAfterSortBy>
  thenByProgressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'progress', Sort.desc);
    });
  }
}

extension CachedObjectiveQueryWhereDistinct
    on QueryBuilder<CachedObjective, CachedObjective, QDistinct> {
  QueryBuilder<CachedObjective, CachedObjective, QDistinct>
  distinctByClaimed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'claimed');
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QDistinct> distinctByKey({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'key', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QDistinct>
  distinctByObjectiveId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'objectiveId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QDistinct> distinctByOwnerId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownerId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QDistinct>
  distinctByPeriodStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'periodStart');
    });
  }

  QueryBuilder<CachedObjective, CachedObjective, QDistinct>
  distinctByProgress() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'progress');
    });
  }
}

extension CachedObjectiveQueryProperty
    on QueryBuilder<CachedObjective, CachedObjective, QQueryProperty> {
  QueryBuilder<CachedObjective, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<CachedObjective, bool, QQueryOperations> claimedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'claimed');
    });
  }

  QueryBuilder<CachedObjective, String, QQueryOperations> keyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'key');
    });
  }

  QueryBuilder<CachedObjective, String, QQueryOperations>
  objectiveIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'objectiveId');
    });
  }

  QueryBuilder<CachedObjective, String, QQueryOperations> ownerIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownerId');
    });
  }

  QueryBuilder<CachedObjective, DateTime?, QQueryOperations>
  periodStartProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'periodStart');
    });
  }

  QueryBuilder<CachedObjective, int, QQueryOperations> progressProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'progress');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedItemDefinitionCollection on Isar {
  IsarCollection<CachedItemDefinition> get cachedItemDefinitions =>
      this.collection();
}

const CachedItemDefinitionSchema = CollectionSchema(
  name: r'CachedItemDefinition',
  id: 5226786015587302885,
  properties: {
    r'archetype': PropertySchema(
      id: 0,
      name: r'archetype',
      type: IsarType.byte,
      enumMap: _CachedItemDefinitionarchetypeEnumValueMap,
    ),
    r'attackBonus': PropertySchema(
      id: 1,
      name: r'attackBonus',
      type: IsarType.long,
    ),
    r'defenseBonus': PropertySchema(
      id: 2,
      name: r'defenseBonus',
      type: IsarType.long,
    ),
    r'description': PropertySchema(
      id: 3,
      name: r'description',
      type: IsarType.string,
    ),
    r'hpBonus': PropertySchema(id: 4, name: r'hpBonus', type: IsarType.long),
    r'iconUrl': PropertySchema(id: 5, name: r'iconUrl', type: IsarType.string),
    r'itemId': PropertySchema(id: 6, name: r'itemId', type: IsarType.string),
    r'name': PropertySchema(id: 7, name: r'name', type: IsarType.string),
    r'rarity': PropertySchema(
      id: 8,
      name: r'rarity',
      type: IsarType.byte,
      enumMap: _CachedItemDefinitionrarityEnumValueMap,
    ),
    r'sellValue': PropertySchema(
      id: 9,
      name: r'sellValue',
      type: IsarType.long,
    ),
    r'speedBonus': PropertySchema(
      id: 10,
      name: r'speedBonus',
      type: IsarType.long,
    ),
  },

  estimateSize: _cachedItemDefinitionEstimateSize,
  serialize: _cachedItemDefinitionSerialize,
  deserialize: _cachedItemDefinitionDeserialize,
  deserializeProp: _cachedItemDefinitionDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'itemId': IndexSchema(
      id: -5342806140158601489,
      name: r'itemId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'itemId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cachedItemDefinitionGetId,
  getLinks: _cachedItemDefinitionGetLinks,
  attach: _cachedItemDefinitionAttach,
  version: '3.3.2',
);

int _cachedItemDefinitionEstimateSize(
  CachedItemDefinition object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.description.length * 3;
  {
    final value = object.iconUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.itemId.length * 3;
  bytesCount += 3 + object.name.length * 3;
  return bytesCount;
}

void _cachedItemDefinitionSerialize(
  CachedItemDefinition object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeByte(offsets[0], object.archetype.index);
  writer.writeLong(offsets[1], object.attackBonus);
  writer.writeLong(offsets[2], object.defenseBonus);
  writer.writeString(offsets[3], object.description);
  writer.writeLong(offsets[4], object.hpBonus);
  writer.writeString(offsets[5], object.iconUrl);
  writer.writeString(offsets[6], object.itemId);
  writer.writeString(offsets[7], object.name);
  writer.writeByte(offsets[8], object.rarity.index);
  writer.writeLong(offsets[9], object.sellValue);
  writer.writeLong(offsets[10], object.speedBonus);
}

CachedItemDefinition _cachedItemDefinitionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedItemDefinition();
  object.archetype =
      _CachedItemDefinitionarchetypeValueEnumMap[reader.readByteOrNull(
        offsets[0],
      )] ??
      ItemArchetype.oneHandMelee;
  object.attackBonus = reader.readLong(offsets[1]);
  object.defenseBonus = reader.readLong(offsets[2]);
  object.description = reader.readString(offsets[3]);
  object.hpBonus = reader.readLong(offsets[4]);
  object.iconUrl = reader.readStringOrNull(offsets[5]);
  object.isarId = id;
  object.itemId = reader.readString(offsets[6]);
  object.name = reader.readString(offsets[7]);
  object.rarity =
      _CachedItemDefinitionrarityValueEnumMap[reader.readByteOrNull(
        offsets[8],
      )] ??
      ItemRarity.common;
  object.sellValue = reader.readLong(offsets[9]);
  object.speedBonus = reader.readLong(offsets[10]);
  return object;
}

P _cachedItemDefinitionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (_CachedItemDefinitionarchetypeValueEnumMap[reader.readByteOrNull(
                offset,
              )] ??
              ItemArchetype.oneHandMelee)
          as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    case 8:
      return (_CachedItemDefinitionrarityValueEnumMap[reader.readByteOrNull(
                offset,
              )] ??
              ItemRarity.common)
          as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _CachedItemDefinitionarchetypeEnumValueMap = {
  'oneHandMelee': 0,
  'twoHandMelee': 1,
  'ranged': 2,
  'wizard': 3,
  'linenArmor': 4,
  'leatherArmor': 5,
  'heavyArmor': 6,
  'shield': 7,
  'trinket': 8,
  'consumable': 9,
  'material': 10,
};
const _CachedItemDefinitionarchetypeValueEnumMap = {
  0: ItemArchetype.oneHandMelee,
  1: ItemArchetype.twoHandMelee,
  2: ItemArchetype.ranged,
  3: ItemArchetype.wizard,
  4: ItemArchetype.linenArmor,
  5: ItemArchetype.leatherArmor,
  6: ItemArchetype.heavyArmor,
  7: ItemArchetype.shield,
  8: ItemArchetype.trinket,
  9: ItemArchetype.consumable,
  10: ItemArchetype.material,
};
const _CachedItemDefinitionrarityEnumValueMap = {
  'common': 0,
  'uncommon': 1,
  'rare': 2,
  'epic': 3,
  'legendary': 4,
};
const _CachedItemDefinitionrarityValueEnumMap = {
  0: ItemRarity.common,
  1: ItemRarity.uncommon,
  2: ItemRarity.rare,
  3: ItemRarity.epic,
  4: ItemRarity.legendary,
};

Id _cachedItemDefinitionGetId(CachedItemDefinition object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _cachedItemDefinitionGetLinks(
  CachedItemDefinition object,
) {
  return [];
}

void _cachedItemDefinitionAttach(
  IsarCollection<dynamic> col,
  Id id,
  CachedItemDefinition object,
) {
  object.isarId = id;
}

extension CachedItemDefinitionByIndex on IsarCollection<CachedItemDefinition> {
  Future<CachedItemDefinition?> getByItemId(String itemId) {
    return getByIndex(r'itemId', [itemId]);
  }

  CachedItemDefinition? getByItemIdSync(String itemId) {
    return getByIndexSync(r'itemId', [itemId]);
  }

  Future<bool> deleteByItemId(String itemId) {
    return deleteByIndex(r'itemId', [itemId]);
  }

  bool deleteByItemIdSync(String itemId) {
    return deleteByIndexSync(r'itemId', [itemId]);
  }

  Future<List<CachedItemDefinition?>> getAllByItemId(
    List<String> itemIdValues,
  ) {
    final values = itemIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'itemId', values);
  }

  List<CachedItemDefinition?> getAllByItemIdSync(List<String> itemIdValues) {
    final values = itemIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'itemId', values);
  }

  Future<int> deleteAllByItemId(List<String> itemIdValues) {
    final values = itemIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'itemId', values);
  }

  int deleteAllByItemIdSync(List<String> itemIdValues) {
    final values = itemIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'itemId', values);
  }

  Future<Id> putByItemId(CachedItemDefinition object) {
    return putByIndex(r'itemId', object);
  }

  Id putByItemIdSync(CachedItemDefinition object, {bool saveLinks = true}) {
    return putByIndexSync(r'itemId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByItemId(List<CachedItemDefinition> objects) {
    return putAllByIndex(r'itemId', objects);
  }

  List<Id> putAllByItemIdSync(
    List<CachedItemDefinition> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'itemId', objects, saveLinks: saveLinks);
  }
}

extension CachedItemDefinitionQueryWhereSort
    on QueryBuilder<CachedItemDefinition, CachedItemDefinition, QWhere> {
  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterWhere>
  anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CachedItemDefinitionQueryWhere
    on QueryBuilder<CachedItemDefinition, CachedItemDefinition, QWhereClause> {
  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterWhereClause>
  isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: isarId, upper: isarId),
      );
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterWhereClause>
  isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterWhereClause>
  isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterWhereClause>
  isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterWhereClause>
  isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterWhereClause>
  itemIdEqualTo(String itemId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'itemId', value: [itemId]),
      );
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterWhereClause>
  itemIdNotEqualTo(String itemId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'itemId',
                lower: [],
                upper: [itemId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'itemId',
                lower: [itemId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'itemId',
                lower: [itemId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'itemId',
                lower: [],
                upper: [itemId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CachedItemDefinitionQueryFilter
    on
        QueryBuilder<
          CachedItemDefinition,
          CachedItemDefinition,
          QFilterCondition
        > {
  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  archetypeEqualTo(ItemArchetype value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'archetype', value: value),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  archetypeGreaterThan(ItemArchetype value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'archetype',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  archetypeLessThan(ItemArchetype value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'archetype',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  archetypeBetween(
    ItemArchetype lower,
    ItemArchetype upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'archetype',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  attackBonusEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'attackBonus', value: value),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  attackBonusGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'attackBonus',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  attackBonusLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'attackBonus',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  attackBonusBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'attackBonus',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  defenseBonusEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'defenseBonus', value: value),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  defenseBonusGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'defenseBonus',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  defenseBonusLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'defenseBonus',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  defenseBonusBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'defenseBonus',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'description',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'description',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'description',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'description', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  descriptionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'description', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  hpBonusEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hpBonus', value: value),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  hpBonusGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'hpBonus',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  hpBonusLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'hpBonus',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  hpBonusBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'hpBonus',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'iconUrl'),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'iconUrl'),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'iconUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'iconUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'iconUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'iconUrl',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'iconUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'iconUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'iconUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'iconUrl',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'iconUrl', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  iconUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'iconUrl', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isarId', value: value),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  isarIdGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  isarIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'isarId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'itemId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'itemId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'itemId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'itemId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  itemIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'itemId', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'name',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'name',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'name', value: ''),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  rarityEqualTo(ItemRarity value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rarity', value: value),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  rarityGreaterThan(ItemRarity value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'rarity',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  rarityLessThan(ItemRarity value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'rarity',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  rarityBetween(
    ItemRarity lower,
    ItemRarity upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rarity',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  sellValueEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sellValue', value: value),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  sellValueGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'sellValue',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  sellValueLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'sellValue',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  sellValueBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sellValue',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  speedBonusEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'speedBonus', value: value),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  speedBonusGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'speedBonus',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  speedBonusLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'speedBonus',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<
    CachedItemDefinition,
    CachedItemDefinition,
    QAfterFilterCondition
  >
  speedBonusBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'speedBonus',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension CachedItemDefinitionQueryObject
    on
        QueryBuilder<
          CachedItemDefinition,
          CachedItemDefinition,
          QFilterCondition
        > {}

extension CachedItemDefinitionQueryLinks
    on
        QueryBuilder<
          CachedItemDefinition,
          CachedItemDefinition,
          QFilterCondition
        > {}

extension CachedItemDefinitionQuerySortBy
    on QueryBuilder<CachedItemDefinition, CachedItemDefinition, QSortBy> {
  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByArchetype() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'archetype', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByArchetypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'archetype', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByAttackBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attackBonus', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByAttackBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attackBonus', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByDefenseBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defenseBonus', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByDefenseBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defenseBonus', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByDescription() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByDescriptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByHpBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hpBonus', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByHpBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hpBonus', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByIconUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByIconUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByItemId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemId', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByItemIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemId', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByRarity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rarity', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortByRarityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rarity', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortBySellValue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sellValue', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortBySellValueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sellValue', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortBySpeedBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'speedBonus', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  sortBySpeedBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'speedBonus', Sort.desc);
    });
  }
}

extension CachedItemDefinitionQuerySortThenBy
    on QueryBuilder<CachedItemDefinition, CachedItemDefinition, QSortThenBy> {
  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByArchetype() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'archetype', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByArchetypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'archetype', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByAttackBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attackBonus', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByAttackBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attackBonus', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByDefenseBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defenseBonus', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByDefenseBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defenseBonus', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByDescription() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByDescriptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByHpBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hpBonus', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByHpBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hpBonus', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByIconUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByIconUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByItemId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemId', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByItemIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'itemId', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByRarity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rarity', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenByRarityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rarity', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenBySellValue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sellValue', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenBySellValueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sellValue', Sort.desc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenBySpeedBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'speedBonus', Sort.asc);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QAfterSortBy>
  thenBySpeedBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'speedBonus', Sort.desc);
    });
  }
}

extension CachedItemDefinitionQueryWhereDistinct
    on QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct> {
  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctByArchetype() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'archetype');
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctByAttackBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'attackBonus');
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctByDefenseBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'defenseBonus');
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctByDescription({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'description', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctByHpBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hpBonus');
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctByIconUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'iconUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctByItemId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'itemId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctByName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctByRarity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rarity');
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctBySellValue() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sellValue');
    });
  }

  QueryBuilder<CachedItemDefinition, CachedItemDefinition, QDistinct>
  distinctBySpeedBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'speedBonus');
    });
  }
}

extension CachedItemDefinitionQueryProperty
    on
        QueryBuilder<
          CachedItemDefinition,
          CachedItemDefinition,
          QQueryProperty
        > {
  QueryBuilder<CachedItemDefinition, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<CachedItemDefinition, ItemArchetype, QQueryOperations>
  archetypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'archetype');
    });
  }

  QueryBuilder<CachedItemDefinition, int, QQueryOperations>
  attackBonusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'attackBonus');
    });
  }

  QueryBuilder<CachedItemDefinition, int, QQueryOperations>
  defenseBonusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'defenseBonus');
    });
  }

  QueryBuilder<CachedItemDefinition, String, QQueryOperations>
  descriptionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'description');
    });
  }

  QueryBuilder<CachedItemDefinition, int, QQueryOperations> hpBonusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hpBonus');
    });
  }

  QueryBuilder<CachedItemDefinition, String?, QQueryOperations>
  iconUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'iconUrl');
    });
  }

  QueryBuilder<CachedItemDefinition, String, QQueryOperations>
  itemIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'itemId');
    });
  }

  QueryBuilder<CachedItemDefinition, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<CachedItemDefinition, ItemRarity, QQueryOperations>
  rarityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rarity');
    });
  }

  QueryBuilder<CachedItemDefinition, int, QQueryOperations>
  sellValueProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sellValue');
    });
  }

  QueryBuilder<CachedItemDefinition, int, QQueryOperations>
  speedBonusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'speedBonus');
    });
  }
}
