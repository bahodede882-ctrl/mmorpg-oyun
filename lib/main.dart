import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/auth/guest_session.dart';
import 'core/background/background_tasks.dart';
import 'core/config/env.dart';
import 'core/di/service_locator.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Env.isConfigured && kDebugMode) {
    debugPrint(
      'SUPABASE_URL/SUPABASE_ANON_KEY not set — running against placeholder '
      'credentials. Pass real ones via --dart-define.',
    );
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabasePublishableKey,
  );

  await setupLocator();
  await GuestSession.restore();
  await BackgroundTasks.register();

  runApp(const ProviderScope(child: MmoApp()));
}

class MmoApp extends StatelessWidget {
  const MmoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MMO',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: appRouter,
    );
  }
}
