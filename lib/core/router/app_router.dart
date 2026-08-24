import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/guest_session.dart';

import '../../features/activities/presentation/screens/activities_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/combat_pvp/presentation/screens/arena_screen.dart';
import '../../features/crafting/presentation/screens/crafting_screen.dart';
import '../../features/market/presentation/screens/market_screen.dart';
import '../../features/objectives/presentation/screens/objective_screens.dart';
import '../../features/profession/presentation/screens/profession_screen.dart';
import '../../features/dungeon/presentation/screens/dungeon_list_screen.dart';
import '../../features/dungeon/presentation/screens/dungeon_run_screen.dart';
import '../../features/guild/presentation/screens/guild_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/inventory/presentation/screens/inventory_screen.dart';
import '../../features/leaderboard/presentation/screens/leaderboard_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/world/presentation/screens/travel_screen.dart';
import '../../features/world/presentation/screens/zone_list_screen.dart';
import 'app_shell.dart';
import 'go_router_refresh_stream.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  refreshListenable: Listenable.merge([
    GoRouterRefreshStream(Supabase.instance.client.auth.onAuthStateChange),
    GuestSession.isActive,
  ]),
  redirect: (context, state) {
    final signedIn = Supabase.instance.client.auth.currentSession != null ||
        GuestSession.isActive.value;
    final loggingIn = state.matchedLocation == '/login';

    if (!signedIn) return loggingIn ? null : '/login';
    if (loggingIn) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

    // Full-screen routes pushed above the shell, so the bottom nav does not
    // stay visible during a dungeon run or a ranked match.
    GoRoute(
      path: '/dungeons',
      builder: (context, state) => const DungeonListScreen(),
      routes: [
        GoRoute(
          path: ':dungeonId',
          builder: (context, state) => DungeonRunScreen(
            dungeonId: state.pathParameters['dungeonId']!,
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/travel',
      builder: (context, state) => const ZoneListScreen(),
      routes: [
        GoRoute(
          path: ':zoneId',
          builder: (context, state) =>
              TravelScreen(zoneId: state.pathParameters['zoneId']!),
        ),
      ],
    ),
    GoRoute(path: '/arena', builder: (context, state) => const ArenaScreen()),
    GoRoute(
      path: '/activities',
      builder: (context, state) => const ActivitiesScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),

    // Everything reachable from the left menu lives inside the shell, so the
    // menu stays put while the content pane changes.
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: '/inventory',
          builder: (context, state) => const InventoryScreen(),
        ),
        GoRoute(
          path: '/profession',
          builder: (context, state) => const ProfessionScreen(),
        ),
        GoRoute(
          path: '/crafting',
          builder: (context, state) => const CraftingScreen(),
        ),
        GoRoute(path: '/tasks', builder: (context, state) => const TasksScreen()),
        GoRoute(path: '/quests', builder: (context, state) => const QuestsScreen()),
        GoRoute(path: '/market', builder: (context, state) => const MarketScreen()),
        GoRoute(path: '/guild', builder: (context, state) => const GuildScreen()),
        GoRoute(
          path: '/leaderboard',
          builder: (context, state) => const LeaderboardScreen(),
        ),
      ],
    ),
  ],
);
