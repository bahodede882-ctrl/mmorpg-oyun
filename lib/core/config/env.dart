/// Build-time configuration, injected via --dart-define at run/build time.
///
/// Example:
///   flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=xxxx
class Env {
  const Env._();

  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://placeholder.supabase.co',
  );

  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'placeholder-publishable-key',
  );

  static const combatServerUrl = String.fromEnvironment(
    'COMBAT_SERVER_URL',
    defaultValue: 'http://localhost:3000',
  );

  static const isConfigured = bool.hasEnvironment('SUPABASE_URL');
}
