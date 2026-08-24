import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../features/combat_pvp/domain/battle.dart';
import '../config/env.dart';
import '../domain/attack_roll.dart';
import '../domain/combat_engine.dart';
import '../domain/dice.dart';

enum SocketStatus { disconnected, connecting, connected, error }

/// Realtime channel to the authoritative combat server.
///
/// Supabase is the system of record, but it cannot *validate* a PvP move —
/// it only broadcasts row changes. Anything contested and time-sensitive
/// (turn order, damage rolls, match results) is arbitrated here and written
/// back to Postgres server-side, so a tampered client cannot bank a win.
class SocketService {
  SocketService();

  io.Socket? _socket;

  final _status = StreamController<SocketStatus>.broadcast();
  final _matchFound = StreamController<Map<String, dynamic>>.broadcast();
  final _battleEvents = StreamController<BattleEvent>.broadcast();
  final _matchResult = StreamController<PvpResult>.broadcast();

  Stream<SocketStatus> get status => _status.stream;
  Stream<Map<String, dynamic>> get matchFound => _matchFound.stream;
  Stream<BattleEvent> get battleEvents => _battleEvents.stream;
  Stream<PvpResult> get matchResult => _matchResult.stream;

  bool get isConnected => _socket?.connected ?? false;

  /// [accessToken] is the Supabase JWT; the combat server verifies it rather
  /// than trusting a client-supplied player id.
  Future<void> connect(String accessToken) async {
    if (_socket != null) await disconnect();

    _status.add(SocketStatus.connecting);

    final socket = io.io(
      Env.combatServerUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': accessToken})
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(1000)
          .build(),
    );

    socket.onConnect((_) => _status.add(SocketStatus.connected));
    socket.onDisconnect((_) => _status.add(SocketStatus.disconnected));
    socket.onConnectError((e) {
      _status.add(SocketStatus.error);
      if (kDebugMode) debugPrint('SocketService: connect error $e');
    });

    socket.on('match:found', (data) {
      if (data is Map) _matchFound.add(Map<String, dynamic>.from(data));
    });

    socket.on('battle:event', (data) {
      if (data is! Map) return;
      final event = _parseEvent(Map<String, dynamic>.from(data));
      if (event != null) _battleEvents.add(event);
    });

    socket.on('match:result', (data) {
      if (data is! Map) return;
      final result = _parseResult(Map<String, dynamic>.from(data));
      if (result != null) _matchResult.add(result);
    });

    _socket = socket;
    socket.connect();
  }

  void queueForMatch() => _socket?.emit('match:queue');
  void cancelQueue() => _socket?.emit('match:cancel');

  /// Submits an intent, not an outcome. The server decides what it did.
  void submitAction(String matchId, String action) {
    _socket?.emit('battle:action', {'matchId': matchId, 'action': action});
  }

  BattleEvent? _parseEvent(Map<String, dynamic> json) {
    final typeName = json['type'] as String?;
    final actorName = json['actor'] as String?;
    if (typeName == null || actorName == null) return null;

    final type = BattleEventType.values
        .where((e) => e.name == typeName)
        .firstOrNull;
    final actor = BattleSide.values.where((e) => e.name == actorName).firstOrNull;
    if (type == null || actor == null) return null;

    return BattleEvent(
      type: type,
      actor: actor,
      message: json['message'] as String? ?? '',
      damage: (json['damage'] as num?)?.toInt() ?? 0,
      roll: _parseRoll(json['roll']),
      playerHpAfter: (json['playerHpAfter'] as num?)?.toInt(),
      enemyHpAfter: (json['enemyHpAfter'] as num?)?.toInt(),
    );
  }

  /// The die the *server* rolled.
  ///
  /// PvP outcomes are the server's to decide, so the client renders the roll
  /// it is sent rather than rolling its own. A locally generated die would
  /// eventually disagree with the damage beside it, and the player would be
  /// watching a lie.
  AttackRoll? _parseRoll(Object? raw) {
    if (raw is! Map) return null;
    final json = raw.cast<String, dynamic>();

    final face = (json['face'] as num?)?.toInt();
    if (face == null) return null;

    final sides = (json['sides'] as num?)?.toInt() ?? CombatEngine.attackDieSides;
    final outcome = AttackOutcome.values
        .where((o) => o.name == json['outcome'])
        .firstOrNull;
    if (outcome == null || face < 1 || face > sides) return null;

    // The band is the server's too when it sends one; otherwise it is derived
    // from the outcome so an older server still renders correctly.
    final band = AttackOutcome.values
            .where((o) => o.name == json['band'])
            .firstOrNull ??
        (outcome == AttackOutcome.critical ? AttackOutcome.hit : outcome);

    return AttackRoll(
      die: DiceRoll(
        sides: sides,
        face: face,
        modifier: (json['modifier'] as num?)?.toInt() ?? 0,
      ),
      // The damage die only matters for the band, which the server already
      // sent; a placeholder keeps the value complete without inventing a
      // number the server did not roll.
      damageDie: DiceRoll(sides: sides, face: 1),
      critFrom: (json['critFrom'] as num?)?.toInt() ?? sides,
      band: band,
      outcome: outcome,
    );
  }

  PvpResult? _parseResult(Map<String, dynamic> json) {
    final matchId = json['matchId'] as String?;
    if (matchId == null) return null;

    final rawEvents = json['events'];
    final events = <BattleEvent>[];
    if (rawEvents is List) {
      for (final raw in rawEvents) {
        if (raw is! Map) continue;
        final parsed = _parseEvent(Map<String, dynamic>.from(raw));
        if (parsed != null) events.add(parsed);
      }
    }

    return PvpResult(
      matchId: matchId,
      won: json['won'] as bool? ?? false,
      ratingDelta: (json['ratingDelta'] as num?)?.toInt() ?? 0,
      newRating: (json['newRating'] as num?)?.toInt() ?? 0,
      opponentName: json['opponentName'] as String? ?? 'Unknown',
      events: events,
    );
  }

  Future<void> disconnect() async {
    _socket?.dispose();
    _socket = null;
    _status.add(SocketStatus.disconnected);
  }

  Future<void> dispose() async {
    await disconnect();
    await _status.close();
    await _matchFound.close();
    await _battleEvents.close();
    await _matchResult.close();
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final it = iterator;
    return it.moveNext() ? it.current : null;
  }
}
