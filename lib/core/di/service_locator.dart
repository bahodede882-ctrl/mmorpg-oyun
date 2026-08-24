import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/activities/data/activity_repository.dart';
import '../../features/auth/data/player_repository.dart';
import '../../features/guild/data/guild_repository.dart';
import '../../features/inventory/data/inventory_repository.dart';
import '../../features/leaderboard/data/leaderboard_repository.dart';
import '../../features/market/data/market_repository.dart';
import '../audio/audio_service.dart';
import '../local/isar_service.dart';
import '../network/dio_client.dart';
import '../realtime/socket_service.dart';

/// Service locator for app-lifetime singletons that aren't UI state.
/// Riverpod providers wrap these at the edges rather than re-registering them,
/// which keeps the widget layer Riverpod-idiomatic while get_it owns the
/// "exactly one instance for the process" plumbing.
final sl = GetIt.instance;

Future<void> setupLocator() async {
  sl.registerLazySingleton<Dio>(buildDioClient);
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  // Opened lazily on first use rather than at startup, so launching the app
  // does not block on disk and auth-only paths never need the native library.
  sl.registerLazySingleton<IsarService>(() => IsarService(IsarService.open()));

  final audio = AudioService();
  await audio.init();
  sl.registerSingleton<AudioService>(audio);

  sl.registerLazySingleton<SocketService>(SocketService.new);

  sl.registerLazySingleton<PlayerRepository>(
    () => PlayerRepository(sl<SupabaseClient>(), sl<IsarService>()),
  );
  sl.registerLazySingleton<InventoryRepository>(
    () => InventoryRepository(sl<IsarService>()),
  );
  sl.registerLazySingleton<ActivityRepository>(
    () => ActivityRepository(sl<IsarService>()),
  );
  sl.registerLazySingleton<GuildRepository>(
    () => GuildRepository(sl<SupabaseClient>()),
  );
  sl.registerLazySingleton<LeaderboardRepository>(
    () => LeaderboardRepository(sl<SupabaseClient>()),
  );
  sl.registerLazySingleton<MarketRepository>(
    () => MarketRepository(sl<SupabaseClient>(), sl<InventoryRepository>()),
  );
}

/// Used by tests and by sign-out flows that need a clean slate.
Future<void> resetLocator() async {
  if (sl.isRegistered<SocketService>()) {
    await sl<SocketService>().disconnect();
  }
  await sl.reset();
}
