import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

const _syncTask = 'mmo.sync';

/// Entry point for background execution. Runs in its own isolate with no
/// access to the app's DI graph or Riverpod scope, so it deliberately does
/// very little: note that work is pending and let the app reconcile on next
/// launch. Anything more would mean re-opening Isar in a second isolate.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != _syncTask) return true;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        'background.last_tick',
        DateTime.now().toUtc().millisecondsSinceEpoch,
      );
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('background task failed: $e');
      return false;
    }
  });
}

class BackgroundTasks {
  const BackgroundTasks._();

  static Future<void> register() async {
    // Background execution is unavailable on web and unreliable on desktop;
    // only the mobile targets get a registered periodic task.
    if (kIsWeb) return;

    try {
      await Workmanager().initialize(callbackDispatcher);
      await Workmanager().registerPeriodicTask(
        _syncTask,
        _syncTask,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    } catch (e) {
      // A device that refuses background work must not block app startup.
      if (kDebugMode) debugPrint('BackgroundTasks.register skipped: $e');
    }
  }
}
