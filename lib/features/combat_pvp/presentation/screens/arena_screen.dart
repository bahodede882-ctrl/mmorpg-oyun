import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/progression_recorder.dart';
import '../../../../core/realtime/socket_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/battle_hud.dart';
import '../../../../shared/widgets/dice_roll_view.dart';
import '../../../../shared/widgets/game_widgets.dart';
import '../../domain/battle.dart';

/// Ranked PvP.
///
/// Unlike dungeons, nothing here is resolved on the client. The app submits
/// intents over the socket and renders what the server sends back — a client
/// that fakes a win simply desyncs from a match it did not actually win.
class ArenaScreen extends ConsumerStatefulWidget {
  const ArenaScreen({super.key});

  @override
  ConsumerState<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends ConsumerState<ArenaScreen> {
  SocketStatus _status = SocketStatus.disconnected;
  bool _queued = false;
  String? _matchId;
  final _events = <BattleEvent>[];

  /// Everything the health bars draw comes from the match payload and the
  /// events, never from local stats -- the server owns PvP, and a bar fed by
  /// the client would drift out of step with the damage beside it.
  String? _opponentName;
  int _playerMaxHp = 0;
  int _opponentMaxHp = 0;
  int _playerHp = 0;
  int _opponentHp = 0;
  BattleFlash? _flash;
  PvpResult? _result;

  final _subs = <StreamSubscription<dynamic>>[];

  @override
  void initState() {
    super.initState();
    _bind();
  }

  void _bind() {
    final socket = ref.read(socketServiceProvider);

    _subs.addAll([
      socket.status.listen((s) {
        if (mounted) setState(() => _status = s);
      }),
      socket.matchFound.listen((data) {
        if (!mounted) return;
        setState(() {
          _queued = false;
          _matchId = data['matchId'] as String?;
          _events.clear();
          _result = null;
          _flash = null;
          _opponentName = data['opponentName'] as String?;
          _playerMaxHp = (data['playerMaxHp'] as num?)?.toInt() ?? 0;
          _opponentMaxHp = (data['opponentMaxHp'] as num?)?.toInt() ?? 0;
          _playerHp = _playerMaxHp;
          _opponentHp = _opponentMaxHp;
        });
      }),
      socket.battleEvents.listen((event) {
        if (!mounted) return;
        setState(() {
          _events.add(event);
          _playerHp = event.playerHpAfter ?? _playerHp;
          _opponentHp = event.enemyHpAfter ?? _opponentHp;
          _flash = event.damage > 0
              ? BattleFlash(
                  side: event.actor == BattleSide.player
                      ? BattleSide.opponent
                      : BattleSide.player,
                  damage: event.damage,
                  isCritical: event.type == BattleEventType.critical,
                  key: ValueKey('pvp-${_events.length}'),
                )
              : null;
        });
      }),
      socket.matchResult.listen((result) {
        if (!mounted) return;
        setState(() => _result = result);
        // The server decides who won; the client only reports it onward.
        if (result.won) {
          unawaited(ref.read(progressionRecorderProvider).wonFight());
        }
      }),
    ]);
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    super.dispose();
  }

  Future<void> _connect() async {
    final session = ref.read(supabaseProvider).auth.currentSession;
    if (session == null) return;
    await ref.read(socketServiceProvider).connect(session.accessToken);
  }

  void _toggleQueue() {
    final socket = ref.read(socketServiceProvider);
    if (_queued) {
      socket.cancelQueue();
    } else {
      socket.queueForMatch();
    }
    setState(() => _queued = !_queued);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final player = ref.watch(playerProvider).value;
    final stats = ref.watch(effectiveStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Arena'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(child: _StatusPill(status: _status)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (player != null && stats != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Rating', style: theme.textTheme.labelSmall),
                          Text('${player.pvpRating}',
                              style: theme.textTheme.headlineSmall),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Power', style: theme.textTheme.labelSmall),
                          Text('${stats.power}',
                              style: theme.textTheme.headlineSmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          if (_status != SocketStatus.connected) ...[
            EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Arena is offline',
              message: 'Ranked play needs the combat server. PvE dungeons and '
                  'gathering work without it.',
              action: FilledButton.icon(
                onPressed: _connect,
                icon: const Icon(Icons.refresh),
                label: const Text('Connect'),
              ),
            ),
          ] else if (_matchId == null) ...[
            FilledButton.icon(
              onPressed: _toggleQueue,
              icon: Icon(_queued ? Icons.close : Icons.search),
              label: Text(_queued ? 'Cancel search' : 'Find match'),
            ),
            if (_queued) ...[
              const SizedBox(height: 20),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 12),
              Center(
                child: Text('Searching for an opponent…',
                    style: theme.textTheme.bodySmall),
              ),
            ],
          ] else
            _buildMatch(theme),
        ],
      ),
    );
  }

  Widget _buildMatch(ThemeData theme) {
    final result = _result;
    final player = ref.watch(playerProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Drawn only once the server has told us how much health is in play.
        // Guessing a denominator would put a bar on screen that lies.
        if (_playerMaxHp > 0 && _opponentMaxHp > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: BattleHud(
              player: BattleHudSide(
                name: player?.username ?? 'You',
                hp: _playerHp,
                maxHp: _playerMaxHp,
              ),
              enemy: BattleHudSide(
                name: _opponentName ?? 'Opponent',
                hp: _opponentHp,
                maxHp: _opponentMaxHp,
              ),
              flash: _flash,
            ),
          ),
        Text('Match in progress', style: theme.textTheme.titleSmall),
        const SizedBox(height: 10),
        for (final (index, event) in _events.indexed)
          if (event.roll case final roll?)
            DiceCombatLine(
              // Keyed by position so a settled die is never recycled into a
              // newly arrived line.
              key: ValueKey(index),
              roll: roll,
              message: event.message,
              // Only the freshest event tumbles; the rest are history.
              animate: index == _events.length - 1,
              side: event.actor,
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                event.message,
                textAlign: event.actor == BattleSide.player
                    ? TextAlign.start
                    : TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: CombatPalette.hit(event.actor),
                  fontWeight: FontWeight.w600,
                ),
              ).animate().fadeIn(duration: 180.ms),
            ),
        if (result != null) ...[
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.won ? 'Victory' : 'Defeat',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: result.won
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('vs ${result.opponentName}',
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: 10),
                  StatChip(
                    icon: Icons.military_tech_outlined,
                    value: '${result.ratingDelta >= 0 ? '+' : ''}'
                        '${result.ratingDelta} → ${result.newRating}',
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => setState(() {
                        _matchId = null;
                        _events.clear();
                        _result = null;
                      }),
                      child: const Text('Back to arena'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final SocketStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      SocketStatus.connected => ('Live', Colors.green),
      SocketStatus.connecting => ('…', Colors.orange),
      SocketStatus.error => ('Error', Colors.red),
      SocketStatus.disconnected => ('Offline', Colors.grey),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
