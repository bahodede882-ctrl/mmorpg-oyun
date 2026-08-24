import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local-only play, for when no backend is reachable (or provisioned yet).
///
/// A guest character lives entirely in Isar: dungeons, gathering, inventory
/// and levelling all work. The features that are inherently shared — guilds,
/// ranked arena, global leaderboards — stay unavailable, because there is no
/// server to arbitrate them.
///
/// This is a [ValueNotifier] rather than a Riverpod provider because GoRouter
/// is constructed outside the ProviderScope and needs to read it directly.
class GuestSession {
  const GuestSession._();

  static const playerId = 'guest-local';
  static const _key = 'session.guest';

  static final ValueNotifier<bool> isActive = ValueNotifier(false);

  static Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      isActive.value = prefs.getBool(_key) ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('GuestSession.restore failed: $e');
    }
  }

  static Future<void> start() async {
    isActive.value = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  static Future<void> end() async {
    isActive.value = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, false);
  }
}
