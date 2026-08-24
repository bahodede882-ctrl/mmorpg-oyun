import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/config/env.dart';
import 'package:mmo/core/di/service_locator.dart';
import 'package:mmo/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();

    SharedPreferences.setMockInitialValues({});

    // Isar needs a real directory; path_provider has no implementation in the
    // test host, so point it at a temp dir we clean up afterwards.
    tempDir = await Directory.systemTemp.createTemp('mmo_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tempDir.path,
    );

    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
    await setupLocator();
  });

  tearDownAll(() async {
    await resetLocator();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('unauthenticated app boots to the login screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MmoApp()));
    await tester.pumpAndSettle();

    expect(find.text('MMO'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
